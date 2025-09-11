import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  final storage = GetStorage();
  final isDark = false.obs;

  @override
  void onInit() {
    isDark.value = storage.read('isDark') ?? false;
    super.onInit();
  }

  void toggleTheme() {
    isDark.value = !isDark.value;
    storage.write('isDark', isDark.value);
  }
}
