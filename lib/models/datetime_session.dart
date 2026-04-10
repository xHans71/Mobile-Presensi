// lib/models/datetime_session.dart

class DateTimeSession {
  final int menuId;
  final String title;
  final String periode;
  final String startDate;
  final String endDate;

  // Preserve location logic if needed by the app
  final String latitude;
  final String longitude;
  final String radius;

  DateTimeSession({
    this.menuId = 0,
    this.title = '',
    this.periode = '',
    this.startDate = '',
    this.endDate = '',
    this.latitude = '',
    this.longitude = '',
    this.radius = '',
  });

  factory DateTimeSession.fromJson(Map<String, dynamic> json) {
    final radius = json['RADIUS'] ?? json['radius'] ?? '';
    return DateTimeSession(
      menuId: json['menu_id'] ?? 0,
      title: json['title'] ?? '',
      periode: json['periode'] ?? '',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      latitude: json['LATITUDE'] ?? json['latitude'] ?? '',
      longitude: json['LONGITUDE'] ?? json['longitude'] ?? '',
      radius: radius.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'menu_id': menuId,
        'title': title,
        'periode': periode,
        'start_date': startDate,
        'end_date': endDate,
        'LATITUDE': latitude,
        'LONGITUDE': longitude,
        'RADIUS': radius,
      };
}
