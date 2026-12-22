import 'package:phone_numbers_parser/phone_numbers_parser.dart';

class NumberFun {
  static String formatNumber(String number) {
    Iterable<PhoneNumber> country;
    country = PhoneNumber.findPotentialPhoneNumbers(number);
    return country.firstOrNull?.format(format: PhoneNumberFormat.nsn) ?? number;
  }

  static String formatNumberWithLada(String number) {
    Iterable<PhoneNumber> country;
    country = PhoneNumber.findPotentialPhoneNumbers(number);
    String? lada = country.firstOrNull?.countryCode;
    return "$lada${country.firstOrNull?.format(format: PhoneNumberFormat.nsn) ?? "0"}";
  }

  static String formatNumberWithLadaAndParentheses(String? number) {
    if (number == null) return "Ø";
    Iterable<PhoneNumber> country;
    country = PhoneNumber.findPotentialPhoneNumbers(number);
    String? lada = country.firstOrNull?.countryCode;
    return "($lada) ${country.firstOrNull?.format(format: PhoneNumberFormat.nsn) ?? "0"}";
  }

  static String? onlyLada(String? number) {
    if (number == null) return null;
    Iterable<PhoneNumber> country;
    country = PhoneNumber.findPotentialPhoneNumbers(number);
    String? lada = country.firstOrNull?.countryCode;
    return lada;
  }
}
