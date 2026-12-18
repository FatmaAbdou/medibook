
import '../variant.dart';

String? validatePatientName(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Enter the patient name';
  }
  return null;
}

String? validatePhone(String? v) {
  final phone = v?.trim() ?? '';

  if (phone.isEmpty) {
    return 'Enter a phone number';
  }
  if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
    return 'Phone number must contain digits only';
  }
  if (phone.length != 11) {
    return 'Phone number must be 11 digits';
  }
  if (!phone.startsWith(Variant.phonePrefix)) {
    return 'Phone number must start with ${Variant.phonePrefix}';
  }
  return null;
}

String? validateDate(String? v) {
  return v == null || v.isEmpty ? 'Choose a date' : null;
}

String? validateTime(String? v) {
  return v == null || v.isEmpty ? 'Choose a time' : null;
}
