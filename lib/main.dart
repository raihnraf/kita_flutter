import 'package:flutter/widgets.dart';

import 'bootstrap/app_bootstrap.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final bootstrap = AppBootstrap.create();
  runApp(bootstrap.createApp());
}
