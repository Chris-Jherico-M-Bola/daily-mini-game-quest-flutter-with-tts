import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:just_audio/just_audio.dart';
import 'package:kokoro_tts_flutter/kokoro_tts_flutter.dart';
import 'package:path_provider/path_provider.dart';

class AppSpeech {
  AppSpeech._();

  static final AppSpeech instance = AppSpeech._();

  static const _modelPath = 'assets/tts/heart/model_quantized.onnx';
  static const _voicePath = 'assets/tts/heart/voices.json';
  static const _voiceId = 'af_heart';
  static const _sampleRate = 24000;

  final AudioPlayer _player = AudioPlayer();
  final OnnxRuntime _ort = OnnxRuntime();
  final Tokenizer _tokenizer = Tokenizer();

  OrtSession? _session;
  List<Float32List>? _styleVectors;
  bool _isInitialized = false;
  bool _isAvailable = true;
  Future<void>? _initFuture;
  Future<void> _speakQueue = Future<void>.value();
  Future<void> _generationQueue = Future<void>.value();
  Directory? _cacheDirectory;
  final Map<String, Future<File>> _cacheTasks = {};

  Future<void> initialize() async {
    if (_isInitialized || !_isAvailable) {
      return;
    }

    final inFlight = _initFuture;
    if (inFlight != null) {
      return inFlight;
    }

    _initFuture = _initializeInternal();
    return _initFuture!;
  }

  Future<void> primePhrases(Iterable<String> phrases) async {
    for (final phrase in phrases) {
      if (phrase.trim().isEmpty) {
        continue;
      }
      try {
        await _ensurePhraseCached(phrase);
      } catch (error, stackTrace) {
        debugPrint('AppSpeech prime failed for "$phrase": $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }

  Future<void> _initializeInternal() async {
    try {
      debugPrint('AppSpeech: initializing Heart model...');
      await _tokenizer.ensureInitialized();
      await _loadVoices();
      await _createSession();
      _isInitialized = true;
      debugPrint('AppSpeech: Heart model initialized.');
    } catch (error, stackTrace) {
      _isAvailable = false;
      debugPrint('AppSpeech init failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _initFuture = null;
    }
  }

  Future<void> _loadVoices() async {
    final jsonString = await rootBundle.loadString(_voicePath);
    final Map<String, dynamic> voicesData = jsonDecode(jsonString);
    final dynamic rawVectors = voicesData[_voiceId];

    if (rawVectors is! List || rawVectors.isEmpty) {
      throw StateError('Voice $_voiceId was not found in $_voicePath');
    }

    _styleVectors = rawVectors.map<Float32List>((dynamic vector) {
      if (vector is! List) {
        return Float32List(256);
      }

      final flattened = <double>[];
      for (final value in vector) {
        if (value is num) {
          flattened.add(value.toDouble());
        } else if (value is List && value.length == 1 && value.first is num) {
          flattened.add((value.first as num).toDouble());
        }
      }

      final output = Float32List(256);
      final limit = flattened.length < 256 ? flattened.length : 256;
      for (var i = 0; i < limit; i++) {
        output[i] = flattened[i];
      }
      return output;
    }).toList();

    debugPrint(
      'AppSpeech: loaded $_voiceId with ${_styleVectors!.length} style vectors.',
    );
  }

  Future<void> _createSession() async {
    final byteData = await rootBundle.load(_modelPath);
    final tempDir = await getTemporaryDirectory();
    final tempPath = '${tempDir.path}${Platform.pathSeparator}heart_model.onnx';
    await File(tempPath).writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    _session = await _ort.createSession(tempPath);
    debugPrint('AppSpeech: using ONNX providers: [CPUExecutionProvider]');
  }

  Future<void> speak(String message) async {
    _speakQueue = _speakQueue.then((_) => _speakInternal(message));
    return _speakQueue;
  }

  Future<void> _speakInternal(String message) async {
    if (message.trim().isEmpty || !_isAvailable) {
      return;
    }

    try {
      final cacheFile = await _ensurePhraseCached(message);
      await _playFile(cacheFile);
    } catch (error, stackTrace) {
      if ('$error'.contains('Loading interrupted')) {
        debugPrint('AppSpeech: playback was interrupted by a newer request.');
        return;
      }
      debugPrint('AppSpeech speak failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<File> _ensurePhraseCached(String message) {
    final trimmed = message.trim();
    final existingTask = _cacheTasks[trimmed];
    if (existingTask != null) {
      return existingTask;
    }

    final task = _queuePhraseCaching(trimmed);
    _cacheTasks[trimmed] = task;
    task.whenComplete(() {
      _cacheTasks.remove(trimmed);
    });
    return task;
  }

  Future<File> _queuePhraseCaching(String message) async {
    final cacheFile = await _cacheFileFor(message);
    if (await cacheFile.exists()) {
      debugPrint('AppSpeech: playing cached phrase "$message".');
      return cacheFile;
    }

    final completer = Completer<File>();
    _generationQueue = _generationQueue.then((_) async {
      try {
        if (await cacheFile.exists()) {
          completer.complete(cacheFile);
          return;
        }

        await initialize();
        if (!_isInitialized || _session == null || _styleVectors == null) {
          throw StateError('Heart model is not initialized.');
        }

        await _synthesizeToFile(message, cacheFile);
        completer.complete(cacheFile);
      } catch (error, stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      }
    });

    return completer.future;
  }

  Future<void> _synthesizeToFile(String message, File outputFile) async {
    await stop();
    debugPrint('AppSpeech: synthesizing "$message" with $_voiceId...');

    final phonemes = await _tokenizer.phonemize(message, lang: 'en-us');
    final tokens = _tokenizer.tokenize(phonemes);
    final styleVector = _styleVectorForTokenLength(tokens.length);
    final audio = await _runInference(
      tokens: tokens,
      styleVector: styleVector,
      speed: 1.0,
    );

    debugPrint('AppSpeech: synthesized ${audio.length} samples at $_sampleRate Hz.');

    final wavBytes = _wavBytesFromFloatPcm(
      samples: audio,
      sampleRate: _sampleRate,
    );

    await outputFile.writeAsBytes(wavBytes, flush: true);
    debugPrint('AppSpeech: wrote WAV to ${outputFile.path}');
  }

  Future<void> _playFile(File file) async {
    await stop();
    await _player.setFilePath(file.path);
    await _player.play();
    debugPrint('AppSpeech: playback started.');
  }

  Float32List _styleVectorForTokenLength(int tokenLength) {
    final vectors = _styleVectors!;
    final safeIndex = tokenLength.clamp(0, vectors.length - 1);
    return vectors[safeIndex];
  }

  Future<Float32List> _runInference({
    required List<int> tokens,
    required Float32List styleVector,
    required double speed,
  }) async {
    final session = _session;
    if (session == null) {
      throw StateError('ONNX session is not initialized.');
    }

    final paddedTokens = [0, ...tokens, 0];
    debugPrint('AppSpeech: padded tokens: $paddedTokens');

    final inputNames = session.inputNames;
    final tokenName = inputNames.contains('input_ids') ? 'input_ids' : inputNames[0];
    final styleName = inputNames.contains('style') ? 'style' : inputNames[1];
    final speedName = inputNames.contains('speed') ? 'speed' : inputNames[2];

    final inputs = <String, OrtValue>{
      tokenName: await OrtValue.fromList(
        Int64List.fromList(paddedTokens),
        [1, paddedTokens.length],
      ),
      styleName: await OrtValue.fromList(styleVector.toList(), [1, styleVector.length]),
      speedName: await OrtValue.fromList([speed], [1]),
    };

    final outputs = await session.run(inputs);
    final outputNames = session.outputNames;
    final outputValue = outputs[outputNames.first];
    if (outputValue == null) {
      throw StateError('Output tensor is null.');
    }

    final raw = await outputValue.asList();
    final flattened = _flattenNumeric(raw);
    return Float32List.fromList(flattened);
  }

  List<double> _flattenNumeric(dynamic value) {
    if (value is Float32List) {
      return value.map((e) => e.toDouble()).toList();
    }
    if (value is Float64List) {
      return value.toList();
    }
    if (value is Int8List || value is Int16List || value is Int32List || value is Int64List) {
      return value.map((e) => (e as num).toDouble()).toList();
    }
    if (value is Uint8List || value is Uint16List || value is Uint32List || value is Uint64List) {
      return value.map((e) => (e as num).toDouble()).toList();
    }
    if (value is num) {
      return [value.toDouble()];
    }
    if (value is List) {
      final result = <double>[];
      for (final item in value) {
        result.addAll(_flattenNumeric(item));
      }
      return result;
    }
    throw StateError('Unsupported ONNX output type: ${value.runtimeType}');
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> dispose() async {
    await _player.dispose();
    if (_session != null) {
      await _session!.close();
      _session = null;
    }
  }

  Uint8List _wavBytesFromFloatPcm({
    required Float32List samples,
    required int sampleRate,
  }) {
    final dataLen = samples.length * 2;
    const headerLen = 44;
    final out = Uint8List(headerLen + dataLen);
    var offset = 0;

    void add(List<int> bytes) {
      for (final byte in bytes) {
        out[offset++] = byte;
      }
    }

    add(_ascii('RIFF'));
    add(_uint32(headerLen - 8 + dataLen));
    add(_ascii('WAVE'));
    add(_ascii('fmt '));
    add(_uint32(16));
    add(_uint16(1));
    add(_uint16(1));
    add(_uint32(sampleRate));
    add(_uint32(sampleRate * 2));
    add(_uint16(2));
    add(_uint16(16));
    add(_ascii('data'));
    add(_uint32(dataLen));

    for (final sample in samples) {
      final clamped = sample.clamp(-1.0, 1.0);
      final int16 = (clamped * 32767).round();
      add(_int16(int16));
    }

    return out;
  }

  Uint8List _ascii(String value) => Uint8List.fromList(value.codeUnits);

  List<int> _uint16(int value) => [value & 0xff, (value >> 8) & 0xff];

  List<int> _uint32(int value) => [
        value & 0xff,
        (value >> 8) & 0xff,
        (value >> 16) & 0xff,
        (value >> 24) & 0xff,
      ];

  List<int> _int16(int value) => [value & 0xff, (value >> 8) & 0xff];

  Future<Directory> _ensureCacheDirectory() async {
    final existing = _cacheDirectory;
    if (existing != null) {
      return existing;
    }

    final tempDir = await getTemporaryDirectory();
    final cacheDir = Directory(
      '${tempDir.path}${Platform.pathSeparator}heart_speech_cache',
    );
    await cacheDir.create(recursive: true);
    _cacheDirectory = cacheDir;
    return cacheDir;
  }

  Future<File> _cacheFileFor(String message) async {
    final cacheDir = await _ensureCacheDirectory();
    final key = _cacheKey(message);
    return File('${cacheDir.path}${Platform.pathSeparator}$key.wav');
  }

  String _cacheKey(String message) {
    final normalized = message.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final suffix = message.codeUnits.fold<int>(0, (value, code) => (value * 31 + code) & 0x7fffffff);
    return '${normalized.isEmpty ? 'phrase' : normalized}_$suffix';
  }
}
