import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_style.dart';

/// Every icon the app draws, and the sizes they come in.
final class AppIcons {
  static const IconData back = Icons.chevron_left_rounded;
  static const IconData backAndroid = Icons.arrow_back_rounded;
  static const IconData chevron = Icons.chevron_right_rounded;
  static const IconData chevronUp = Icons.expand_less_rounded;
  static const IconData chevronDown = Icons.expand_more_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData add = Icons.add_rounded;
  static const IconData home = Icons.home_outlined;
  static const IconData homeOn = Icons.home_rounded;
  static const IconData stats = Icons.bar_chart_rounded;
  static const IconData list = Icons.format_list_bulleted_rounded;
  static const IconData filter = Icons.filter_list_rounded;
  static const IconData table = Icons.table_chart_outlined;
  static const IconData document = Icons.description_outlined;
  static const IconData radioOn = Icons.radio_button_checked_rounded;
  static const IconData radioOff = Icons.radio_button_unchecked_rounded;
  static const IconData expand = Icons.keyboard_arrow_down_rounded;
  static const IconData paymentMethods = Icons.account_balance_wallet_outlined;
  static const IconData zoom = Icons.open_in_full_rounded;
  static const IconData manual = Icons.edit_outlined;
  static const IconData incomeArrow = Icons.south_rounded;
  static const IconData settings = Icons.tune_rounded;
  static const IconData lock = Icons.lock_outline_rounded;
  static const IconData faceId = Icons.face_retouching_natural_outlined;
  static const IconData fingerprint = Icons.fingerprint_rounded;
  static const IconData phone = Icons.smartphone_rounded;
  static const IconData cloud = Icons.cloud_outlined;
  static const IconData check = Icons.check_rounded;
  static const IconData info = Icons.info_outline_rounded;
  static const IconData warning = Icons.error_outline_rounded;
  static const IconData delete = Icons.delete_outline_rounded;
  static const IconData themeAuto = Icons.smartphone_outlined;
  static const IconData themeLight = Icons.light_mode_outlined;
  static const IconData themeDark = Icons.dark_mode_outlined;
  /// The quick note, and what Gemini read: Google's own mark may not stand on a third-party button without its approval.
  static const IconData quickNote = Icons.auto_awesome;
  static const IconData send = Icons.arrow_upward_rounded;
  static const IconData mic = Icons.mic_none_rounded;
  static const IconData stop = Icons.stop_circle_outlined;
  static const IconData qr = Icons.qr_code_scanner_rounded;
  static const IconData photo = Icons.photo_library_outlined;
  static const IconData download = Icons.download_rounded;
  static const IconData camera = Icons.photo_camera_outlined;
  static const IconData place = Icons.place_outlined;
  static const IconData currentLocation = Icons.my_location_rounded;
  static const IconData bell = Icons.notifications_none_rounded;
  static const IconData bellOn = Icons.notifications_rounded;
  static const IconData bellOff = Icons.notifications_off_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData export = Icons.ios_share_rounded;
  static const IconData exportAndroid = Icons.share_outlined;
  static const IconData receipt = Icons.receipt_long_outlined;

  /// A payment of a fixed bill, beside its yellow amount.
  static const IconData fixedBill = Icons.event_repeat_rounded;
  static const IconData applePay = Icons.contactless_rounded;
  static const IconData copy = Icons.copy_rounded;
  static const IconData edit = Icons.edit_outlined;
  static const IconData budget = Icons.speed_rounded;
  static const IconData moveEarlier = Icons.arrow_back_rounded;
  static const IconData moveLater = Icons.arrow_forward_rounded;
  static const IconData hidden = Icons.visibility_off_outlined;
  static const IconData visible = Icons.visibility_outlined;
  static const IconData calendar = Icons.event_outlined;
  static const IconData bank = Icons.account_balance_outlined;
  static const IconData account = Icons.person_outline_rounded;
  static const IconData cash = Icons.payments_outlined;
  static const IconData eWallet = Icons.account_balance_wallet_outlined;
  static const IconData creditCard = Icons.credit_card_outlined;
  /// A clock in a half-dashed circle: waiting, not done yet.
  static const IconData pending = Icons.history_toggle_off_rounded;
  static const IconData paid = Icons.verified_rounded;
  static const IconData categories = Icons.category_outlined;
  static const IconData restore = Icons.restart_alt_rounded;
  static const IconData up = Icons.arrow_upward_rounded;
  static const IconData down = Icons.arrow_downward_rounded;
  static const IconData flat = Icons.remove_rounded;
  static const IconData shuffle = Icons.shuffle_rounded;
  static const IconData customColor = Icons.palette_outlined;

  /// Category icons by the key stored on each category; unknown keys fall back to [other].
  static const Map<String, IconData> category = <String, IconData>{
    'food': Icons.local_cafe_outlined,
    'transport': Icons.directions_car_outlined,
    'shopping': Icons.shopping_bag_outlined,
    'housing': Icons.home_outlined,
    'bills': Icons.bolt_outlined,
    'health': Icons.medical_services_outlined,
    'entertainment': Icons.sports_esports_outlined,
    'dating': Icons.favorite_border_rounded,
    'education': Icons.menu_book_outlined,
    'gifts': Icons.card_giftcard_outlined,
    'savings': Icons.savings_outlined,
    'card': Icons.credit_card_outlined,
    'salary': Icons.payments_outlined,
    'bonus': Icons.star_border_rounded,
    'selling': Icons.sell_outlined,
    'travel': Icons.flight_outlined,
    'pets': Icons.pets_outlined,
    'kids': Icons.child_friendly_outlined,
    'beauty': Icons.spa_outlined,
    'sport': Icons.fitness_center_outlined,
    'phone': Icons.phone_iphone_outlined,
    'coffee': Icons.coffee_outlined,
    'tag': Icons.label_outline_rounded,
    'restaurant': Icons.restaurant_outlined,
    'grocery': Icons.local_grocery_store_outlined,
    'fuel': Icons.local_gas_station_outlined,
    'parking': Icons.local_parking_outlined,
    'taxi': Icons.local_taxi_outlined,
    'bus': Icons.directions_bus_outlined,
    'bike': Icons.two_wheeler_outlined,
    'clothes': Icons.checkroom_outlined,
    'cosmetics': Icons.face_retouching_natural_outlined,
    'haircut': Icons.content_cut_outlined,
    'medicine': Icons.medication_outlined,
    'hospital': Icons.local_hospital_outlined,
    'insurance': Icons.health_and_safety_outlined,
    'internet': Icons.wifi_outlined,
    'water': Icons.water_drop_outlined,
    'electric': Icons.electrical_services_outlined,
    'repair': Icons.build_outlined,
    'furniture': Icons.chair_outlined,
    'laundry': Icons.local_laundry_service_outlined,
    'movie': Icons.movie_outlined,
    'music': Icons.music_note_outlined,
    'game': Icons.videogame_asset_outlined,
    'book': Icons.auto_stories_outlined,
    'course': Icons.school_outlined,
    'charity': Icons.volunteer_activism_outlined,
    'party': Icons.celebration_outlined,
    'baby': Icons.baby_changing_station_outlined,
    'subscription': Icons.subscriptions_outlined,
    'cloud': Icons.cloud_outlined,
    'tax': Icons.receipt_long_outlined,
    'loan': Icons.account_balance_outlined,
    'invest': Icons.trending_up_rounded,
    'stock': Icons.candlestick_chart_outlined,
    'crypto': Icons.currency_bitcoin_rounded,
    'gold': Icons.diamond_outlined,
    'interest': Icons.percent_rounded,
    'freelance': Icons.laptop_mac_outlined,
    'rent': Icons.key_outlined,
    'refund': Icons.replay_rounded,
    'allowance': Icons.family_restroom_outlined,
    'garden': Icons.yard_outlined,
    'camera': Icons.photo_camera_outlined,
    'hotel': Icons.hotel_outlined,
    'beer': Icons.sports_bar_outlined,
    'tea': Icons.emoji_food_beverage_outlined,
    'cake': Icons.cake_outlined,
    'smoking': Icons.smoking_rooms_outlined,
    'work': Icons.work_outline_rounded,
    'flower': Icons.local_florist_outlined,
    'ai': Icons.auto_awesome_outlined,
    'delivery': Icons.delivery_dining_outlined,
    'fastfood': Icons.fastfood_outlined,
    'icecream': Icons.icecream_outlined,
    'vegetable': Icons.eco_outlined,
    'train': Icons.train_outlined,
    'carwash': Icons.local_car_wash_outlined,
    'toll': Icons.toll_outlined,
    'shipping': Icons.local_shipping_outlined,
    'shoes': Icons.do_not_step_outlined,
    'watch': Icons.watch_outlined,
    'computer': Icons.computer_outlined,
    'headphones': Icons.headphones_outlined,
    'tv': Icons.tv_outlined,
    'printer': Icons.print_outlined,
    'kitchen': Icons.kitchen_outlined,
    'cleaning': Icons.cleaning_services_outlined,
    'gas': Icons.local_fire_department_outlined,
    'dentist': Icons.masks_outlined,
    'elder': Icons.elderly_outlined,
    'toys': Icons.toys_outlined,
    'temple': Icons.temple_buddhist_outlined,
    'stationery': Icons.draw_outlined,
    'language': Icons.translate_rounded,
    'theater': Icons.theater_comedy_outlined,
    'karaoke': Icons.mic_outlined,
    'swim': Icons.pool_outlined,
    'yoga': Icons.self_improvement_outlined,
    'football': Icons.sports_soccer_outlined,
    'fee': Icons.request_quote_outlined,
    'fine': Icons.gavel_outlined,
    'store': Icons.storefront_outlined,
    'overtime': Icons.more_time_outlined,
    'commission': Icons.handshake_outlined,
    'tip': Icons.paid_outlined,
    'teaching': Icons.cast_for_education_outlined,
    'video': Icons.videocam_outlined,
    'copyright': Icons.copyright_rounded,
    'prize': Icons.emoji_events_outlined,
    'other': Icons.widgets_rounded,
  };

  /// The icon a new category starts with: a plain tag, for when nothing below fits.
  static const String defaultKey = 'tag';

  /// Choices on the Add category screen, in display order: the default first.
  static const List<String> pickable = <String>[
    'tag', 'travel', 'pets', 'kids', 'beauty', 'sport', 'phone', 'coffee', 'gifts', 'food', 'transport', 'shopping', 'housing', 'bills',
    'health', 'entertainment', 'dating', 'education', 'savings', 'card', 'salary', 'bonus', 'selling', 'restaurant', 'grocery', 'fuel',
    'parking', 'taxi', 'bus', 'bike', 'clothes', 'cosmetics', 'haircut', 'medicine', 'hospital', 'insurance', 'internet', 'water',
    'electric', 'repair', 'furniture', 'laundry', 'movie', 'music', 'game', 'book', 'course', 'charity', 'party', 'baby', 'subscription',
    'cloud', 'tax', 'loan', 'invest', 'stock', 'crypto', 'gold', 'interest', 'freelance', 'rent', 'refund', 'allowance', 'garden',
    'camera', 'hotel', 'beer', 'tea', 'cake', 'smoking', 'work', 'flower', 'ai',
    'delivery', 'fastfood', 'icecream', 'vegetable', 'train', 'carwash', 'toll', 'shipping', 'shoes', 'watch', 'computer', 'headphones', 'tv',
    'printer', 'kitchen', 'cleaning', 'gas', 'dentist', 'elder', 'toys', 'temple', 'stationery', 'language', 'theater', 'karaoke', 'swim',
    'yoga', 'football', 'fee', 'fine', 'store', 'overtime', 'commission', 'tip', 'teaching', 'video', 'copyright', 'prize',
  ];

  /// The way back, the share mark and the unlock mark, each as the phone's own system draws it.
  static IconData backFor(BuildContext context) => context.android ? backAndroid : back;
  static IconData exportFor(BuildContext context) => context.android ? exportAndroid : export;
  static IconData unlockFor(BuildContext context) => context.android ? fingerprint : faceId;

  static IconData forCategory(String key) => category[key] ?? category['other']!;

  /// Each seeded wallet (DefaultWallets) by id: notes for cash, a bank for a bank account, a wallet for an e-wallet.
  static const Map<String, IconData> wallet = <String, IconData>{'cash': cash, 'vcb': bank, 'vietinbank': bank, 'bidv': bank, 'tcb': bank, 'momo': eWallet};

  static IconData forWallet(String id) => wallet[id] ?? eWallet;
}

/// Icon sizes; a widget never types a number for an icon.
typedef AppIconSize = SDIconSize;
