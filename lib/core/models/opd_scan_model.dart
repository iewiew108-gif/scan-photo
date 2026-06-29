class OpdScan {
  final int? id;
  final String vn;
  final String hn;
  final int scanTypeId;
  final String? scanTypeName;
  final String? imageType; // JPG, PNG, etc.
  final String? scanDatetime;
  final int? officerId; // BMS Session id - รหัสเจ้าหน้าที่ผู้สแกน (HOSxP officer.officer_id)
  final String? checkRight;

  OpdScan({
    this.id,
    required this.vn,
    required this.hn,
    required this.scanTypeId,
    this.scanTypeName,
    this.imageType,
    this.scanDatetime,
    this.officerId,
    this.checkRight,
  });

  String get displayDateTime {
    if (scanDatetime != null && scanDatetime!.isNotEmpty) {
      return scanDatetime!;
    }
    return '';
  }

  // URL to get image from API
  String getImageUrl(String baseUrl) {
    return '$baseUrl/opdscan/$id/image';
  }

  factory OpdScan.fromJson(Map<String, dynamic> json) {
    return OpdScan(
      id: json['id'] ?? json['scan_id'],
      vn: json['vn']?.toString() ?? '',
      hn: json['hn']?.toString() ?? '',
      scanTypeId: json['scanTypeId'] ?? json['scan_type_id'] ?? 0,
      scanTypeName: json['scanTypeName'] ?? json['scan_type_name'],
      imageType: json['imageType'] ?? json['image_type'],
      scanDatetime: json['scanDatetime']?.toString() ?? json['scan_date_time']?.toString(),
      officerId: json['officerId'] ?? json['officer_id'],
      checkRight: json['checkRight'] ?? json['check_right'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vn': vn,
      'hn': hn,
      'scanTypeId': scanTypeId,
      'scanTypeName': scanTypeName,
      'imageType': imageType,
      'scanDatetime': scanDatetime,
      'officerId': officerId,
      'checkRight': checkRight,
    };
  }
}
