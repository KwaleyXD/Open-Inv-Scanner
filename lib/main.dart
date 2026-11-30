import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const InventoryScannerApp());
}

class InventoryScannerApp extends StatelessWidget {
  const InventoryScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Inventory Scanner',
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text('Inventory Scanner'))),
    );
  }
}
