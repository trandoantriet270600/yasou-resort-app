class ServiceCartItem {
  final int serviceId;
  final String name;
  final double price;
  int quantity;
  DateTime startDate;
  DateTime endDate;

  ServiceCartItem({
    required this.serviceId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.startDate,
    required this.endDate,
  });
}
