import 'package:flutter/foundation.dart' show kReleaseMode;

// Base URL API. Disalin dari lib/helper/app_setting.dart (aplikasi lama) supaya
// redesign berdiri sendiri. Ganti di sini saja kalau server berubah.
class Environment {
  Environment._();

  static const String baseUrlLogin = 'https://api.fr-hrm.com/api-users-new/public/api'; // HRM
  static const String baseUrl = 'https://api.fr-hrm.com/api-employee-self-service/public/api';

  /// api-portal-recruitment: persetujuan CV kandidat di MSS (`/mss/screening-reviews`), token ESS yang sama.
  static const String baseUrlPortalRecruitment = 'https://api.fr-hrm.com/api-portal-recruitment/public/api';

  /// Lewati cek sertifikat HTTPS. Hanya untuk server uji, hanya di debug: --dart-define=ALLOW_BAD_CERT=true.
  static const bool allowBadCertificate = !kReleaseMode && bool.fromEnvironment('ALLOW_BAD_CERT');

  /// Versi yang ditampilkan di Splash, Login dan Profile. Samakan dengan `version` di pubspec.yaml.
  static const String appVersion = '1.0.0';
}
