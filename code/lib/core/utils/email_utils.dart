import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';

String phoneToEmail(String phone) {
  final normalized = phone.replaceAll(RegExp(r'[\s\-\.]'), '');
  return '$normalized@kiotpro.pos';
}

Either<Failure, String> validateAndConvertPhone(String phone) {
  final normalized = phone.replaceAll(RegExp(r'[\s\-\.]'), '');
  if (normalized.isEmpty) {
    return Left(const Failure('Số điện thoại không được để trống'));
  }
  final phoneRegex = RegExp(r'^(0[3-9]\d{8}|84[3-9]\d{8})$');
  if (!phoneRegex.hasMatch(normalized)) {
    return Left(const Failure('Số điện thoại không hợp lệ'));
  }
  return Right(phoneToEmail(normalized));
}
