/// ข้อมูลเจ้าหน้าที่ (BMS Session) - จากตาราง officer ใน HOSxP
class Officer {
  final int officerId;
  final String officerName;
  final String? loginName; // officer_login_name - ใช้เป็น staff สำหรับ visit_protect
  final String? active;

  Officer({
    required this.officerId,
    required this.officerName,
    this.loginName,
    this.active,
  });

  bool get isActive => active == null || active == 'Y';

  factory Officer.fromJson(Map<String, dynamic> json) {
    return Officer(
      officerId: json['officerId'] ?? json['officer_id'] ?? 0,
      officerName: (json['officerName'] ?? json['officer_name'] ?? '').toString(),
      loginName: json['loginName']?.toString() ?? json['officer_login_name']?.toString(),
      active: json['active']?.toString() ?? json['officer_active']?.toString(),
    );
  }
}
