class Patient {
  final String hn;
  final String firstName;
  final String lastName;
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
    this.middleName,
    this.birthDate,
    this.gender,
    this.idCard,
    this.phoneNumber,
    this.address,
  });

  String get fullName {
    if (middleName != null && middleName!.isNotEmpty) {
      return '$firstName $middleName $lastName';
    }
    return '$firstName $lastName';
  }

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      hn: json['hn']?.toString() ?? '',
      firstName: json['fname'] ?? json['first_name'] ?? '',
      lastName: json['lname'] ?? json['last_name'] ?? '',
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
      'mname': middleName,
      'birthday': birthDate,
      'sex': gender,
      'cid': idCard,
      'phone': phoneNumber,
      'address': address,
    };
  }
}
