import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'screen_transport_card_reader.dart';

void main() async {
  // Habilita solo la orientación vertical
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Saldo CMTA",
      debugShowCheckedModeBanner: false,
      home: const TransportCardReader(),
    );
  }
}
