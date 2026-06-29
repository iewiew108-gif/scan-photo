class Visit {
  final String vn;
  final String hn;
  final String visitDate;
  final String? visitTime;
  final int? ageY; // อายุ (ปี)
  final String? spcltyName; // ชื่อแผนก
  final String? staff; // เจ้าหน้าที่
  final String? doctorName; // ชื่อแพทย์
  final String? diagnosisName; // การวินิจฉัย
  final double? income; // รายได้
  final String? currentDepName; // ชื่อแผนกปัจจุบัน
  final bool isProtected; // Visit ที่ถูกป้องกัน

  Visit({
    required this.vn,
    required this.hn,
    required this.visitDate,
    this.visitTime,
    this.ageY,
    this.spcltyName,
    this.staff,
    this.doctorName,
    this.diagnosisName,
    this.income,
    this.currentDepName,
    this.isProtected = false,
  });

  String get displayDateTime {
    if (visitTime != null && visitTime!.isNotEmpty) {
      return '$visitDate $visitTime';
    }
    return visitDate;
  }

  // แสดงข้อมูลสรุป
  String get summary {
    final parts = <String>[];
    if (spcltyName != null && spcltyName!.isNotEmpty) {
      parts.add(spcltyName!);
    }
    if (doctorName != null && doctorName!.isNotEmpty) {
      parts.add('แพทย์: $doctorName');
    }
    return parts.join(' | ');
  }

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      vn: json['vn']?.toString() ?? '',
      hn: json['hn']?.toString() ?? '',
      visitDate: json['vstdate']?.toString() ?? json['visitDate']?.toString() ?? '',
      visitTime: json['vsttime']?.toString() ?? json['visitTime']?.toString(),
      ageY: json['ageY'] != null ? int.tryParse(json['ageY'].toString()) : null,
      spcltyName: json['spcltyName'] ?? json['spclty_name'],
      staff: json['staff'],
      doctorName: json['doctorName'] ?? json['doctor_name'],
      diagnosisName: json['diagnosisName'] ?? json['diagnosis_name'],
      income: json['income'] != null ? double.tryParse(json['income'].toString()) : null,
      currentDepName: json['currentDepName'] ?? json['current_dep_name'],
      isProtected: json['isProtected'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vn': vn,
      'hn': hn,
      'vstdate': visitDate,
      'vsttime': visitTime,
      'ageY': ageY,
      'spcltyName': spcltyName,
      'staff': staff,
      'doctorName': doctorName,
      'diagnosisName': diagnosisName,
      'income': income,
      'currentDepName': currentDepName,
      'isProtected': isProtected,
    };
  }
}
