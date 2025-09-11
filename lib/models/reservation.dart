class Reservation {
  final String id;
  final String roomId;
  final String guestName;
  final DateTime checkIn;
  final DateTime checkOut;
  final double totalPrice;
  final DateTime createdAt;

  Reservation({
    required this.id,
    required this.roomId,
    required this.guestName,
    required this.checkIn,
    required this.checkOut,
    required this.totalPrice,
    required this.createdAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
    id: json['id'],
    roomId: json['roomId'],
    guestName: json['guestName'],
    checkIn: DateTime.fromMillisecondsSinceEpoch(json['checkIn']),
    checkOut: DateTime.fromMillisecondsSinceEpoch(json['checkOut']),
    totalPrice: (json['totalPrice'] as num).toDouble(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'roomId': roomId,
    'guestName': guestName,
    'checkIn': checkIn.millisecondsSinceEpoch,
    'checkOut': checkOut.millisecondsSinceEpoch,
    'totalPrice': totalPrice,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };
}
