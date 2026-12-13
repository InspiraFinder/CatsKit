// 更新包下载引擎（纯 Dart，可单测）
//
// 设计参考 ziyuanhuishequ/release-downloader：
//  - 线路池 + 5xx/4xx 立刻换线并拉黑本轮
//  - Range 探测（206 = 支持分片）
//  - 多连接分片并发（4/6/8 段），边下边写盘（不占内存）
//  - 断点续传：`.partN` 分片 + `.part.meta`（size / segs / url 变了就作废）
//  - 分片读超时（15s）自动重连换线
//  - 合片先写临时文件、整块写完再改名，并校验总长度
//  - 线路不支持 Range（直接回 200 整包）时整体回退单连接
//
// 用法：
// ```dart
// final dl = UpdateDownloader(
//   config: UpdateDownloadConfig(
//     urls: <String>[mirrorUrl, directUrl],
//     directory: dir.path,
//     fileName: 'CatsKit-windows-v2.5.0.zip',
//   ),
//   onProgress: (s) => setState(() {}),
//   onLog: (m) => debugPrint(m),
// );
// final file = await dl.start();
// ```
library;

import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// 下载配置
class UpdateDownloadConfig {
  /// 候选地址（已按优先级排好：镜像 → 直连 → 其它镜像）
  final List<String> urls;

  /// 保存目录（必须可写，不存在会自动创建）
  final String directory;

  /// 最终文件名（不含目录）
  final String fileName;

  /// 最多分片数（默认 8，按文件大小自动减少）
  final int maxSegments;

  /// 小于这个大小就不分片
  final int minSegmentBytes;

  /// 期望的 sha256（GitHub release 附件 digest 字段，去掉 `sha256:` 前缀）；
  /// 为 null 时只校验总长度
  final String? expectedSha256;

  const UpdateDownloadConfig({
    required this.urls,
    required this.directory,
    required this.fileName,
    this.maxSegments = 8,
    this.minSegmentBytes = 2 * 1024 * 1024,
    this.expectedSha256,
  });
}

/// 下载阶段
enum UpdateDownloadPhase {
  probing,
  downloading,
  merging,
  done,
  paused,
  canceled,
}

/// 进度快照（UI 只读）
class UpdateDownloadSnapshot {
  final UpdateDownloadPhase phase;

  /// 已下载字节（含续传部分）
  final int received;

  /// 总大小，-1 = 未知
  final int total;

  /// 实时速度（字节/秒）
  final double bytesPerSecond;

  /// 当前使用的线路
  final String? url;

  /// 分片数（1 = 单连接）
  final int segments;

  /// 已用线路数（发生过换线时 > 1）
  final int routesTried;

  const UpdateDownloadSnapshot({
    required this.phase,
    required this.received,
    required this.total,
    required this.bytesPerSecond,
    required this.url,
    required this.segments,
    required this.routesTried,
  });

  double get progress => total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
}

/// 线路不可用（404 / 403 / 5xx 等）
class UpdateRouteDeadException implements Exception {
  final String url;
  final int statusCode;
  const UpdateRouteDeadException(this.url, this.statusCode);
  @override
  String toString() => '线路不可用 HTTP $statusCode: $url';
}

/// 全部线路都不可用
class UpdateDownloadException implements Exception {
  final String message;
  const UpdateDownloadException(this.message);
  @override
  String toString() => message;
}

/// 服务器忽略了 Range（直接回 200 整包）
class _RangeUnsupported implements Exception {
  const _RangeUnsupported();
}

/// 用户取消
class _Canceled implements Exception {
  const _Canceled();
}

class _ProbeResult {
  final String url;
  final int total;
  final bool supportsRange;
  const _ProbeResult(this.url, this.total, this.supportsRange);
}

class _Range {
  final int start;
  final int end; // inclusive
  const _Range(this.start, this.end);
  int get length => end - start + 1;
}

class _Parts {
  final List<int> have;
  const _Parts(this.have);
}

/// 下载引擎
class UpdateDownloader {
  final UpdateDownloadConfig config;
  final void Function(UpdateDownloadSnapshot snapshot)? onProgress;
  final void Function(String message)? onLog;

  /// 线路结果回调（供线路池记录成功率/速度）
  final void Function(String url, bool ok, double bytesPerSecond)?
  onRouteResult;

  static const Duration _connectTimeout = Duration(seconds: 15);
  static const Duration _readTimeout = Duration(seconds: 15);

  UpdateDownloader({
    required this.config,
    this.onProgress,
    this.onLog,
    this.onRouteResult,
  });

  bool _paused = false;
  bool _canceled = false;

  int _received = 0;
  int _total = -1;
  int _segments = 1;
  double _speed = 0;

  int _lastSpeedBytes = 0;
  int _lastSpeedMs = 0;
  int _lastEmitMs = 0;

  String? _currentUrl;
  final Set<String> _dead = <String>{};
  int _routesTried = 1;

  _ProbeResult? _probe;

  /// 分片线程全部退出时完成（取消/暂停时用）
  Completer<void>? _workersDone;

  // ---- 卡顿自愈（P1）----

  /// 各分片正在使用的 client（看门狗关闭它 = 强制重连）
  final Map<int, HttpClient> _activeClients = <int, HttpClient>{};

  /// 各分片累计字节（用于算分片速度）
  final Map<int, int> _segBytes = <int, int>{};

  /// 上一轮看门狗采样
  final Map<int, int> _prevSegBytes = <int, int>{};
  final Map<int, int> _slowTicks = <int, int>{};

  int _peakTotalBps = 0;
  int _boostCount = 0;
  int _lastBoostMs = 0;
  int _boostLowTicks = 0;
  Timer? _watchdog;

  UpdateDownloadPhase _phase = UpdateDownloadPhase.probing;

  /// 已下载字节（续传时为已有分片长度之和）
  int get received => _received;
  int get total => _total;
  bool get paused => _paused;
  bool get canceled => _canceled;
  bool get supportsResume => _probe?.supportsRange ?? false;
  String get finalPath => _join(config.directory, config.fileName);

  // ==================== 对外接口 ====================

  /// 开始下载；返回最终文件（暂停中调用会一直等到完成；取消返回 null）
  Future<File?> start() async {
    _paused = false;
    _canceled = false;
    _workersDone = null;
    Directory(config.directory).createSync(recursive: true);
    try {
      _emit(force: true);
      final probe = await _probeRoute();
      _probe = probe;
      _currentUrl = probe.url;
      _total = probe.total;
      onLog?.call(
        '探测完成: ${probe.url}（大小 ${probe.total < 0 ? '未知' : probe.total}'
        '，Range ${probe.supportsRange ? '支持' : '不支持'}）',
      );

      if (probe.supportsRange && probe.total > 0) {
        return await _runSegmented(probe);
      }
      return await _runSingle(probe);
    } on _Canceled {
      return null;
    } on UpdateDownloadException {
      rethrow;
    } catch (e) {
      throw UpdateDownloadException('下载失败: $e');
    }
  }

  /// 暂停：分片线程会在当前 chunk 后停下，已下数据保留
  void pause() {
    if (_canceled) return;
    _paused = true;
    _phase = UpdateDownloadPhase.paused;
    _emit(force: true);
    onLog?.call('已暂停（已下载 $_received 字节会保留）');
  }

  /// 继续
  void resume() {
    if (_canceled || !_paused) return;
    _paused = false;
    _phase = UpdateDownloadPhase.downloading;
    _lastSpeedMs = 0;
    _emit(force: true);
    onLog?.call('继续下载');
  }

  /// 取消：停止并清理临时分片
  Future<void> cancel() async {
    if (_canceled) return;
    _canceled = true;
    _phase = UpdateDownloadPhase.canceled;
    _emit(force: true);
    onLog?.call('已取消');
    // 等分片线程停下，否则它们还会把刚删掉的分片写回来
    try {
      await (_workersDone?.future ?? Future<void>.value()).timeout(
        const Duration(seconds: 5),
      );
    } catch (_) {}
    await _cleanupParts();
  }

  // ==================== 内部实现 ====================

  HttpClient _newClient() {
    return HttpClient()
      ..connectionTimeout = _connectTimeout
      ..badCertificateCallback = (_, _, _) => true;
  }

  String? _nextRoute() {
    for (final u in config.urls) {
      if (!_dead.contains(u)) return u;
    }
    return null;
  }

  void _killRoute(String url, String reason) {
    if (_dead.add(url)) {
      onLog?.call('线路拉黑（$reason）: $url');
      onRouteResult?.call(url, false, 0);
    }
  }

  Future<void> _sleepIfPaused() async {
    while (_paused && !_canceled) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
  }

  // ---------- 探测 ----------

  Future<_ProbeResult> _probeRoute() async {
    final tried = <String>{};
    while (true) {
      final url = _nextRoute();
      if (url == null) {
        throw const UpdateDownloadException('所有线路都不可用，请稍后重试或手动下载');
      }
      if (tried.add(url)) {
        _routesTried = tried.length;
      }
      _currentUrl = url;
      _phase = UpdateDownloadPhase.probing;
      _emit(force: true);

      final client = _newClient();
      try {
        final req = await client
            .getUrl(Uri.parse(url))
            .timeout(_connectTimeout);
        req.headers.set('User-Agent', 'CatsKit');
        req.headers.set('Accept-Encoding', 'identity');
        req.headers.set('Range', 'bytes=0-0');
        final res = await req.close().timeout(_connectTimeout);
        final code = res.statusCode;
        onLog?.call('探测 $url → HTTP $code');
        if (code == HttpStatus.partialContent) {
          final total = _parseTotalFromContentRange(
            res.headers.value('content-range'),
          );
          await res.drain<void>();
          client.close(force: true);
          if (total == null || total <= 0) {
            _killRoute(url, 'Content-Range 解析失败');
            continue;
          }
          onRouteResult?.call(url, true, 0);
          return _ProbeResult(url, total, true);
        }
        if (code == HttpStatus.ok) {
          final len = res.contentLength;
          final total = len > 0 ? len : -1;
          // 不支持 Range：不下载整包，直接断开（吞掉后续错误）
          res.listen((_) {}, onError: (_) {});
          client.close(force: true);
          onRouteResult?.call(url, true, 0);
          return _ProbeResult(url, total, false);
        }
        await res.drain<void>();
        client.close(force: true);
        _killRoute(url, 'HTTP $code');
      } catch (e) {
        client.close(force: true);
        onLog?.call('探测失败: $e');
        _killRoute(url, '异常 $e');
      }
    }
  }

  int? _parseTotalFromContentRange(String? value) {
    // 例：bytes 0-0/123456
    if (value == null) return null;
    final m = RegExp(r'/(\d+)\s*$').firstMatch(value);
    if (m == null) return null;
    return int.tryParse(m.group(1) ?? '');
  }

  // ---------- 分片下载 ----------

  Future<File> _runSegmented(_ProbeResult probe) async {
    final ranges = _planRanges(_total);
    _segments = ranges.length;

    final existing = await _loadOrResetParts(ranges);
    _received = existing.have.fold<int>(0, (s, v) => s + v);
    onLog?.call(
      '开始下载（$_segments 段，续传 ${_received > 0 ? '$_received 字节' : '无'}）',
    );

    _phase = UpdateDownloadPhase.downloading;
    _lastSpeedMs = 0;
    _emit(force: true);

    final errors = <Object>[];
    final done = Completer<void>();
    _workersDone = done;
    _startWatchdog();
    try {
      await Future.wait<void>(<Future<void>>[
        for (var i = 0; i < ranges.length; i++)
          _segmentWorker(i, ranges[i]).catchError((Object e) {
            errors.add(e);
          }),
      ]);
    } finally {
      _stopWatchdog();
      if (!done.isCompleted) done.complete();
    }

    if (_canceled) {
      throw const _Canceled();
    }
    if (_paused) {
      // 调用方在 start() 里等待；这里不合并
      await _sleepIfPaused();
      return _runSegmented(probe);
    }
    if (errors.any((e) => e is _RangeUnsupported)) {
      onLog?.call('线路不支持分片下载，改用单连接');
      await _cleanupParts();
      return _runSingle(probe);
    }
    if (errors.isNotEmpty) {
      throw errors.first;
    }

    _phase = UpdateDownloadPhase.merging;
    _emit(force: true);
    return _mergeParts(ranges);
  }

  // ---------- 卡顿自愈（P1） ----------

  void _startWatchdog() {
    _peakTotalBps = 0;
    _boostCount = 0;
    _lastBoostMs = 0;
    _boostLowTicks = 0;
    _prevSegBytes.clear();
    _slowTicks.clear();
    _segBytes.clear();
    _watchdog?.cancel();
    _watchdog = Timer.periodic(
      const Duration(milliseconds: 1500),
      (_) => _watchdogTick(),
    );
  }

  void _stopWatchdog() {
    _watchdog?.cancel();
    _watchdog = null;
    _activeClients.clear();
  }

  /// 每 1.5s 采样：踢掉掉队分片；整体降速时全体重连
  void _watchdogTick() {
    if (_canceled || _paused || _segBytes.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final speeds = <int, double>{};
    var totalBps = 0.0;
    _segBytes.forEach((i, bytes) {
      final prev = _prevSegBytes[i] ?? 0;
      final bps = (bytes - prev) * 1000 / 1500;
      speeds[i] = bps;
      totalBps += bps;
    });
    _prevSegBytes
      ..clear()
      ..addAll(_segBytes);
    if (totalBps > _peakTotalBps) _peakTotalBps = totalBps.round();

    // ① 慢分片：低于中位数 1/3 连续 3 轮 → 断开重连（会换线路）
    if (speeds.length > 1) {
      final sorted = speeds.values.toList()..sort();
      final median = sorted[sorted.length ~/ 2];
      if (median > 0) {
        for (final e in speeds.entries) {
          if (e.value < median / 3) {
            final n = (_slowTicks[e.key] ?? 0) + 1;
            _slowTicks[e.key] = n;
            if (n >= 3) {
              _slowTicks[e.key] = 0;
              _kickSegment(e.key, '分片速度偏低');
            }
          } else {
            _slowTicks[e.key] = 0;
          }
        }
      }
    }

    // ② 整体降速：连续 2 轮低于峰值 45% → 全体重连（≤ 5 次，间隔 ≥ 25s）
    final remaining = _total > 0 ? _total - _received : 0;
    if (_peakTotalBps > 0 && remaining > 8 * 1024 * 1024) {
      if (totalBps < _peakTotalBps * 0.45) {
        _boostLowTicks++;
      } else {
        _boostLowTicks = 0;
      }
      if (_boostLowTicks >= 2 &&
          _boostCount < 5 &&
          now - _lastBoostMs > 25 * 1000) {
        _boostLowTicks = 0;
        _boostCount++;
        _lastBoostMs = now;
        onLog?.call('整体速度下降，全体重连提速（第 $_boostCount 次）');
        for (final i in _activeClients.keys.toList()) {
          _kickSegment(i, '整体提速');
        }
      }
    }
  }

  void _kickSegment(int index, String reason) {
    final client = _activeClients[index];
    if (client == null) return;
    onLog?.call('分片 $index 断开重连（$reason）');
    try {
      client.close(force: true);
    } catch (_) {}
  }

  List<_Range> _planRanges(int total) {
    var n = 1;
    if (total >= config.minSegmentBytes) {
      n = total >= 120 * 1024 * 1024
          ? 8
          : total >= 40 * 1024 * 1024
          ? 6
          : 4;
    }
    if (n > config.maxSegments) n = config.maxSegments;
    if (n < 1) n = 1;
    final chunk = (total / n).ceil();
    final ranges = <_Range>[];
    var start = 0;
    while (start < total) {
      final end = start + chunk - 1 < total ? start + chunk - 1 : total - 1;
      ranges.add(_Range(start, end));
      start = end + 1;
    }
    return ranges;
  }

  String _partPath(int index) => '$finalPath.part$index';
  String get _metaPath => '$finalPath.part.meta';

  Future<_Parts> _loadOrResetParts(List<_Range> ranges) async {
    final meta = File(_metaPath);
    if (!meta.existsSync()) {
      await _cleanupParts();
      await meta.writeAsString(
        'v=1\nurl=${_currentUrl ?? ''}\nsize=$_total\n'
        'segs=${ranges.length}\n',
        flush: true,
      );
      return _Parts(List<int>.filled(ranges.length, 0));
    }
    try {
      final map = <String, String>{};
      for (final line in meta.readAsLinesSync()) {
        final i = line.indexOf('=');
        if (i > 0) map[line.substring(0, i)] = line.substring(i + 1);
      }
      final ok = map['size'] == '$_total' && map['segs'] == '${ranges.length}';
      if (!ok) {
        onLog?.call('续传信息与当前版本不符，重新下载');
        await _cleanupParts();
        await meta.writeAsString(
          'v=1\nurl=${_currentUrl ?? ''}\nsize=$_total\n'
          'segs=${ranges.length}\n',
          flush: true,
        );
        return _Parts(List<int>.filled(ranges.length, 0));
      }
      final have = <int>[];
      for (var i = 0; i < ranges.length; i++) {
        final f = File(_partPath(i));
        final len = f.existsSync() ? f.lengthSync() : 0;
        have.add(len > ranges[i].length ? ranges[i].length : len);
      }
      return _Parts(have);
    } catch (_) {
      await _cleanupParts();
      return _Parts(List<int>.filled(ranges.length, 0));
    }
  }

  Future<void> _segmentWorker(int index, _Range range) async {
    final partPath = _partPath(index);
    var stalls = 0;
    var attempts = 0;
    while (!_canceled) {
      await _sleepIfPaused();
      if (_canceled) return;

      final file = File(partPath);
      var have = file.existsSync() ? file.lengthSync() : 0;
      if (have > range.length) have = range.length;
      if (have >= range.length) return;

      final url = _nextRoute();
      if (url == null) {
        throw const UpdateDownloadException('所有线路都不可用，下载中断');
      }
      _currentUrl = url;
      attempts++;
      if (attempts > 200) {
        throw UpdateDownloadException('分片 $index 重试次数过多，已停止');
      }

      final client = _newClient();
      _activeClients[index] = client;
      RandomAccessFile? raf;
      try {
        final req = await client
            .getUrl(Uri.parse(url))
            .timeout(_connectTimeout);
        req.headers.set('User-Agent', 'CatsKit');
        req.headers.set('Accept-Encoding', 'identity');
        req.headers.set('Range', 'bytes=${range.start + have}-${range.end}');
        final res = await req.close().timeout(_connectTimeout);
        final code = res.statusCode;
        if (code == HttpStatus.ok) {
          // 线路忽略 Range：整体回退单连接
          await res.drain<void>();
          throw const _RangeUnsupported();
        }
        if (code != HttpStatus.partialContent) {
          await res.drain<void>();
          _killRoute(url, 'HTTP $code');
          continue;
        }
        raf = await File(partPath).open(mode: FileMode.append);
        await for (final chunk in res.timeout(_readTimeout)) {
          if (_canceled) break;
          if (_paused) break;
          await raf.writeFrom(chunk);
          _received += chunk.length;
          _segBytes[index] = (_segBytes[index] ?? 0) + chunk.length;
          _emit();
        }
        stalls = 0;
      } on _RangeUnsupported {
        onLog?.call('该线路不支持 Range，回退单连接');
        rethrow;
      } on TimeoutException {
        stalls++;
        onLog?.call('分片 $index 读超时（第 $stalls 次），重连');
        if (stalls >= 2) _killRoute(url, '多次读超时');
      } on SocketException catch (e) {
        stalls++;
        onLog?.call('分片 $index 连接异常: ${e.message}');
        if (stalls >= 2) _killRoute(url, '多次连接异常');
      } on HttpException catch (e) {
        stalls++;
        onLog?.call('分片 $index HTTP 异常: ${e.message}');
      } finally {
        _activeClients.remove(index);
        try {
          await raf?.close();
        } catch (_) {}
        client.close(force: true);
      }
      if (!_paused && !_canceled) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      }
    }
  }

  // ---------- 单连接（不支持 Range / 大小未知） ----------

  Future<File> _runSingle(_ProbeResult probe) async {
    _segments = 1;
    _phase = UpdateDownloadPhase.downloading;
    _received = 0;
    _lastSpeedMs = 0;
    _emit(force: true);
    final out = File(finalPath);
    if (out.existsSync()) out.deleteSync();
    final tmp = File('$finalPath.part');

    var stalls = 0;
    var attempts = 0;
    while (!_canceled) {
      await _sleepIfPaused();
      final url = _nextRoute();
      if (url == null) {
        throw const UpdateDownloadException('所有线路都不可用，下载中断');
      }
      _currentUrl = url;
      attempts++;
      if (attempts > 200) {
        throw const UpdateDownloadException('重试次数过多，已停止');
      }
      final client = _newClient();
      IOSink? sink;
      try {
        final req = await client
            .getUrl(Uri.parse(url))
            .timeout(_connectTimeout);
        req.headers.set('User-Agent', 'CatsKit');
        req.headers.set('Accept-Encoding', 'identity');
        final res = await req.close().timeout(_connectTimeout);
        final code = res.statusCode;
        if (code != HttpStatus.ok && code != HttpStatus.partialContent) {
          await res.drain<void>();
          _killRoute(url, 'HTTP $code');
          continue;
        }
        if (_total <= 0 && res.contentLength > 0) {
          _total = res.contentLength;
        }
        if (tmp.existsSync()) tmp.deleteSync();
        _received = 0;
        sink = tmp.openWrite();
        await for (final chunk in res.timeout(_readTimeout)) {
          if (_canceled) break;
          if (_paused) break;
          sink.add(chunk);
          _received += chunk.length;
          _emit();
        }
        await sink.flush();
        await sink.close();
        sink = null;
        if (_canceled) throw const _Canceled();
        if (_paused) {
          await _sleepIfPaused();
          return _runSingle(probe);
        }
        if (_total > 0 && _received != _total) {
          throw UpdateDownloadException('下载不完整（$_received / $_total 字节）');
        }
        if (out.existsSync()) out.deleteSync();
        final f = await tmp.rename(finalPath);
        _phase = UpdateDownloadPhase.done;
        _emit(force: true);
        onLog?.call('下载完成: ${f.path}');
        return f;
      } on TimeoutException {
        stalls++;
        onLog?.call('读超时（第 $stalls 次），换线路重试');
        if (stalls >= 2) _killRoute(url, '多次读超时');
      } on SocketException catch (e) {
        stalls++;
        onLog?.call('连接异常: ${e.message}');
        if (stalls >= 2) _killRoute(url, '多次连接异常');
      } finally {
        try {
          await sink?.flush();
          await sink?.close();
        } catch (_) {}
        client.close(force: true);
      }
    }
    throw const _Canceled();
  }

  // ---------- 合并 ----------

  Future<File> _mergeParts(List<_Range> ranges) async {
    final out = File(finalPath);
    final tmp = File('$finalPath.merging');
    if (tmp.existsSync()) tmp.deleteSync();
    final sink = tmp.openWrite();
    var written = 0;
    try {
      for (var i = 0; i < ranges.length; i++) {
        final part = File(_partPath(i));
        if (!part.existsSync()) {
          throw UpdateDownloadException('分片 $i 丢失，请重新下载');
        }
        await for (final chunk in part.openRead()) {
          sink.add(chunk);
          written += chunk.length;
        }
      }
      await sink.flush();
      await sink.close();
    } catch (e) {
      try {
        await sink.close();
      } catch (_) {}
      throw UpdateDownloadException('合并分片失败: $e');
    }
    if (_total > 0 && written != _total) {
      // 保留分片，方便下次续传
      try {
        tmp.deleteSync();
      } catch (_) {}
      throw UpdateDownloadException('分片合并不完整（$written / $_total 字节），已保留分片可重试');
    }

    // 完整性校验（P1）：GitHub 提供了 digest 就比 sha256，否则只靠长度
    final expected = _normalizeSha256(config.expectedSha256);
    if (expected != null) {
      final actual = await _sha256Of(tmp);
      if (actual != expected) {
        try {
          tmp.deleteSync();
        } catch (_) {}
        throw UpdateDownloadException(
          '校验失败（sha256 不一致：期望 ${expected.substring(0, 12)}…，'
          '实际 ${actual.substring(0, 12)}…）',
        );
      }
      onLog?.call('sha256 校验通过');
    }

    if (out.existsSync()) out.deleteSync();
    final f = await tmp.rename(finalPath);
    await _cleanupParts(deleteMeta: true);
    _phase = UpdateDownloadPhase.done;
    _emit(force: true);
    onLog?.call('下载完成: ${f.path}');
    onRouteResult?.call(_currentUrl ?? '', true, _speed);
    return f;
  }

  /// 去掉 `sha256:` 前缀并转小写；非 64 位十六进制返回 null
  static String? _normalizeSha256(String? raw) {
    if (raw == null) return null;
    var s = raw.trim().toLowerCase();
    if (s.startsWith('sha256:')) s = s.substring(7);
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(s)) return null;
    return s;
  }

  /// 流式计算文件 sha256
  static Future<String> _sha256Of(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  // ---------- 工具 ----------

  Future<void> _cleanupParts({bool deleteMeta = true}) async {
    final dir = Directory(config.directory);
    if (!dir.existsSync()) return;
    final prefix = '${config.fileName}.part';
    try {
      for (final e in dir.listSync()) {
        if (e is File &&
            e.path.split(Platform.pathSeparator).last.startsWith(prefix)) {
          if (e.path.endsWith('.part.meta') && !deleteMeta) continue;
          try {
            e.deleteSync();
          } catch (_) {}
        }
      }
      final merging = File('$finalPath.merging');
      if (merging.existsSync()) merging.deleteSync();
    } catch (_) {}
  }

  void _emit({bool force = false}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force && now - _lastEmitMs < 120) return;
    _lastEmitMs = now;
    if (_lastSpeedMs == 0) {
      _lastSpeedMs = now;
      _lastSpeedBytes = _received;
      _speed = 0;
    } else {
      final dt = now - _lastSpeedMs;
      if (dt >= 600) {
        final delta = _received - _lastSpeedBytes;
        _speed = delta * 1000 / dt;
        _lastSpeedBytes = _received;
        _lastSpeedMs = now;
      }
    }
    onProgress?.call(
      UpdateDownloadSnapshot(
        phase: _phase,
        received: _received,
        total: _total,
        bytesPerSecond: _speed,
        url: _currentUrl,
        segments: _segments,
        routesTried: _routesTried,
      ),
    );
  }

  static String _join(String a, String b) => a.endsWith(Platform.pathSeparator)
      ? '$a$b'
      : '$a${Platform.pathSeparator}$b';
}
