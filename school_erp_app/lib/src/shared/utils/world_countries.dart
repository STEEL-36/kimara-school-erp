import 'package:school_erp_app/src/shared/data/world_countries_data.dart';
import 'package:school_erp_app/src/shared/utils/country_flags.dart';

export 'package:school_erp_app/src/shared/data/world_countries_data.dart'
    show WorldCountry, defaultCountryIso, defaultNationalityCountry, nationalityOtherOption, worldCountries;

/// Country names for nationality dropdown (+ [nationalityOtherOption]).
List<String> get nationalityOptions => [
      ...worldCountries.map((c) => c.name),
      nationalityOtherOption,
    ];

const defaultNationality = defaultNationalityCountry;

WorldCountry get defaultWorldCountry =>
    worldCountries.firstWhere((c) => c.iso == defaultCountryIso);

WorldCountry? worldCountryByIso(String? iso) {
  if (iso == null || iso.trim().isEmpty) return null;
  final code = iso.trim().toUpperCase();
  for (final c in worldCountries) {
    if (c.iso == code) return c;
  }
  return null;
}

WorldCountry? worldCountryByName(String? name) {
  if (name == null || name.trim().isEmpty) return null;
  final q = name.trim().toLowerCase();
  for (final c in worldCountries) {
    if (c.name.toLowerCase() == q) return c;
  }
  return null;
}

WorldCountry? worldCountryByDemonym(String? demonym) {
  if (demonym == null || demonym.trim().isEmpty) return null;
  final q = demonym.trim().toLowerCase();
  for (final c in worldCountries) {
    final d = c.demonym;
    if (d != null && d.toLowerCase() == q) return c;
  }
  return null;
}

List<WorldCountry> searchWorldCountries(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return worldCountries;
  return worldCountries.where((c) {
    return c.name.toLowerCase().contains(q) ||
        c.iso.toLowerCase().contains(q) ||
        c.dialCode.contains(q) ||
        (c.demonym?.toLowerCase().contains(q) ?? false);
  }).toList();
}

String? nationalityIsoCode(String nationality) {
  if (nationality == nationalityOtherOption) return null;
  final byName = worldCountryByName(nationality);
  if (byName != null) return byName.iso.toUpperCase();
  final byDemonym = worldCountryByDemonym(nationality);
  if (byDemonym != null) return byDemonym.iso.toUpperCase();
  return null;
}

String nationalityFlagEmoji(String nationality) {
  final iso = nationalityIsoCode(nationality);
  if (iso == null) return otherCountryFlag;
  return countryIsoSymbol(iso);
}

String resolveNationality(String selected, String otherText) {
  if (selected == nationalityOtherOption) {
    final trimmed = otherText.trim();
    return trimmed.isEmpty ? nationalityOtherOption : trimmed;
  }
  return selected;
}

/// Maps a stored nationality string back to dropdown state.
({String option, String other}) parseStoredNationality(String? value) {
  final nat = value?.trim() ?? '';
  if (nat.isEmpty) return (option: defaultNationality, other: '');
  if (nationalityOptions.contains(nat)) return (option: nat, other: '');
  final fromDemonym = worldCountryByDemonym(nat);
  if (fromDemonym != null) return (option: fromDemonym.name, other: '');
  return (option: nationalityOtherOption, other: nat);
}

/// Splits a stored phone value into country and local digits.
({WorldCountry country, String local})? parsePhoneNumber(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final text = raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');

  final sorted = [...worldCountries]..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));
  for (final country in sorted) {
    final dial = country.dialCode;
    final dialDigits = dial.replaceFirst('+', '');
    if (text.startsWith(dial)) {
      return (country: country, local: text.substring(dial.length));
    }
    if (text.startsWith(dialDigits)) {
      return (country: country, local: text.substring(dialDigits.length));
    }
  }

  if (text.startsWith('0')) {
    return (country: defaultWorldCountry, local: text.substring(1));
  }

  return (country: defaultWorldCountry, local: text);
}

String formatPhoneE164(WorldCountry country, String local) {
  var digits = local.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';

  if (digits.startsWith('0')) digits = digits.substring(1);

  final codeDigits = country.dialCode.replaceFirst('+', '');
  if (digits.startsWith(codeDigits)) digits = digits.substring(codeDigits.length);

  return '${country.dialCode}$digits';
}
