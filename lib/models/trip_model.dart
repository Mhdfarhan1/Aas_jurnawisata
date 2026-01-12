class Trip {
  final int? id;
  final String title;
  final String location;
  final String date;
  final String description;
  final String? imagePath;

  Trip({
    this.id, 
    required this.title, 
    required this.location, 
    required this.date, 
    required this.description,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'date': date,
      'description': description,
      'imagePath': imagePath,
    };
  }

  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'],
      title: map['title'],
      location: map['location'],
      date: map['date'],
      description: map['description'],
      imagePath: map['imagePath'],
    );
  }
}