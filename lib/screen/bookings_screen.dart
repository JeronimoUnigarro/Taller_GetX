import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx/controller/reservation_controller.dart';
import 'package:intl/intl.dart';
import '../controller/reservation_controller.dart';

class BookingsScreen extends StatelessWidget {
  final ReservationController controller = Get.find<ReservationController>();
  final DateFormat _fmt = DateFormat('yyyy-MM-dd');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Bookings')),
      body: Obx(() {
        final res = controller.reservations;
        if (res.isEmpty) {
          return Center(child: Text('No bookings yet'));
        }
        return ListView.builder(
          padding: EdgeInsets.all(12),
          itemCount: res.length,
          itemBuilder: (_, i) {
            final r = res[i];
            final room = controller.getRoomById(r.roomId);
            return Card(
              margin: EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: room != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          room.imageUrl,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      )
                    : null,
                title: Text(room?.name ?? 'Room'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 6),
                    Text('Guest: ${r.guestName}'),
                    Text(
                      '${_fmt.format(r.checkIn)} → ${_fmt.format(r.checkOut)}',
                    ),
                    Text('Total: \$${r.totalPrice.toStringAsFixed(0)}'),
                  ],
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline),
                  onPressed: () => _confirmCancel(context, r.id),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  void _confirmCancel(BuildContext context, String id) {
    Get.defaultDialog(
      title: 'Cancel reservation?',
      middleText: 'Are you sure you want to cancel this reservation?',
      textCancel: 'No',
      textConfirm: 'Yes',
      onConfirm: () {
        controller.cancelReservation(id);
        Get.back();
      },
    );
  }
}
