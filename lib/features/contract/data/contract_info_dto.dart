class ContractInfoDto {
  final int bookingId;
  final String signedByUser;
  final String contractUrl;
  final String createdAt;

  ContractInfoDto({
    required this.bookingId,
    required this.signedByUser,
    required this.contractUrl,
    required this.createdAt,
  });

  factory ContractInfoDto.fromJson(Map<String, dynamic> json) {
    return ContractInfoDto(
      bookingId: json['bookingId'] ?? 0,
      signedByUser: json['signedByUser'] ?? '',
      contractUrl: json['contractUrl'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}
