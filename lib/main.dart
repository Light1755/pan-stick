import 'package:flutter/material.dart';

import 'app.dart';
import 'services/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  runApp(PanStickApp(controller: controller));
  await controller.load();
}
