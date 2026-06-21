class RoutePaths {
  static const home = '/';
  static const login = '/login';
  static const register = '/register';
  static const rooms = '/rooms';
  static const roomDetail = '/rooms/:id';
  static const roomDetailName = 'roomDetail';
  static const service = '/service';
  static const combo = '/combo';
  static const voucher = '/voucher';
  static const profile = '/profile';
  static const contract = '/contract';
  static const contractName = 'contract';

  static String roomDetailPath(int id) => '/rooms/$id';
}
