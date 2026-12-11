/// All route paths live here — never type a raw '/pg/..' string in a screen.
///
/// [AppRoutes] is the StayNest customer app. [DemoRoutes] is the original
/// starter-template demo (shop, chat, orders…), kept as a reference under
/// `/demo` and reachable from Account → Developer.
class AppRoutes {
  AppRoutes._();

  // Signed-out entry point (Google sign-in).
  static const welcome = '/welcome';

  // Bottom-navigation tabs (each keeps its own navigation stack).
  static const home = '/';
  static const search = '/search';
  static const saved = '/saved';
  static const account = '/account';

  /// Search tab opened with filters pre-applied, e.g. from a Home shortcut.
  static String searchWith({String? text, String? category}) {
    final q = (text == null || text.isEmpty) ? null : text;
    final params = {'q': ?q, 'category': ?category};
    if (params.isEmpty) return search;
    return Uri(path: search, queryParameters: params).toString();
  }

  // Full-screen pages (no bottom navigation).
  static const pgDetailPattern = '/pg/:id';
  static String pgDetail(String id) => '/pg/$id';
  static const notifications = '/notifications';
  static const notificationPreferences = '/notifications/preferences';
  static const settings = '/settings';

  // Developer tools.
  static const gallery = '/gallery';
  static const screens = '/screens';
}

/// Routes of the starter-template demo app.
class DemoRoutes {
  DemoRoutes._();

  static const dashboard = '/demo';
  static const shop = '/demo/shop';
  static const productDetailPattern = '/demo/shop/products/:id';
  static String productDetail(String id) => '/demo/shop/products/$id';
  static const chat = '/demo/chat';
  static const chatConversationPattern = '/demo/chat/:id';
  static String chatConversation(String id) => '/demo/chat/$id';
  static const profile = '/demo/profile';

  static const cart = '/demo/cart';
  static const orders = '/demo/orders';
  static const notifications = '/demo/notifications';
  static const login = '/demo/login';
  static const register = '/demo/register';
}
