class CurrencyInfo {
  final String code;
  final String name;
  final String symbol;
  final double usdRate;
  final int decimalDigits;

  const CurrencyInfo(
    this.code,
    this.name,
    this.symbol,
    this.usdRate, {
    this.decimalDigits = 2,
  });
}

// Tiền tệ không có phần thập phân (0 chữ số lẻ) theo chuẩn ISO 4217.
const _zeroDecimalCodes = <String>{
  'BIF', 'CLP', 'DJF', 'GNF', 'HUF', 'IDR', 'ISK', 'JPY',
  'KMF', 'KRW', 'PYG', 'RWF', 'UGX', 'VND', 'VUV', 'XAF', 'XOF', 'XPF',
};

// Tiền tệ dùng 3 chữ số thập phân theo chuẩn ISO 4217.
const _threeDecimalCodes = <String>{
  'BHD', 'IQD', 'JOD', 'KWD', 'LYD', 'OMR', 'TND',
};

int defaultDecimalDigits(String code) {
  if (_zeroDecimalCodes.contains(code)) return 0;
  if (_threeDecimalCodes.contains(code)) return 3;
  return 2;
}

// Tỷ giá tham chiếu offline: 1 đơn vị tiền tệ = bao nhiêu USD.
// Danh sách mã ISO 4217 đầy đủ giúp người dùng chọn được mọi loại tiền.
const _rates = <String, double>{
  'USD': 1,
  'EUR': 1.08,
  'GBP': 1.27,
  'VND': .000039,
  'CNY': .138,
  'JPY': .0063,
  'KRW': .00074,
  'THB': .0277,
  'SGD': .75,
  'MYR': .22,
  'IDR': .000061,
  'PHP': .0177,
  'INR': .012,
  'AUD': .65,
  'CAD': .72,
  'CHF': 1.13,
  'HKD': .128,
  'NZD': .60,
  'TWD': .031,
  'AED': .272,
  'SAR': .267,
  'BRL': .20,
  'MXN': .058,
  'ZAR': .055,
  'RUB': .011,
  'TRY': .031,
  'PLN': .23,
  'SEK': .088,
  'NOK': .086,
  'DKK': .134,
  'CZK': .041,
  'HUF': .0025,
  'ILS': .27,
  'KWD': 3.25,
  'BHD': 2.65,
  'QAR': .275,
  'OMR': 2.60,
  'KZT': .0022,
  'UAH': .024,
  'EGP': .021,
  'NGN': .00063,
};

const _names = <String, String>{
  'USD': 'Đô la Mỹ',
  'EUR': 'Euro',
  'GBP': 'Bảng Anh',
  'VND': 'Việt Nam đồng',
  'CNY': 'Nhân dân tệ Trung Quốc',
  'JPY': 'Yên Nhật',
  'KRW': 'Won Hàn Quốc',
  'THB': 'Baht Thái',
  'SGD': 'Đô la Singapore',
  'MYR': 'Ringgit Malaysia',
  'IDR': 'Rupiah Indonesia',
  'PHP': 'Peso Philippines',
  'INR': 'Rupee Ấn Độ',
  'AUD': 'Đô la Úc',
  'CAD': 'Đô la Canada',
  'CHF': 'Franc Thụy Sĩ',
  'HKD': 'Đô la Hồng Kông',
  'NZD': 'Đô la New Zealand',
  'TWD': 'Đô la Đài Loan',
  'AED': 'Dirham UAE',
  'SAR': 'Riyal Ả Rập Xê Út',
  'BRL': 'Real Brazil',
  'MXN': 'Peso Mexico',
  'ZAR': 'Rand Nam Phi',
  'RUB': 'Rúp Nga',
  'TRY': 'Lira Thổ Nhĩ Kỳ',
  'PLN': 'Zloty Ba Lan',
  'SEK': 'Krona Thụy Điển',
  'NOK': 'Krone Na Uy',
  'DKK': 'Krone Đan Mạch',
  'CZK': 'Koruna Séc',
  'HUF': 'Forint Hungary',
  'ILS': 'Shekel Israel',
  'KWD': 'Dinar Kuwait',
  'BHD': 'Dinar Bahrain',
  'QAR': 'Riyal Qatar',
  'OMR': 'Rial Oman',
  'KZT': 'Tenge Kazakhstan',
  'UAH': 'Hryvnia Ukraine',
  'EGP': 'Bảng Ai Cập',
  'NGN': 'Naira Nigeria',
};

const _symbols = <String, String>{
  'USD': '\$',
  'EUR': '€',
  'GBP': '£',
  'VND': '₫',
  'CNY': '¥',
  'JPY': '¥',
  'KRW': '₩',
  'THB': '฿',
  'INR': '₹',
  'RUB': '₽',
  'TRY': '₺',
  'ILS': '₪',
  'PLN': 'zł',
  'KZT': '₸',
};

// ISO 4217 codes not in the rate table still appear in the picker. Their
// reference rate can be updated later without changing account data.
final _allCodes =
    'AED AFN ALL AMD ANG AOA ARS AUD AWG AZN BAM BBD BDT BGN BHD BIF BMD BND BOB BOV BRL BSD BTN BWP BYN BZD CAD CDF CHE CHF CHW CLF CLP CNY COP COU CRC CUC CUP CVE CZK DJF DKK DOP DZD EGP ERN ETB EUR FJD FKP GBP GEL GHS GIP GMD GNF GTQ GYD HKD HNL HTG HUF IDR ILS INR IQD IRR ISK JMD JOD JPY KES KGS KHR KMF KPW KRW KWD KYD KZT LAK LBP LKR LRD LSL LYD MAD MDL MGA MKD MMK MNT MOP MRU MUR MVR MWK MXN MXV MYR MZN NAD NGN NIO NOK NPR NZD OMR PAB PEN PGK PHP PKR PLN PYG QAR RON RSD RUB RWF SAR SBD SCR SDG SEK SGD SHP SLE SLL SOS SRD SSP STN SVC SYP SZL THB TJS TMT TND TOP TRY TTD TWD TZS UAH UGX USD USN UYI UYU UYW UZS VED VES VND VUV WST XAF XAG XAU XBA XBB XBC XBD XCD XDR XOF XPD XPF XPT XSU XTS XUA XXX YER ZAR ZMW ZWL'
        .split(' ');

CurrencyInfo currencyInfo(String code) => CurrencyInfo(
  code,
  _names[code] ?? code,
  _symbols[code] ?? code,
  _rates[code] ?? 1,
  decimalDigits: defaultDecimalDigits(code),
);

bool hasCurrencyRate(String code) => _rates.containsKey(code);

List<CurrencyInfo> get allCurrencies =>
    _allCodes.map(currencyInfo).toList(growable: false);
