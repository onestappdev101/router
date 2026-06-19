abstract final class AppImages {
  static const String placeholder = 'assets/images/placeholder.png';
  static const String logo = 'assets/images/logo.png';

  static const String _baseUrl = 'https://via.placeholder.com';
  static String networkPlaceholder({int width = 200, int height = 200}) =>
      '$_baseUrl/$width x $height';
}
