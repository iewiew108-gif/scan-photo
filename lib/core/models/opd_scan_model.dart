class OpdScan {
  final int? id;
  final String vn;
  final String hn;
  final int scanTypeId;
  final String? scanTypeName;
  final String imagePath;
  final String? imageUrl;
  final String scanDate;
  final String? scanTime;
  final String? officerName;
  final String? note;

  OpdScan({
    this.id,
    required this.vn,
    required this.hn,
    required this.scanTypeId,
    this.scanTypeName,
    required this.imagePath,
    this.imageUrl,
    required this.scanDate,
    this.scanTime,
    this.officerName,
    this.note,
  });

  String get displayDateTime {
    if (scanTime != null && scanTime!.isNotEmpty) {
      return '$scanDate $scanTime';
    }
    return scanDate;
  }

  factory OpdScan.fromJson(Map<String, dynamic> json) {
    return OpdScan(
      id: json['opdscan_id'] ?? json['id'],
      vn: json['vn']?.toString() ?? '',
      hn: json['hn']?.toString() ?? '',
      scanTypeId: json['scan_type_id'] ?? json['scan_type'] ?? 0,
      scanTypeName: json['scan_type_name'],
      imagePath: json['image_path'] ?? json['file_path'] ?? '',
      imageUrl: json['image_url'] ?? json['url'],
      scanDate: json['scan_date'] ?? json['date'] ?? '',
      scanTime: json['scan_time'] ?? json['time'],
      officerName: json['officer_name'] ?? json['officer'],
      note: json['note'] ?? json['remark'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'opdscan_id': id,
      'vn': vn,
      'hn': hn,
      'scan_type_id': scanTypeId,
      'scan_type_name': scanTypeName,
      'image_path': imagePath,
      'image_url': imageUrl,
      'scan_date': scanDate,
      'scan_time': scanTime,
      'officer_name': officerName,
      'note': note,
    };
  }
}
