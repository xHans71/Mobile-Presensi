// lib/models/overtime_model.dart
import 'dart:math';

enum OvertimeStatus { baru, berjalan, dijeda, selesai }

class OvertimeSession {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;

  OvertimeSession({
    required this.id,
    required this.startTime,
    this.endTime,
  });

  Duration get duration {
    if (endTime != null) return endTime!.difference(startTime);
    return DateTime.now().difference(startTime);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
      };

  factory OvertimeSession.fromJson(Map<String, dynamic> json) => OvertimeSession(
        id: json['id'],
        startTime: DateTime.parse(json['startTime']),
        endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      );
}

class OvertimeRecord {
  final String id;
  final String title;
  final DateTime date;
  final OvertimeStatus status;
  final List<OvertimeSession> sessions;
  final String? notes;

  OvertimeRecord({
    required this.id,
    required this.title,
    required this.date,
    this.status = OvertimeStatus.baru,
    this.sessions = const [],
    this.notes,
  });

  // Computed
  Duration get totalDuration =>
      sessions.fold(Duration.zero, (sum, s) => sum + s.duration);
  
  DateTime? get jamMulai => sessions.isEmpty ? null : sessions.first.startTime;
  
  DateTime? get jamSelesai =>
      status == OvertimeStatus.selesai && sessions.isNotEmpty
          ? sessions.last.endTime
          : null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'status': status.name,
        'sessions': sessions.map((s) => s.toJson()).toList(),
        'notes': notes,
      };

  factory OvertimeRecord.fromJson(Map<String, dynamic> json) => OvertimeRecord(
        id: json['id'],
        title: json['title'],
        date: DateTime.parse(json['date']),
        status: OvertimeStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => OvertimeStatus.baru,
        ),
        sessions: (json['sessions'] as List?)
                ?.map((s) => OvertimeSession.fromJson(s))
                .toList() ??
            [],
        notes: json['notes'],
      );

  OvertimeRecord copyWith({
    String? title,
    OvertimeStatus? status,
    List<OvertimeSession>? sessions,
    String? notes,
  }) {
    return OvertimeRecord(
      id: id,
      title: title ?? this.title,
      date: date,
      status: status ?? this.status,
      sessions: sessions ?? this.sessions,
      notes: notes ?? this.notes,
    );
  }

  static String generateId() =>
      '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(99999)}';
}
