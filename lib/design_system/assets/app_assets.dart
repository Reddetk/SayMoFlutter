/// Every file the app loads from `assets/`, in one place.
///
/// Paths used to be string literals in 22 files: a rename meant editing all of
/// them, and a typo failed only at runtime as an empty box. `assets_exist_test`
/// checks each constant against the file system, and the widgets take these
/// constants (or an enum that resolves to them) instead of raw paths.
abstract final class AppAssets {
  // Branding.
  static const wordmark = 'assets/icons/logo_saymo_type.svg';
  static const launchLogo = 'assets/icons/saymo_launch_logo.svg';
  static const wordmarkMark = 'assets/icons/wordmark_mark.svg';

  // Icons.
  static const menu = 'assets/icons/linear_menu.svg';
  static const close = 'assets/icons/linear_close.svg';
  static const closeSquare = 'assets/icons/close_square.svg';
  static const burger = 'assets/icons/linear_burger_menu_1.svg';
  static const chevronLeft = 'assets/icons/linear_chevron_left.svg';
  static const chevronLeftThin = 'assets/icons/linear_chevron_left_thin.svg';
  static const messageAlt = 'assets/icons/message_alt_fill.svg';
  static const https = 'assets/icons/https.svg';
  static const paperPlane = 'assets/icons/icon_paper_plane.svg';
  static const visibility = 'assets/icons/visibility.svg';
  static const visibilityOff = 'assets/icons/visibility_off.svg';

  // Trial lesson header and photo popup (531:1214, 531:1210, 509:755).
  static const lightbulb = 'assets/icons/lightbulb.svg';
  static const paperClip = 'assets/icons/paper_clip.svg';
  static const photo = 'assets/icons/photo.svg';

  // Subscription plan rows (Card/Subscription, 268:3994).
  static const calendar = 'assets/icons/date_range.svg';
  static const book = 'assets/icons/book.svg';
  static const star = 'assets/icons/star.svg';
  static const gift = 'assets/icons/redeem.svg';

  // Settings rows (Button/Settings in 268:3146).
  static const settingsPersonal = 'assets/icons/account_box.svg';
  static const settingsProgram = 'assets/icons/menu_book.svg';
  static const settingsSecurity = 'assets/icons/beenhere.svg';
  static const settingsSubscription = 'assets/icons/request_page.svg';

  // Home map path (660:1632).
  static const homeMapPath = 'assets/icons/home_map_path.svg';

  // Creative lesson screenshots (Tutorial / Creative Lesson).
  static const tutorial1 = 'assets/icons/tutorial_1.png';
  static const tutorial2 = 'assets/icons/tutorial_2.png';
  static const tutorial3 = 'assets/icons/tutorial_3.png';
  static const tutorial4 = 'assets/icons/tutorial_4.png';

  /// Keep in sync with the files in `assets/`; the test iterates this list.
  static const all = <String>[
    wordmark,
    launchLogo,
    wordmarkMark,
    menu,
    close,
    closeSquare,
    burger,
    chevronLeft,
    chevronLeftThin,
    messageAlt,
    https,
    paperPlane,
    visibility,
    visibilityOff,
    lightbulb,
    paperClip,
    photo,
    calendar,
    book,
    star,
    gift,
    settingsPersonal,
    settingsProgram,
    settingsSecurity,
    settingsSubscription,
    homeMapPath,
    tutorial1,
    tutorial2,
    tutorial3,
    tutorial4,
  ];
}
