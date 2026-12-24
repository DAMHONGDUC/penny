/// Every path the router knows; screens navigate by these, never by typed strings.
final class AppRoutes {
  static const String welcome = '/welcome';
  static const String lock = '/lock';
  /// Where a tap on the home screen widget itself leads (`penny://app/`); goes on to [home].
  static const String root = '/';
  static const String home = '/home';
  static const String signIn = '/sign-in';
  static const String account = '/account';
  static const String transactions = '/transactions';
  static const String stats = '/stats';
  static const String pending = '/pending';
  static const String settings = '/settings';
  static const String add = '/add';
  static const String addCategory = '/add-category';
  static const String scan = '/scan';
  static const String qrConfirm = '/qr-confirm';
  static const String fixedBill = '/fixed-bill';
  static const String fixedBills = '/fixed-bills';
  static const String fixedBillDetail = '/fixed-bill-detail';
  static const String savings = '/savings';
  static const String budget = '/budget';
  static const String logReminder = '/log-reminder';
  static const String search = '/search';
  static const String categories = '/categories';
  static const String transaction = '/transaction';
  static const String bills = '/bills';
  static const String export = '/export';
  static const String applePay = '/apple-pay';
  static const String paymentMethods = '/payment-methods';
  static const String wallets = '/wallets';
  static const String wallet = '/wallet';
  static const String addWallet = '/add-wallet';
  static const String notifications = '/notifications';
  static const String quickNote = '/quick-note';

  /// Query parameter carrying an id ([fixedBill], [transaction]).
  static const String idParam = 'id';

  /// Which pot the savings screen shows: `savings` (default) or `invest`.
  static const String potParam = 'pot';

  static String savingsOf(String pot) => '$savings?$potParam=$pot';

  /// Query parameter of [scan]: `pick` returns the payload instead of opening the confirm screen.
  static const String modeParam = 'mode';

  /// The add page a sheet was dragged into: it takes the sheet's place with no transition.
  static const String expandedParam = 'expanded';
  static const String pickMode = 'pick';

  /// The camera screen opened on its bill photo mode instead of QR.
  static const String receiptMode = 'receipt';

  /// Query parameters of [add] from a `penny://app/add` link (the Apple Pay shortcut): amount as Wallet writes it, and the merchant.
  static const String amountParam = 'amount';
  static const String noteParam = 'note';

  /// Set by the guide's "Try it", so a test run does not count as the shortcut being set up.
  static const String sampleParam = 'sample';

  /// Query parameter of [lock]: where a link was going before the lock stopped it.
  static const String nextParam = 'next';

  /// Query parameter of [addCategory]: `expense` or `income`; of [addWallet]: `credit` opens it on a credit card.
  static const String kindParam = 'kind';

  /// Gate screens; once past them the redirect sends the user home.
  static const Set<String> gates = <String>{welcome, lock};
}
