import 'dart:convert';
import 'dart:io';

import '../services/native_bridge.dart';

typedef UpdateProgressCallback = void Function(double progress, String detail);

class BetaUpdater {
  static const _owner = 'ghostminhtoan';
  static const _repo = 'volume.keys.changer-GMTPC';
  static const _tag = 'beta-flutter';
  static const _assetName = 'Volume-Keys-Changer-GMTPC.apk';

  static Future<String?> downloadAndInstallUpdate({
    required NativeBridge bridge,
    required UpdateProgressCallback onProgress,
    required bool isVi,
  }) async {
    final client = HttpClient()
      ..userAgent = 'Volume-Keys-Changer-GMTPC-Updater'
      ..connectionTimeout = const Duration(seconds: 20);

    try {
      onProgress(
        0.05,
        isVi ? 'Đang kiểm tra bản beta...' : 'Checking beta release...',
      );
      final apiUri = Uri.parse(
        'https://api.github.com/repos/$_owner/$_repo/releases/tags/$_tag',
      );
      final metaReq = await client.getUrl(apiUri);
      metaReq.headers.set('Accept', 'application/vnd.github+json');
      final metaResp = await metaReq.close();

      if (metaResp.statusCode != 200) {
        return 'HTTP ${metaResp.statusCode}';
      }

      final metaBody = await metaResp.transform(utf8.decoder).join();
      final json = jsonDecode(metaBody) as Map<String, dynamic>;
      final assets = json['assets'] as List<dynamic>? ?? [];

      String? downloadUrl;
      for (final item in assets) {
        final m = item as Map<String, dynamic>;
        if (m['name'] == _assetName) {
          downloadUrl = m['browser_download_url'] as String?;
          break;
        }
      }
      if (downloadUrl == null && assets.isNotEmpty) {
        for (final item in assets) {
          final m = item as Map<String, dynamic>;
          final name = (m['name'] as String?) ?? '';
          if (name.toLowerCase().endsWith('.apk')) {
            downloadUrl = m['browser_download_url'] as String?;
            break;
          }
        }
      }
      if (downloadUrl == null || downloadUrl.isEmpty) {
        return isVi
            ? 'Không tìm thấy file APK trong release $_tag'
            : 'No APK asset found in release $_tag';
      }

      final cacheDir = await bridge.getCacheDir();
      if (cacheDir == null || cacheDir.isEmpty) {
        return isVi
            ? 'Không truy cập được bộ nhớ tạm.'
            : 'Unable to access app cache directory.';
      }

      final targetApk = File('$cacheDir/$_assetName');
      final tmpApk = File('$cacheDir/$_assetName.tmp');

      onProgress(
        0.1,
        isVi ? 'Đang tải $_assetName...' : 'Downloading $_assetName...',
      );
      final dlReq = await client.getUrl(Uri.parse(downloadUrl));
      dlReq.followRedirects = true;
      final dlResp = await dlReq.close();
      if (dlResp.statusCode != 200) {
        return 'Download HTTP ${dlResp.statusCode}';
      }

      final total = dlResp.contentLength;
      final sink = tmpApk.openWrite();
      var received = 0;

      try {
        await for (final chunk in dlResp) {
          sink.add(chunk);
          received += chunk.length;
          if (total > 0) {
            final pct = (received / total).clamp(0.0, 1.0);
            final mb = (received / (1024 * 1024)).toStringAsFixed(1);
            final totalMb = (total / (1024 * 1024)).toStringAsFixed(1);
            onProgress(
              pct,
              '$mb / $totalMb MB (${(pct * 100).toStringAsFixed(0)}%)',
            );
          } else {
            final mb = (received / (1024 * 1024)).toStringAsFixed(1);
            onProgress(0.5, '$mb MB');
          }
        }
        await sink.flush();
        await sink.close();
        if (await tmpApk.length() < 1024) {
          throw const FileSystemException('Downloaded APK is empty or invalid');
        }
        if (await targetApk.exists()) {
          await targetApk.delete();
        }
        await tmpApk.rename(targetApk.path);
      } finally {
        if (await tmpApk.exists()) {
          try {
            await tmpApk.delete();
          } catch (_) {}
        }
      }

      onProgress(
        1.0,
        isVi ? 'Đang mở trình cài đặt...' : 'Opening installer...',
      );
      final result = await bridge.installApk(targetApk.path);
      if (result == 'NEEDS_PERMISSION') {
        return isVi
            ? 'Vui lòng cho phép cài đặt từ nguồn không xác định rồi nhấn Update Beta lại.'
            : 'Please allow installing unknown apps, then tap Update Beta again.';
      }
      if (result != 'OK') {
        return result ??
            (isVi ? 'Không thể mở trình cài đặt.' : 'Failed to open installer.');
      }
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      client.close(force: true);
    }
  }
}
