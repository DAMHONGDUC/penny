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

  /// Words that name a built-in category, by its id; a word typed without accents matches as well.
  static const Map<String, List<String>> categoryWords = <String, List<String>>{
    'food': <String>['ăn sáng', 'ăn trưa', 'ăn tối', 'ăn', 'cơm', 'phở', 'bún', 'bánh mì', 'bánh cuốn', 'xôi', 'cháo', 'mì', 'hủ tiếu', 'lẩu', 'gà rán', 'kfc', 'lotteria', 'pizza', 'jollibee', 'mcdonald', 'breakfast', 'lunch', 'dinner', 'pho'],
    'coffee': <String>['cà phê', 'cafe', 'cf', 'coffee', 'highlands', 'starbucks', 'phúc long', 'the coffee house', 'cộng cà phê', 'katinat', 'trung nguyên', 'bạc xỉu'],
    'tea': <String>['trà sữa', 'trà đá', 'trà chanh', 'gong cha', 'koi', 'tocotoco', 'mixue', 'ding tea'],
    'beer': <String>['bia', 'rượu', 'nhậu', 'beer'],
    'restaurant': <String>['nhà hàng', 'buffet', 'haidilao', 'gogi', 'kichi kichi', 'manwah'],
    'delivery': <String>['grabfood', 'grab food', 'shopeefood', 'shopee food', 'befood', 'giao đồ ăn'],
    'snack': <String>['ăn vặt', 'bim bim', 'kem', 'bánh tráng', 'bánh kẹo', 'kẹo'],
    'grocery': <String>['đi chợ', 'siêu thị', 'winmart', 'vinmart', 'bách hoá xanh', 'bách hóa xanh', 'coopmart', 'co.opmart', 'big c', 'lotte mart', 'aeon', 'rau', 'thịt', 'trái cây', 'hoa quả', 'gạo', 'trứng'],
    'transport': <String>['grab', 'xanh sm', 'gojek', 'be bike', 'xe ôm', 'đi lại', 'gửi hàng', 'tàu điện', 'metro', 'vé tàu'],
    'taxi': <String>['taxi', 'mai linh', 'vinasun'],
    'bus': <String>['xe buýt', 'xe bus', 'vé xe', 'xe khách'],
    'fuel': <String>['xăng', 'đổ xăng', 'petrolimex', 'sạc xe', 'dầu xe'],
    'parking': <String>['gửi xe', 'đỗ xe', 'đậu xe', 'bãi xe'],
    'car_care': <String>['rửa xe', 'thay nhớt', 'thay dầu', 'bảo dưỡng xe', 'vá xe', 'sửa xe'],
    'toll': <String>['phí đường bộ', 'cầu đường', 'vetc', 'epass'],
    'shopping': <String>['mua sắm', 'shopee', 'lazada', 'tiki', 'tiktok shop', 'amazon', 'taobao'],
    'clothes': <String>['quần áo', 'áo', 'quần', 'váy', 'giày', 'dép', 'uniqlo', 'zara', 'h&m'],
    'cosmetics': <String>['mỹ phẩm', 'son môi', 'kem chống nắng', 'hasaki', 'guardian', 'nước hoa'],
    'haircut': <String>['cắt tóc', 'gội đầu', 'làm tóc', 'nhuộm tóc'],
    'beauty': <String>['làm đẹp', 'spa', 'làm móng', 'nail', 'massage'],
    'electronics': <String>['điện máy xanh', 'thế giới di động', 'cellphones', 'fpt shop', 'laptop', 'tai nghe', 'bàn phím', 'chuột máy tính'],
    'furniture': <String>['nội thất', 'ikea', 'sofa', 'tủ quần áo', 'bàn ghế'],
    'household': <String>['đồ gia dụng', 'bột giặt', 'nước giặt', 'nước rửa bát', 'giấy vệ sinh', 'nồi', 'chảo'],
    'rent': <String>['tiền nhà', 'thuê nhà', 'tiền trọ', 'thuê trọ', 'tiền phòng'],
    'housing': <String>['phí chung cư', 'phí quản lý'],
    'electric': <String>['tiền điện', 'hoá đơn điện', 'hóa đơn điện', 'evn'],
    'water': <String>['tiền nước', 'hoá đơn nước', 'hóa đơn nước'],
    'gas': <String>['đổi gas', 'bình gas', 'tiền gas', 'gas'],
    'internet': <String>['internet', 'wifi', 'tiền mạng', 'fpt telecom'],
    'phone': <String>['tiền điện thoại', 'nạp điện thoại', 'thẻ cào', 'nạp thẻ', 'viettel', 'vinaphone', 'mobifone', '4g', '5g', 'data'],
    'repair': <String>['sửa chữa', 'sửa nhà', 'sửa điện', 'thợ'],
    'laundry': <String>['giặt là', 'giặt ủi', 'giặt đồ', 'giặt sấy'],
    'medicine': <String>['thuốc', 'nhà thuốc', 'long châu', 'pharmacity', 'an khang', 'vitamin'],
    'hospital': <String>['bệnh viện', 'phòng khám', 'khám bệnh', 'xét nghiệm', 'viện phí'],
    'dentist': <String>['nha khoa', 'nhổ răng', 'trám răng', 'niềng răng', 'răng'],
    'health': <String>['sức khoẻ', 'sức khỏe'],
    'insurance': <String>['bảo hiểm', 'bhyt', 'bhxh'],
    'sport': <String>['gym', 'yoga', 'đá bóng', 'cầu lông', 'pickleball', 'tennis', 'bơi', 'thể thao', 'chạy bộ'],
    'movie': <String>['xem phim', 'cgv', 'vé phim', 'lotte cinema', 'rạp phim'],
    'music': <String>['spotify', 'nhạc', 'concert', 'zing mp3'],
    'game': <String>['game', 'steam', 'nạp game', 'playstation', 'nintendo'],
    'karaoke': <String>['karaoke'],
    'party': <String>['tiệc', 'liên hoan', 'sinh nhật'],
    'entertainment': <String>['giải trí', 'công viên', 'sở thú'],
    'subscription': <String>['netflix', 'youtube premium', 'icloud', 'google one', 'gia hạn gói', 'office 365'],
    'ai': <String>['chatgpt', 'openai', 'claude', 'gemini', 'midjourney', 'cursor', 'copilot'],
    'book': <String>['sách', 'truyện', 'fahasa'],
    'course': <String>['khoá học', 'khóa học', 'udemy', 'ielts', 'coursera'],
    'education': <String>['học phí', 'tiền học', 'học thêm', 'gia sư'],
    'stationery': <String>['văn phòng phẩm', 'bút', 'vở'],
    'travel': <String>['du lịch', 'vé máy bay', 'vietjet', 'vietnam airlines', 'bamboo airways', 'traveloka', 'tour'],
    'hotel': <String>['khách sạn', 'homestay', 'airbnb', 'agoda', 'booking.com', 'resort'],
    'dating': <String>['hẹn hò'],
    'gifts': <String>['quà', 'mừng cưới', 'đám cưới', 'phong bì', 'quà tặng'],
    'flower': <String>['hoa tươi', 'bó hoa', 'lẵng hoa'],
    'pets': <String>['thú cưng', 'chó', 'mèo', 'thú y', 'hạt cho mèo'],
    'baby': <String>['bỉm', 'tã', 'sữa bột', 'sữa cho con'],
    'kids': <String>['cho con', 'đồ chơi'],
    'parents': <String>['biếu bố mẹ', 'biếu ba mẹ', 'gửi bố mẹ', 'gửi ba mẹ', 'cho mẹ', 'cho bố'],
    'charity': <String>['từ thiện', 'quyên góp', 'ủng hộ'],
    'temple': <String>['đi chùa', 'công đức', 'cúng', 'lễ chùa'],
    'tax': <String>['thuế', 'đóng thuế'],
    'loan': <String>['trả nợ', 'trả góp', 'vay', 'tiền lãi vay'],
    'fee': <String>['phí chuyển tiền', 'phí ngân hàng', 'phí thường niên', 'phí dịch vụ', 'sms banking'],
    'fine': <String>['phạt', 'nộp phạt', 'phạt nguội'],
    'savings': <String>['tiết kiệm', 'gửi tiết kiệm'],
    'invest': <String>['mua vàng', 'chứng khoán', 'cổ phiếu', 'chứng chỉ quỹ'],
    'salary': <String>['lương', 'salary'],
    'bonus': <String>['thưởng', 'thưởng tết'],
    'selling': <String>['bán đồ', 'bán', 'thanh lý'],
    'freelance': <String>['freelance', 'dự án ngoài'],
    'income_interest': <String>['tiền lãi', 'lãi tiết kiệm', 'lãi ngân hàng'],
    'income_dividend': <String>['cổ tức'],
    'income_rent': <String>['cho thuê nhà', 'thu tiền nhà', 'thu tiền trọ'],
    'income_overtime': <String>['tăng ca', 'làm thêm giờ'],
    'income_commission': <String>['hoa hồng'],
    'income_teaching': <String>['tiền dạy', 'dạy thêm'],
    'income_scholarship': <String>['học bổng'],
    'income_pension': <String>['lương hưu'],
    'income_family': <String>['bố mẹ cho', 'ba mẹ cho', 'mẹ cho', 'bố cho'],
    'income_gift': <String>['lì xì', 'được tặng'],
    'income_prize': <String>['trúng thưởng', 'trúng số', 'giải thưởng'],
    'income_refund': <String>['hoàn tiền', 'refund'],
    'income_cashback': <String>['cashback'],
    'income_debt_back': <String>['trả lại tiền', 'thu nợ', 'đòi nợ'],
  };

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

  /// Shop bill, folded: labels before the total to pay, the most certain first.
  static const List<String> billTotals = <String>[
    'tong thanh toan', 'khach phai tra', 'khach can tra', 'can thanh toan', 'phai thanh toan', 'tong tien thanh toan', 'thanh toan', 'grand total', 'total due', 'amount due',
    'tong cong', 'tong tien', 'tong so tien', 'thanh tien', 'total', 'cong tien hang', 'tong',
  ];

  /// Shop bill, folded: lines with a figure that is not the total.
  static const List<String> billNotTotals = <String>[
    'khach dua', 'tien thua', 'tra lai', 'giam gia', 'chiet khau', 'khuyen mai', 'tien mat', 'subtotal', 'sub total', 'tong so luong', 'tong sl', 'tong mon', 'tien thue', 'thue vat', 'thue gtgt', 'tien vat', 'discount', 'change', 'diem',
    'phuong thuc', 'hinh thuc',
  ];

  /// Shop bill, folded: heading lines that are not the shop's name.
  static const List<String> billHeadings = <String>[
    'hoa don', 'phieu', 'bill', 'receipt', 'invoice', 'dia chi', 'd/c', 'dc:', 'sdt', 'dien thoai', 'hotline', 'tel', 'mst', 'ma so thue', 'website', 'www', 'ngay', 'so hd', 'thu ngan', 'ban:', 'xin chao', 'welcome',
  ];
}
