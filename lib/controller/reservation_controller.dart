import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../models/room.dart';
import '../models/reservation.dart';

class ReservationController extends GetxController {
  final storage = GetStorage();
  final rooms = <Room>[].obs;
  final reservations = <Reservation>[].obs;

  final DateFormat _fmt = DateFormat('yyyy-MM-dd');

  @override
  void onInit() {
    super.onInit();
    // sample rooms (you can change images / data)
    rooms.assignAll([
      Room(
        id: 'r1',
        name: 'Standard Room',
        price: 80.0,
        capacity: 2,
        imageUrl: 'https://picsum.photos/seed/r1/600/400',
        description: 'Comfortable room with basic amenities.',
      ),
      Room(
        id: 'r2',
        name: 'Deluxe Room',
        price: 120.0,
        capacity: 3,
        imageUrl: 'https://picsum.photos/seed/r2/600/400',
        description: 'Spacious room with a great view.',
      ),
      Room(
        id: 'r3',
        name: 'Suite',
        price: 200.0,
        capacity: 4,
        imageUrl: 'https://picsum.photos/seed/r3/600/400',
        description: 'Luxurious suite with living area.',
      ),
    ]);

    // load saved reservations
    final List<dynamic>? raw = storage.read<List<dynamic>>('reservations');
    if (raw != null) {
      reservations.assignAll(
        raw
            .map((e) => Reservation.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    }
  }

  bool isAvailable(String roomId, DateTime checkIn, DateTime checkOut) {
    for (var r in reservations.where((r) => r.roomId == roomId)) {
      // overlap if checkIn < existing.checkOut AND checkOut > existing.checkIn
      if (checkIn.isBefore(r.checkOut) && checkOut.isAfter(r.checkIn)) {
        return false;
      }
    }
    return true;
  }

  Future<bool> bookRoom({
    required String roomId,
    required String guestName,
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    if (!isAvailable(roomId, checkIn, checkOut)) {
      Get.snackbar(
        'Booking failed',
        'Selected dates overlap with an existing reservation',
      );
      return false;
    }

    final room = rooms.firstWhere((r) => r.id == roomId);
    final nights = checkOut.difference(checkIn).inDays;
    final effectiveNights = nights > 0 ? nights : 1;
    final total = room.price * effectiveNights;

    final reservation = Reservation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      roomId: roomId,
      guestName: guestName,
      checkIn: checkIn,
      checkOut: checkOut,
      totalPrice: total,
      createdAt: DateTime.now(),
    );

    reservations.add(reservation);
    await _save();
    Get.snackbar('Booked', 'Reservation created');
    return true;
  }

  Future<void> cancelReservation(String id) async {
    reservations.removeWhere((r) => r.id == id);
    await _save();
    Get.snackbar('Canceled', 'Reservation canceled');
  }

  Future<void> _save() async {
    await storage.write(
      'reservations',
      reservations.map((r) => r.toJson()).toList(),
    );
  }

  String formatDate(DateTime d) => _fmt.format(d);

  Room? getRoomById(String id) {
    try {
      return rooms.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }
}
