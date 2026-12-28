import 'package:school_erp_app/src/shared/utils/world_countries.dart';

/// Back-compat alias for phone country selection.
typedef PhoneCountryCode = WorldCountry;

List<PhoneCountryCode> get phoneCountryCodes => worldCountries;

PhoneCountryCode get defaultPhoneCountryCode => defaultWorldCountry;
