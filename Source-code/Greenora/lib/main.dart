import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GreenoraLocalDb.instance.init();

  runApp(
    const ProviderScope(
      child: GreenoraApp(),
    ),
  );
}
