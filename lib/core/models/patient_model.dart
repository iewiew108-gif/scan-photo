class Patient {
  final String hn;
  final String firstName;
  final String lastName;
  final String? pname; // คำนำหน้า
  final String? middleName;
  final String? birthDate;
  final String? gender;
  final String? idCard;
  final String? phoneNumber;
  final String? address;

  Patient({
    required this.hn,
    required this.firstName,
    required this.lastName,
    this.pname,
    this.middleName,
    this.birthDate,
    this.gender,
    this.idCard,
    this.phoneNumber,
    this.address,
  });

  String get fullName {
    final prefix = pname ?? '';
    if (middleName != null && middleName!.isNotEmpty) {
      return '$prefix$firstName $middleName $lastName'.trim();
    }
    return '$prefix$firstName $lastName'.trim();
  }

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      hn: json['hn']?.toString() ?? '',
      firstName: json['fname'] ?? json['firstName'] ?? json['first_name'] ?? '',
      lastName: json['lname'] ?? json['lastName'] ?? json['last_name'] ?? '',
      pname: json['pname'],
      middleName: json['mname'] ?? json['middle_name'],
      birthDate: json['birthday'] ?? json['birth_date'],
      gender: json['sex'] ?? json['gender'],
      idCard: json['cid'] ?? json['id_card'],
      phoneNumber: json['phone'] ?? json['phone_number'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hn': hn,
      'fname': firstName,
      'lname': lastName,
      'pname': pname,
      'mname': middleName,
      'birthday': birthDate,
      'sex': gender,
      'cid': idCard,
      'phone': phoneNumber,
      'address': address,
    };
  }
}
