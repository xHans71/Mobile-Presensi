// lib/models/user_profile_model.dart

class UserProfileModel {
  final String nik;
  final String nama;
  final String compCode;
  final String compName;
  final String dept;
  final String bag;
  final String tglMskTrisula;
  final String tglMskComp;
  final String tglLahir;
  final String tmpLahir;
  final String urlFoto;
  final String jnsKelamin;
  final String? statusNikah;
  final String agama;
  final String golDarah;
  final String jmlAnak;
  final String hp1;
  final String imei1;
  final String? hp2;
  final String emailAddr;
  final String alamat;
  final String urlProfile;
  final String urlProfileDownload;

  UserProfileModel({
    required this.nik,
    required this.nama,
    required this.compCode,
    required this.compName,
    required this.dept,
    required this.bag,
    required this.tglMskTrisula,
    required this.tglMskComp,
    required this.tglLahir,
    required this.tmpLahir,
    required this.urlFoto,
    required this.jnsKelamin,
    this.statusNikah,
    required this.agama,
    required this.golDarah,
    required this.jmlAnak,
    required this.hp1,
    required this.imei1,
    this.hp2,
    required this.emailAddr,
    required this.alamat,
    required this.urlProfile,
    required this.urlProfileDownload,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      nik: json['NIK'] ?? '',
      nama: json['NAMA'] ?? '',
      compCode: json['COMP_CODE'] ?? '',
      compName: json['COMP_NAME'] ?? '',
      dept: json['DEPT'] ?? '',
      bag: json['BAG'] ?? '',
      tglMskTrisula: json['TGL_MSK_TRISULA'] ?? '',
      tglMskComp: json['TGL_MSK_COMP'] ?? '',
      tglLahir: json['TGL_LAHIR'] ?? '',
      tmpLahir: json['TMP_LAHIR'] ?? '',
      urlFoto: json['URL_FOTO'] ?? '',
      jnsKelamin: json['JNS_KELAMIN'] ?? '',
      statusNikah: json['STATUS_NIKAH'],
      agama: json['AGAMA'] ?? '',
      golDarah: json['GOL_DARAH'] ?? '',
      jmlAnak: json['JML_ANAK']?.toString() ?? '0',
      hp1: json['HP1'] ?? '',
      imei1: json['IMEI1'] ?? '',
      hp2: json['HP2'],
      emailAddr: json['EMAIL_ADDR'] ?? '',
      alamat: json['ALAMAT'] ?? '',
      urlProfile: json['URL_PROFILE'] ?? '',
      urlProfileDownload: json['URL_PROFILE_DOWNLOAD'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'NIK': nik,
        'NAMA': nama,
        'COMP_CODE': compCode,
        'COMP_NAME': compName,
        'DEPT': dept,
        'BAG': bag,
        'TGL_MSK_TRISULA': tglMskTrisula,
        'TGL_MSK_COMP': tglMskComp,
        'TGL_LAHIR': tglLahir,
        'TMP_LAHIR': tmpLahir,
        'URL_FOTO': urlFoto,
        'JNS_KELAMIN': jnsKelamin,
        'STATUS_NIKAH': statusNikah,
        'AGAMA': agama,
        'GOL_DARAH': golDarah,
        'JML_ANAK': jmlAnak,
        'HP1': hp1,
        'IMEI1': imei1,
        'HP2': hp2,
        'EMAIL_ADDR': emailAddr,
        'ALAMAT': alamat,
        'URL_PROFILE': urlProfile,
        'URL_PROFILE_DOWNLOAD': urlProfileDownload,
      };
}
