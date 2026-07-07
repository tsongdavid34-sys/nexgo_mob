class TripModel {
  final int? id;
  final String depart;
  final String destination;
  final String tarif;
  final String date;

  TripModel({
    this.id,
    required this.depart,
    required this.destination,
    required this.tarif,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'depart': depart,
      'destination': destination,
      'tarif': tarif,
      'date': date,
    };
  }

  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'] as int?,
      depart: map['depart'] as String,
      destination: map['destination'] as String,
      tarif: map['tarif'] as String,
      date: map['date'] as String,
    );
  }
}