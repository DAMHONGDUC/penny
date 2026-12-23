/// The one place for Vietnamese text that is data, not UI: accents to fold and receipt words to look for.
/// UI text lives in the arb files.
abstract final class VietnameseText {
  /// Each plain letter and the accented letters that fold to it.
  static const Map<String, String> accents = <String, String>{
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };

  /// Currency marks a receipt writes after an amount.
  static const String receiptCurrency = r'VND|VNĐ|đ|₫';

  /// Labels a receipt puts before the amount.
  static const String receiptAmountLabel = r'số tiền|amount';

  /// Labels a receipt puts before the transaction code.
  static const String receiptCodeLabel = r'mã giao dịch|mã gd|số tham chiếu|mã tham chiếu|transaction id|reference';

  /// Words in a receipt that name MB Bank.
  static const List<String> receiptMbBank = <String>['mb bank', 'mbbank', 'quân đội'];

  /// Quick note: words that make a sentence money in, or money out; the one that comes first decides.
  static const List<String> incomeWords = <String>[
    'salary', 'lương', 'thưởng', 'nhận', 'được cho', 'được tặng', 'lì xì', 'bán', 'hoàn tiền', 'tiền lãi', 'lãi tiết kiệm', 'cổ tức', 'thu tiền', 'thu nợ', 'thu nhập',
    'trúng số', 'trúng thưởng', 'hoa hồng', 'học bổng', 'mẹ cho', 'bố cho', 'ba cho',
  ];
  static const List<String> expenseWords = <String>[
    'chi', 'mua', 'trả', 'đóng', 'nạp', 'ăn', 'uống', 'tặng', 'biếu', 'mừng', 'gửi', 'nộp', 'thuê', 'đổ', 'cho vay', 'từ thiện', 'phạt',
  ];

  /// Quick note, folded: the lone first words that only say in or out, left out of the title.
  static const String noteIncomeLead = 'thu';
  static const String noteExpenseLead = 'chi';

  /// Quick note, folded: thousand, hundred thousand, million and half, as amounts are typed.
  static const String noteThousand = 'k|nghin|ngan';
  static const String noteHundred = 'tram';
  static const String noteMillion = 'trieu|tr|cu(?!\\s+(?:$noteRoots)(?![a-z]))';

  /// Quick note, folded: what "củ" counts when it is a root to eat, not a million.
  static const String noteRoots = 'khoai|hanh|toi|gung|cai|ca rot|san|sa|nghe|su hao|dau|den';
  static const String noteHalf = 'ruoi';
  static const String noteOtherUnits = 'ty|chuc';

  /// Quick note, folded: words an amount written out always holds one of ("năm mươi nghìn", "hai triệu", "fifty thousand").
  static const Set<String> noteNumberWords = <String>{
    'nghin', 'ngan', 'tram', 'trieu', 'ty', 'ti', 'cu', 'chuc', 'muoi', 'ruoi', 'lit', 'xi',
    'hundred', 'thousand', 'million', 'grand', 'ten', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety',
  };

  /// Quick note: figures written out, by value; the tables follow NeMo's Vietnamese ones (Apache-2.0).
  static const Map<String, int> noteDigits = <String, int>{
    'không': 0, 'một': 1, 'hai': 2, 'ba': 3, 'bốn': 4, 'năm': 5, 'sáu': 6, 'bảy': 7, 'bẩy': 7, 'tám': 8, 'chín': 9, //
  };

  /// Quick note: figures that only stand after another one ("hai mươi mốt", "triệu tư").
  static const Map<String, int> noteDigitEnds = <String, int>{'mốt': 1, 'tư': 4, 'lăm': 5, 'nhăm': 5};
  static const Map<String, int> noteScales = <String, int>{
    'nghìn': 1000, 'ngàn': 1000, 'k': 1000, 'triệu': 1000000, 'tr': 1000000, 'củ': 1000000, 'tỷ': 1000000000, 'tỉ': 1000000000, //
  };
  static const List<String> noteTens = <String>['mươi', 'mười'];
  static const String noteTen = 'mười';
  static const String noteDozen = 'chục';
  static const String noteHundredWord = 'trăm';
  static const List<String> noteHalves = <String>['rưỡi', 'rưởi'];
  static const List<String> noteOdd = <String>['lẻ', 'linh'];
  static const List<String> notePoint = <String>['phẩy', 'chấm'];
  static const String noteMoneyWord = 'tiền';

  /// Quick note: slang for a hundred thousand, and the folded words that make it a measure of liquid instead.
  static const List<String> noteSlangHundred = <String>['lít', 'xị'];
  static const Set<String> noteLiquids = <String>{'xang', 'dau', 'nuoc', 'sua', 'bia', 'ruou', 'nhot', 'mam', 'son', 'tra'};

  /// Quick note: money that is not dong, and folded units and labels whose figures are not money.
  static const Set<String> noteForeign = <String>{'đô', 'usd', 'eur', 'euro', 'won', 'baht'};
  static const String noteMeasures = '%|phan tram|ml|kg|km|gram|gam|gr|g|kwh|calo|kcal|met|m2|so dien';
  static const String noteCodeLabels = 'stk|so tk|so tai khoan|sdt|so dien thoai|so nha|nha so|bien so|ma so|ma don|ma gd|hotline|tong dai';
  static const String notePlaceLabels = 'phong|ngo|hem|ngach|kiet';
  static const String noteYearLabels = 'nam|tet';

  /// The weekday word with its accent lost is also "money in"; only a sentence with no accents may mean the weekday by it.
  static const String noteWeekdayPlain = 'thu';
  static const String noteCurrency = 'vnd|dong|d|₫';

  /// Quick note, folded: days before today said in words.
  static const Map<String, int> noteDaysAgo = <String, int>{
    'today|(?:ngay )?hom nay|bua nay|(?:sang|trua|chieu|toi) (?:hom )?nay|hoi (?:sang|trua|chieu)|vua nay|luc nay|khi nay|hoi nay': 0,
    'yesterday|(?:ngay )?hom qua|bua qua|(?:sang|trua|chieu|toi|dem) (?:hom )?qua': 1,
    '(?:ngay )?hom kia|bua kia|(?:sang|trua|chieu|toi|dem) hom kia': 2,
  };

  /// Quick note, folded: "3 ngày trước", "cách đây 2 tiếng"; the ways to say each unit, then the words around them.
  static const String noteMinutesUnit = 'phut';
  static const String noteHoursUnit = 'tieng|gio';
  static const String noteDaysUnit = 'ngay|hom|bua';
  static const String noteWeeksUnit = 'tuan';
  static const String noteMonthsUnit = 'thang';
  static const String noteYearsUnit = 'nam';
  static const String noteBefore = 'truoc';
  static const String noteSince = 'cach day|cach nay';
  static const String noteHalfOf = 'nửa';

  /// Quick note: hours and months written out.
  static const Map<String, int> noteCounts = <String, int>{
    'mười một': 11, 'mười hai': 12, 'mười': 10, 'một': 1, 'hai': 2, 'ba': 3, 'bốn': 4, 'tư': 4, 'năm': 5, 'sáu': 6, 'bảy': 7, 'tám': 8, 'chín': 9, //
  };

  /// Quick note: weekdays as folded patterns, by `DateTime.weekday`; `(?:)` parts are what may follow.
  static const Map<int, String> noteWeekdays = <int, String>{
    1: 'thu (?:2|hai)|t2',
    2: 'thu (?:3|ba)|t3',
    3: 'thu (?:4|tu)|t4',
    4: 'thu (?:5|nam)|t5',
    5: 'thu (?:6|sau)|t6',
    6: 'thu (?:7|bay)|t7',
    7: 'chu nhat|chua nhat|cn',
  };
  static const String noteLastWeek = 'tuan truoc|tuan roi|tuan qua';
  static const String noteThisWeek = 'tuan nay';
  static const String noteJustGone = 'vua roi|vua qua';

  /// "t3" after this is an airport terminal, not a Tuesday.
  static const String noteTerminal = 'ga';
  static const String noteDay = 'ngay';
  static const String noteEarlyDay = 'mung|mong';
  static const String noteLunar = 'tet|am lich|thang gieng|thang chap';
  static const String noteMonth = 'thang';
  static const String noteAt = 'luc';
  static const String noteHour = 'h|g|gio';
  static const String noteHourShort = 'g';
  static const String noteMinute = 'phut';
  static const String noteLess = 'kem';

  /// Quick note: the parts of a day, by `DayPart` name, and the folded words that make one a meal's name.
  static const Map<String, String> noteDayParts = <String, String>{
    'sáng': 'morning', 'trưa': 'noon', 'chiều': 'afternoon', 'tối': 'evening', 'đêm': 'night', 'khuya': 'night', //
  };
  static const String noteMeals = 'an|bua|com';
  static const String notePartOfDay = 'nay|qua|hom';
  static const String noteAnd = 'va';

  /// Quick note: words left hanging at the end of a title once the amount and day are taken out; fewer are sure
  /// in a sentence typed without accents ("mat" is lost, or an eye).
  static const List<String> noteTrailing = <String>['hết', 'mất', 'giá', 'là', 'vào', 'lúc', 'ngày', 'tổng', 'khoảng', 'và', 'rồi', 'với', 'từ', 'cộng'];
  static const List<String> noteTrailingPlain = <String>['het', 'la', 'vao', 'va', 'roi'];

  /// Quick note: words left hanging at the start of a title.
  static const List<String> noteLeading = <String>['và', 'rồi', 'với', 'va', 'roi', 'hết', 'het'];
}
