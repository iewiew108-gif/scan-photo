class ScanType {
  final int id;
  final String name;
  final String? description;
  final bool isActive;

  ScanType({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
  });

  factory ScanType.fromJson(Map<String, dynamic> json) {
    return ScanType(
      id: json['scan_type_id'] ?? json['id'] ?? 0,
      name: json['scan_type_name'] ?? json['name'] ?? '',
      description: json['description'],
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scan_type_id': id,
      'scan_type_name': name,
      'description': description,
      'is_active': isActive ? 1 : 0,
    };
  }
}
