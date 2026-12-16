import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Almacenamiento seguro del OTP temporal (Twilio).
class OtpSecureStorage {
  OtpSecureStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _otpKey = 'otp';
  static const _numberKey = 'lastNumber';

  Future<void> saveOtpWithNumber(String otp, String number) async {
    await _storage.write(key: _otpKey, value: otp);
    await _storage.write(key: _numberKey, value: number);
  }

  Future<String?> readOtp() => _storage.read(key: _otpKey);

  Future<String?> readLastNumber() => _storage.read(key: _numberKey);

  Future<void> deleteOtp() => _storage.delete(key: _otpKey);

  Future<bool> validateOtp(String otp) async {
    final stored = await readOtp();
    return stored != null && stored == otp;
  }

  Future<bool> isOtpSaved(String number) async {
    final lastNumber = await readLastNumber();
    final storedOtp = await readOtp();
    return lastNumber == number && storedOtp != null;
  }
}
