class NotificationModel {
  final int? id;
  final String title;
  final String message;
  final String time; // Kita simpan waktu saat notif dibuat
  final int isUnread; // 1 = Belum dibaca, 0 = Sudah dibaca

  NotificationModel({
    this.id,
    required this.title,
    required this.message,
    required this.time,
    this.isUnread = 1, // Defaultnya belum dibaca
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'time': time,
      'isUnread': isUnread,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'],
      title: map['title'],
      message: map['message'],
      time: map['time'],
      isUnread: map['isUnread'],
    );
  }
}