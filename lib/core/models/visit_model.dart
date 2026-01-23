class Visit {
  final String vn;
  final String hn;
  final String visitDate;
  final String? visitTime;
  final String? department;
  final String? doctor;
  final String? chiefComplaint;
  final String? status;

  Visit({
    required this.vn,
    required this.hn,
    required this.visitDate,
    this.visitTime,
    this.department,
    this.doctor,
    this.chiefComplaint,
    this.status,
  });

  String get displayDateTime {
    if (visitTime != null && visitTime!.isNotEmpty) {
      return '$visitDate $visitTime';
    }
    return visitDate;
  }

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      vn: json['vn']?.toString() ?? '',
      hn: json['hn']?.toString() ?? '',
      visitDate: json['vstdate'] ?? json['visit_date'] ?? '',
      visitTime: json['vsttime'] ?? json['visit_time'],
      department: json['main_dep_name'] ?? json['department'],
      doctor: json['doctor_name'] ?? json['doctor'],
      chiefComplaint: json['cc'] ?? json['chief_complaint'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vn': vn,
      'hn': hn,
      'vstdate': visitDate,
      'vsttime': visitTime,
      'main_dep_name': department,
      'doctor_name': doctor,
      'cc': chiefComplaint,
      'status': status,
    };
  }
}
