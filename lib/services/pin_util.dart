import 'dart:convert';
import 'package:crypto/crypto.dart';

/// PIN is hashed before storage. This is a lightweight local-profile
/// safeguard (kids sharing a device), not bank-grade security — matching
/// the PRD's "name + PIN" identity model (section 4, 10).
String hashPin(String pin) {
  final bytes = utf8.encode('rural_edu_salt_$pin');
  return sha256.convert(bytes).toString();
}
