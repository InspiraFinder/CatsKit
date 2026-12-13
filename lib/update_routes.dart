// 更新包下载线路池（P1/P2）
//
// 参考 ziyuanhuishequ/release-downloader 的做法：
//  - 内置线路表 + 远端 routes.json（12h 拉一次，拉不到用本地缓存/内置表）
//  - 记录每条线路的历史成功率与实测速度，按分数排序
//  - 支持并发测速、固定某条线路
//
// 线路前缀为空字符串 = 直连；其余形如 `https://gh-proxy.com/`。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

/// 一条线路
class UpdateRouteEntry {
  final String name;
  final String prefix;
  const UpdateRouteEntry(this.name, this.prefix);

  bool get isDirect => prefix.isEmpty;

  /// 把原始 GitHub 地址套到这条线路上
  String urlFor(String originalUrl) {
    if (isDirect) return originalUrl;
    final base = prefix.endsWith('/') ? prefix : '$prefix/';
    return '$base$originalUrl';
  }
}

/// 内置线路（顺序即默认优先级；实际顺序会按健康度重排）
const List<UpdateRouteEntry> kBuiltinRoutes = <UpdateRouteEntry>[
  UpdateRouteEntry('直连', ''),
  UpdateRouteEntry('gh-proxy.com', 'https://gh-proxy.com/'),
  UpdateRouteEntry('ghproxy.net', 'https://ghproxy.net/'),
  UpdateRouteEntry('ghproxy.com', 'https://ghproxy.com/'),
  UpdateRouteEntry('ghfast.top', 'https://ghfast.top/'),
  UpdateRouteEntry('gh.xiu2.xyz', 'https://gh.xiu2.xyz/'),
  UpdateRouteEntry('mirror.ghproxy.com', 'https://mirror.ghproxy.com/'),
  UpdateRouteEntry('cors.isteed.cc', 'https://cors.isteed.cc/'),
  UpdateRouteEntry('hub.gitmirror.com', 'https://hub.gitmirror.com/'),
  UpdateRouteEntry('gh-proxy.net', 'https://gh-proxy.net/'),
];

/// 一段时间内的线路表现
class RouteStat {
  int ok;
  int fail;
  double speedBps;
  int lastMs;
  int updatedAtMs;

  RouteStat({
    this.ok = 0,
    this.fail = 0,
    this.speedBps = 0,
    this.lastMs = 0,
    this.updatedAtMs = 0,
  });

  /// 排序分数：成功率优先，其次实测速度
  double get score {
    final total = ok + fail;
    final rate = total == 0 ? 0.5 : ok / total;
    final speedKb = (speedBps / 1024).clamp(0, 2000);
    return rate * 1000 + speedKb;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'ok': ok,
    'fail': fail,
    'speed': speedBps,
    'ms': lastMs,
    'at': updatedAtMs,
  };

  static RouteStat fromJson(Map<String, dynamic> j) => RouteStat(
    ok: (j['ok'] as num?)?.toInt() ?? 0,
    fail: (j['fail'] as num?)?.toInt() ?? 0,
    speedBps: (j['speed'] as num?)?.toDouble() ?? 0,
    lastMs: (j['ms'] as num?)?.toInt() ?? 0,
    updatedAtMs: (j['at'] as num?)?.toInt() ?? 0,
  );
}

/// 单条线路的测速结果
class RouteProbeResult {
  final UpdateRouteEntry route;
  final bool ok;
  final int statusCode;
  final int latencyMs;
  final String? error;
  const RouteProbeResult({
    required this.route,
    required this.ok,
    required this.statusCode,
    required this.latencyMs,
    this.error,
  });
}

/// 线路池：内置 + 远端 + 健康度 + 固定线路
class RoutePool {
  static const String _kHealth = 'updateRouteHealth';
  static const String _kRoutesJson = 'updateRoutesJson';
  static const String _kRoutesAt = 'updateRoutesFetchedAt';
  static const String _kPinned = 'updatePinnedRoute';

  /// 远端线路表 12 小时更新一次
  static const Duration remoteTtl = Duration(hours: 12);

  /// 远端 routes.json 的拉取地址（jsDelivr 在国内通常可用，其余兜底）
  static const List<String> remoteUrls = <String>[
    'https://cdn.jsdelivr.net/gh/InspiraFinder/CatsKit@main/routes.json',
    'https://raw.githubusercontent.com/InspiraFinder/CatsKit/main/routes.json',
    'https://gh-proxy.com/https://raw.githubusercontent.com/InspiraFinder/CatsKit/main/routes.json',
  ];

  final List<UpdateRouteEntry> routes;
  final Map<String, RouteStat> health;
  String pinnedPrefix;

  RoutePool({
    required this.routes,
    required this.health,
    this.pinnedPrefix = '',
  });

  /// 从本地缓存/内置表构造
  static Future<RoutePool> load() async {
    List<UpdateRouteEntry> list = kBuiltinRoutes;
    String pinned = '';
    final health = <String, RouteStat>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      pinned = prefs.getString(_kPinned) ?? '';
      final cached = prefs.getString(_kRoutesJson);
      if (cached != null && cached.isNotEmpty) {
        final parsed = parseRoutesJson(cached);
        if (parsed != null && parsed.isNotEmpty) list = parsed;
      }
      final healthRaw = prefs.getString(_kHealth);
      if (healthRaw != null && healthRaw.isNotEmpty) {
        final j = jsonDecode(healthRaw);
        if (j is Map<String, dynamic>) {
          j.forEach((k, v) {
            if (v is Map<String, dynamic>) health[k] = RouteStat.fromJson(v);
          });
        }
      }
    } catch (_) {}
    return RoutePool(routes: list, health: health, pinnedPrefix: pinned);
  }

  /// 解析 routes.json；格式不符返回 null
  static List<UpdateRouteEntry>? parseRoutesJson(String raw) {
    try {
      final j = jsonDecode(raw);
      final routes = (j is Map<String, dynamic> ? j['routes'] : j) as List?;
      if (routes == null) return null;
      final list = <UpdateRouteEntry>[];
      for (final e in routes) {
        if (e is Map && e['prefix'] is String) {
          final prefix = (e['prefix'] as String).trim();
          final name = (e['name'] as String?)?.trim();
          list.add(
            UpdateRouteEntry(
              (name == null || name.isEmpty)
                  ? (prefix.isEmpty ? '直连' : prefix)
                  : name,
              prefix,
            ),
          );
        }
      }
      return list.isEmpty ? null : list;
    } catch (_) {
      return null;
    }
  }

  RouteStat statOf(String prefix) => health[prefix] ??= RouteStat();

  /// 按分数排序后的线路（固定线路/自定义镜像置顶）
  List<UpdateRouteEntry> ranked({String? customMirror}) {
    final list = <UpdateRouteEntry>[];
    if (customMirror != null && customMirror.trim().isNotEmpty) {
      list.add(UpdateRouteEntry('自定义镜像', customMirror.trim()));
    }
    if (pinnedPrefix.isNotEmpty) {
      for (final r in routes) {
        if (r.prefix == pinnedPrefix) {
          list.add(r);
          break;
        }
      }
    }
    final rest = <MapEntry<int, UpdateRouteEntry>>[
      for (var i = 0; i < routes.length; i++)
        // pinnedPrefix 为空 = 自动，此时不能把「直连（prefix 也是空串）」过滤掉
        if (pinnedPrefix.isEmpty || routes[i].prefix != pinnedPrefix)
          MapEntry<int, UpdateRouteEntry>(i, routes[i]),
    ];
    // 分数相同按原顺序（内置表里直连在最前），保证结果稳定
    rest.sort((a, b) {
      final c = statOf(
        b.value.prefix,
      ).score.compareTo(statOf(a.value.prefix).score);
      return c != 0 ? c : a.key.compareTo(b.key);
    });
    list.addAll(rest.map((e) => e.value));
    return list;
  }

  /// 生成候选下载地址（已排好序）
  List<String> candidates(String originalUrl, {String? customMirror}) {
    final urls = <String>[];
    for (final r in ranked(customMirror: customMirror)) {
      final u = r.urlFor(originalUrl);
      if (!urls.contains(u)) urls.add(u);
    }
    if (!urls.contains(originalUrl)) urls.add(originalUrl);
    return urls;
  }

  /// 记录一次使用结果（下载引擎回调）
  void report(
    String urlOrPrefix, {
    required bool ok,
    double speedBps = 0,
    int? latencyMs,
    bool byUrl = false,
  }) {
    final prefix = byUrl ? _prefixOf(urlOrPrefix) : urlOrPrefix;
    final s = statOf(prefix);
    if (ok) {
      s.ok++;
      if (speedBps > 0) {
        s.speedBps = s.speedBps <= 0
            ? speedBps
            : s.speedBps * 0.6 + speedBps * 0.4;
      }
      if (latencyMs != null && latencyMs > 0) s.lastMs = latencyMs;
    } else {
      s.fail++;
    }
    s.updatedAtMs = DateTime.now().millisecondsSinceEpoch;
  }

  String _prefixOf(String url) {
    for (final r in routes) {
      if (r.isDirect
          ? url.startsWith('https://github.com/')
          : url.startsWith(r.prefix)) {
        return r.prefix;
      }
    }
    return url;
  }

  /// 健康度落盘（调用方自行节流）
  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kHealth,
        jsonEncode(
          health.map((k, v) => MapEntry<String, dynamic>(k, v.toJson())),
        ),
      );
      await prefs.setString(_kPinned, pinnedPrefix);
    } catch (_) {}
  }

  /// 固定线路（'' = 自动）
  Future<void> pin(String prefix) async {
    pinnedPrefix = prefix;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPinned, prefix);
    } catch (_) {}
  }

  /// 远端线路表：过期才拉；拉不到就用缓存/内置（失败静默）
  Future<bool> refreshRemote({bool force = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final at = prefs.getInt(_kRoutesAt) ?? 0;
      final fresh =
          DateTime.now().millisecondsSinceEpoch - at < remoteTtl.inMilliseconds;
      if (!force && fresh) return false;

      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8)
        ..badCertificateCallback = (_, _, _) => true;
      try {
        for (final url in remoteUrls) {
          try {
            final req = await client
                .getUrl(Uri.parse(url))
                .timeout(const Duration(seconds: 8));
            req.headers.set('User-Agent', 'CatsKit');
            final res = await req.close().timeout(const Duration(seconds: 10));
            if (res.statusCode != HttpStatus.ok) {
              await res.drain<void>();
              continue;
            }
            final body = await res.transform(utf8.decoder).join();
            final parsed = parseRoutesJson(body);
            if (parsed == null || parsed.isEmpty) continue;
            await prefs.setString(_kRoutesJson, body);
            await prefs.setInt(
              _kRoutesAt,
              DateTime.now().millisecondsSinceEpoch,
            );
            routes
              ..clear()
              ..addAll(parsed);
            return true;
          } catch (_) {
            continue;
          }
        }
      } finally {
        client.close(force: true);
      }
    } catch (_) {}
    return false;
  }

  /// 并发测速：对每条线路请求 `Range: bytes=0-0`，取首包延迟
  Future<List<RouteProbeResult>> probeAll(
    String sampleUrl, {
    int concurrency = 6,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final list = ranked();
    final results = <RouteProbeResult>[];
    var index = 0;

    Future<void> worker() async {
      while (true) {
        final i = index++;
        if (i >= list.length) return;
        results.add(await _probeOne(list[i], sampleUrl, timeout));
      }
    }

    await Future.wait<void>(<Future<void>>[
      for (var i = 0; i < concurrency; i++) worker(),
    ]);
    // 按可用 + 延迟排序
    results.sort((a, b) {
      if (a.ok != b.ok) return a.ok ? -1 : 1;
      return a.latencyMs.compareTo(b.latencyMs);
    });
    return results;
  }

  Future<RouteProbeResult> _probeOne(
    UpdateRouteEntry route,
    String sampleUrl,
    Duration timeout,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..badCertificateCallback = (_, _, _) => true;
    final sw = Stopwatch()..start();
    try {
      final req = await client
          .getUrl(Uri.parse(route.urlFor(sampleUrl)))
          .timeout(timeout);
      req.headers.set('User-Agent', 'CatsKit');
      req.headers.set('Accept-Encoding', 'identity');
      req.headers.set('Range', 'bytes=0-0');
      final res = await req.close().timeout(timeout);
      final latency = sw.elapsedMilliseconds;
      final code = res.statusCode;
      final ok = code == HttpStatus.ok || code == HttpStatus.partialContent;
      // 只测首包，不下载整包（不支持 Range 的线路会回 200，直接断开）
      res.listen((_) {}, onError: (_) {});
      client.close(force: true);
      report(route.prefix, ok: ok, latencyMs: latency);
      return RouteProbeResult(
        route: route,
        ok: ok,
        statusCode: code,
        latencyMs: latency,
      );
    } catch (e) {
      report(route.prefix, ok: false);
      return RouteProbeResult(
        route: route,
        ok: false,
        statusCode: 0,
        latencyMs: sw.elapsedMilliseconds,
        error: e.toString(),
      );
    } finally {
      client.close(force: true);
    }
  }
}
