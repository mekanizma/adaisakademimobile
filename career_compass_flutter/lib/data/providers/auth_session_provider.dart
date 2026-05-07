import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';

enum UserRole { worker, employer }

class LoginResult {
  const LoginResult({required this.success, this.message});

  final bool success;
  final String? message;
}

class RegisterResult {
  const RegisterResult({required this.success, this.message});

  final bool success;
  final String? message;
}

class AuthSession {
  const AuthSession({
    this.accessToken,
    this.refreshToken,
    this.systemUserId,
    this.role,
    this.firstName,
  });

  final String? accessToken;
  final String? refreshToken;
  final String? systemUserId;
  final UserRole? role;
  final String? firstName;

  bool get isLoggedIn => accessToken != null && accessToken!.isNotEmpty;

  AuthSession copyWith({
    String? accessToken,
    String? refreshToken,
    String? systemUserId,
    UserRole? role,
    String? firstName,
  }) {
    return AuthSession(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      systemUserId: systemUserId ?? this.systemUserId,
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
    );
  }
}

class AuthSessionNotifier extends Notifier<AuthSession> {
  final ApiClient _api = ApiClient();

  @override
  AuthSession build() => const AuthSession();

  Future<LoginResult> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final loginBody = {
        'email': email.trim(),
        'password': password,
        'systemUserType': role == UserRole.employer ? 'Employer' : 'Worker',
        'deviceIdentifier': 'career_compass_flutter',
        'platform': _platformValue(),
      };
      _logLoginRequest(loginBody);
      final res = await _api.post(
        '/SystemUsers/Login',
        body: loginBody,
      );
      _logLoginResponse('SystemUsers/Login', res);
      if (res['isSuccess'] == false) {
        return LoginResult(
          success: false,
          message: res['message']?.toString() ?? 'Giris basarisiz.',
        );
      }
      final data = (res['data'] as Map?)?.cast<String, dynamic>();
      final accessToken = data?['accessToken']?.toString();
      if (accessToken == null || accessToken.isEmpty) {
        return const LoginResult(
          success: false,
          message: 'Token alinamadi.',
        );
      }

      final meRes = await _api.post('/SystemUsers/Me', bearerToken: accessToken);
      _logLoginResponse('SystemUsers/Me', meRes);
      if (meRes['isSuccess'] == false) {
        return LoginResult(
          success: false,
          message: meRes['message']?.toString() ?? 'Kullanici rolu dogrulanamadi.',
        );
      }
      final meData = (meRes['data'] as Map?)?.cast<String, dynamic>() ?? {};
      final hasEmployerId = meData['employerId'] != null;
      final hasWorkerId = meData['workerId'] != null;
      final roleMismatch =
          (role == UserRole.employer && !hasEmployerId) ||
          (role == UserRole.worker && !hasWorkerId);
      if (roleMismatch) {
        return LoginResult(
          success: false,
          message: role == UserRole.employer
              ? 'Bu hesap kurumsal degil. Bireysel giris secin.'
              : 'Bu hesap bireysel degil. Kurumsal giris secin.',
        );
      }

      state = AuthSession(
        accessToken: accessToken,
        refreshToken: data?['refreshToken']?.toString(),
        systemUserId: data?['systemUserId']?.toString(),
        role: role,
        firstName: meData['firstName']?.toString(),
      );
      return const LoginResult(success: true);
    } catch (_) {
      return const LoginResult(
        success: false,
        message: 'Giris sirasinda beklenmeyen bir hata olustu.',
      );
    }
  }

  Future<RegisterResult> register({
    required UserRole role,
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? phone,
    String? employerName,
    String? employerDescription,
    String? employerAddressLine1,
    String? employerAddressCity,
    String? employerAddressCountry,
    String? employerTaxNumber,
  }) async {
    try {
      if (email.trim().isEmpty || password.isEmpty) {
        return const RegisterResult(
          success: false,
          message: 'E-posta ve sifre zorunludur.',
        );
      }

      final body = role == UserRole.worker
          ? <String, dynamic>{
              'email': email.trim(),
              'password': password,
              'firstName': (firstName ?? '').trim().isEmpty
                  ? null
                  : firstName!.trim(),
              'lastName': (lastName ?? '').trim().isEmpty ? null : lastName!.trim(),
              'phone': (phone ?? '').trim().isEmpty ? null : phone!.trim(),
            }
          : <String, dynamic>{
              'email': email.trim(),
              'password': password,
              'firstName': (firstName ?? '').trim().isEmpty
                  ? 'Kurumsal'
                  : firstName!.trim(),
              'lastName': (lastName ?? '').trim().isEmpty ? 'Hesap' : lastName!.trim(),
              'phone': (phone ?? '').trim().isEmpty ? '-' : phone!.trim(),
              'employerName': (employerName ?? '').trim().isEmpty
                  ? 'Yeni Isletme'
                  : employerName!.trim(),
              'employerDescription': (employerDescription ?? '').trim().isEmpty
                  ? null
                  : employerDescription!.trim(),
              'employerAddressLine1': (employerAddressLine1 ?? '').trim().isEmpty
                  ? 'Merkez Ofis'
                  : employerAddressLine1!.trim(),
              'employerAddressCity': (employerAddressCity ?? '').trim().isEmpty
                  ? 'Istanbul'
                  : employerAddressCity!.trim(),
              'employerAddressCountry': (employerAddressCountry ?? '').trim().isEmpty
                  ? 'TR'
                  : employerAddressCountry!.trim(),
              'employerTaxNumber': (employerTaxNumber ?? '').trim().isEmpty
                  ? '0000000000'
                  : employerTaxNumber!.trim(),
            };

      final endpoint = role == UserRole.worker
          ? '/SystemUsers/RegisterWorker'
          : '/SystemUsers/RegisterEmployer';
      if (kDebugMode) {
        final masked = Map<String, dynamic>.from(body);
        masked['password'] = '***';
        debugPrint('[AUTH][REQ] POST $endpoint body=$masked');
      }
      final res = await _api.post(endpoint, body: body);
      if (kDebugMode) {
        debugPrint('[AUTH][RES] POST $endpoint => $res');
      }
      if (res['isSuccess'] == false) {
        return RegisterResult(
          success: false,
          message: res['message']?.toString() ?? 'Kayit basarisiz.',
        );
      }
      return const RegisterResult(success: true);
    } catch (_) {
      return const RegisterResult(
        success: false,
        message: 'Kayit sirasinda beklenmeyen bir hata olustu.',
      );
    }
  }

  String _platformValue() {
    if (defaultTargetPlatform == TargetPlatform.android) return 'Android';
    if (defaultTargetPlatform == TargetPlatform.iOS) return 'iOS';
    return 'Web';
  }

  void _logLoginRequest(Map<String, dynamic> body) {
    if (!kDebugMode) return;
    final masked = Map<String, dynamic>.from(body);
    if (masked.containsKey('password')) masked['password'] = '***';
    debugPrint('[AUTH][REQ] POST /SystemUsers/Login body=$masked');
  }

  void _logLoginResponse(String endpoint, Map<String, dynamic> response) {
    if (!kDebugMode) return;
    debugPrint('[AUTH][RES] POST /$endpoint => $response');
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthSession>(
  AuthSessionNotifier.new,
);
