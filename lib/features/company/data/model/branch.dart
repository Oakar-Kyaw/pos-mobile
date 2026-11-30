class Branch {
  const Branch({
    required this.id,
    required this.companyId,
    required this.name,
    required this.email,
    this.phone,
    this.address,
  });

  final int id;
  final int companyId;
  final String name;
  final String email;
  final String? phone;
  final String? address;

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: int.tryParse(json['id'].toString()) ?? 0,
      companyId: int.tryParse(json['companyId'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
    );
  }

  static List<Branch> listFromJson(List<dynamic> json) => json
      .map((item) => Branch.fromJson(Map<String, dynamic>.from(item)))
      .toList();
}
