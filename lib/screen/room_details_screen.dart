import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx/controller/reservation_controller.dart';
import 'package:intl/intl.dart';
import '../models/room.dart';
import '../controller/reservation_controller.dart';

class RoomDetailsScreen extends StatefulWidget {
  final Room room;
  const RoomDetailsScreen({Key? key, required this.room}) : super(key: key);

  @override
  State<RoomDetailsScreen> createState() => _RoomDetailsScreenState();
}

class _RoomDetailsScreenState extends State<RoomDetailsScreen> {
  final ReservationController controller = Get.find<ReservationController>();
  final TextEditingController _nameCtrl = TextEditingController();
  DateTime? _checkIn;
  DateTime? _checkOut;
  final DateFormat _fmt = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _checkIn = DateTime(today.year, today.month, today.day);
    _checkOut = _checkIn!.add(Duration(days: 1));
  }

  Future<void> _pickDate({required bool isCheckIn}) async {
    final initial = isCheckIn ? _checkIn! : _checkOut!;
    final firstDate = DateTime.now().subtract(Duration(days: 0));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isCheckIn) {
        _checkIn = DateTime(picked.year, picked.month, picked.day);
        if (_checkOut != null && !_checkOut!.isAfter(_checkIn!)) {
          _checkOut = _checkIn!.add(Duration(days: 1));
        }
      } else {
        _checkOut = DateTime(picked.year, picked.month, picked.day);
        if (_checkIn != null && !_checkOut!.isAfter(_checkIn!)) {
          _checkOut = _checkIn!.add(Duration(days: 1));
        }
      }
    });
  }

  _book() async {
    final guest = _nameCtrl.text.trim();
    if (guest.isEmpty) {
      Get.snackbar('Error', 'Enter guest name');
      return;
    }
    if (_checkIn == null || _checkOut == null) {
      Get.snackbar('Error', 'Select dates');
      return;
    }
    if (!_checkOut!.isAfter(_checkIn!)) {
      Get.snackbar('Error', 'Check-out must be after check-in');
      return;
    }

    final ok = await controller.bookRoom(
      roomId: widget.room.id,
      guestName: guest,
      checkIn: _checkIn!,
      checkOut: _checkOut!,
    );
    if (ok) Get.back(); // close details
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.room;
    final nights = _checkIn != null && _checkOut != null
        ? _checkOut!.difference(_checkIn!).inDays
        : 1;
    final total = (nights > 0 ? nights : 1) * r.price;

    return Scaffold(
      appBar: AppBar(title: Text(r.name)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              r.imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            SizedBox(height: 12),
            Text(
              r.name,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(r.description),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: Text('Check-in'),
                    subtitle: Text(_fmt.format(_checkIn!)),
                    onTap: () => _pickDate(isCheckIn: true),
                    trailing: Icon(Icons.date_range),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ListTile(
                    title: Text('Check-out'),
                    subtitle: Text(_fmt.format(_checkOut!)),
                    onTap: () => _pickDate(isCheckIn: false),
                    trailing: Icon(Icons.date_range),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: 'Guest name'),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$nights night(s) — Total: \$${total.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                ElevatedButton(onPressed: _book, child: Text('Book')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
