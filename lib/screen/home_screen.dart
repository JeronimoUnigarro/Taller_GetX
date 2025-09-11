import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/reservation_controller.dart';
import '../controller/theme_controller.dart';
import 'room_details_screen.dart';
import 'bookings_screen.dart';

class HomeScreen extends StatelessWidget {
  final ReservationController controller = Get.find<ReservationController>();
  final ThemeController themeController = Get.find<ThemeController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hotel Reservations'),
        actions: [
          IconButton(
            icon: Icon(Icons.book_online),
            onPressed: () => Get.to(() => BookingsScreen()),
            tooltip: 'My bookings',
          ),
          Obx(
            () => IconButton(
              icon: Icon(
                themeController.isDark.value
                    ? Icons.wb_sunny
                    : Icons.nightlight_round,
              ),
              onPressed: () => themeController.toggleTheme(),
              tooltip: 'Toggle theme',
            ),
          ),
        ],
      ),
      body: Obx(() {
        final rooms = controller.rooms;
        return ListView.builder(
          padding: EdgeInsets.all(12),
          itemCount: rooms.length,
          itemBuilder: (_, i) {
            final r = rooms[i];
            return Card(
              margin: EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                onTap: () => Get.to(() => RoomDetailsScreen(room: r)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: Image.network(
                        r.imageUrl,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.name,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  r.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${r.price.toStringAsFixed(0)} / night',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 6),
                              ElevatedButton(
                                onPressed: () =>
                                    Get.to(() => RoomDetailsScreen(room: r)),
                                child: Text('View'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
