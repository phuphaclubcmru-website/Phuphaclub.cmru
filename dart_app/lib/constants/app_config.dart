import 'package:shared_preferences/shared_preferences.dart';

// app_config.dart
// กำหนดค่าคอนฟิกพื้นฐานสำหรับการเชื่อมต่อ API และไฟล์ของระบบชมรมเพื่อนภูผา
// ใช้โฮสต์ HTTPS ถาวรโดยตรง ไม่ดึง URL จาก Tunnel ชั่วคราว
class AppConfig {
  // ชื่อของแอพพลิเคชัน
  static const String appName = 'ชมรมเพื่อนภูผา';
  static const String universityName = 'มหาวิทยาลัยราชภัฏเชียงใหม่';

  // URL หลักของเว็บไซต์และ API บน InfinityFree
  static const String _defaultUrl = 'https://phuphaclub.ct.ws';

  // ตัวแปรเก็บ URL ปัจจุบันที่ใช้งานจริงในหน่วยความจำ
  static String _runtimeUrl = _defaultUrl;

  // คีย์สำหรับลบ URL เก่าที่เคยบันทึกไว้ในเครื่อง
  static const String _prefKey = 'phupha_cached_server_url';

  static String get baseUrl => _runtimeUrl.trim().replaceFirst(RegExp(r'/+$'), '');

  // รับเฉพาะ URL ของโฮสต์ถาวร เพื่อป้องกัน Tunnel เก่าหรือ URL ที่ไม่ปลอดภัย
  static bool _isTrustedServerUrl(String value) {
    final candidate = Uri.tryParse(value.trim());
    final trusted = Uri.tryParse(_defaultUrl.trim());
    return candidate != null &&
        trusted != null &&
        candidate.scheme == 'https' &&
        candidate.hasAuthority &&
        candidate.userInfo.isEmpty &&
        candidate.host.toLowerCase() == trusted.host.toLowerCase() &&
        candidate.query.isEmpty &&
        candidate.fragment.isEmpty;
  }

  static bool get isConfigured {
    return _isTrustedServerUrl(baseUrl);
  }

  // URL สำหรับเรียกใช้งานไฟล์ API หลัก
  static String get apiUrl => '$baseUrl/api.php';

  // URL สำหรับแสดงผลรูปภาพที่อัปโหลดไว้บนเซิร์ฟเวอร์
  static String get uploadsUrl => '$baseUrl/uploads';

  // ตั้งค่าจากโฮสต์ถาวรและลบ URL Tunnel เก่าที่เคยบันทึกไว้ในเครื่อง
  static Future<void> init() async {
    _runtimeUrl = _defaultUrl;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefKey);
    } catch (_) {}
  }

  // คงเมธอดเดิมไว้ให้โค้ดที่เรียกใช้เดิมไม่พัง แต่ใช้ URL ถาวรเท่านั้น
  static Future<String> syncLatestUrl() async {
    _runtimeUrl = _defaultUrl;
    return baseUrl;
  }

  // ฟังก์ชันช่วยสร้าง URL เต็มสำหรับรูปภาพ
  static String get FullImageUrl => '$uploadsUrl/';
  static String getFullImageUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) {
      return '';
    }
    if (relativePath.startsWith('http://') ||
        relativePath.startsWith('https://')) {
      return relativePath;
    }
    // หากขึ้นต้นด้วย uploads/ ให้ต่อกับ baseUrl ได้โดยตรง
    if (relativePath.startsWith('uploads/')) {
      return '$baseUrl/$relativePath';
    }
    return '$uploadsUrl/$relativePath';
  }
}
