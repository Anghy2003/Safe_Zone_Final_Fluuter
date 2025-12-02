import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Inicializar Firebase

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const SafeZoneApp());
}

class SafeZoneApp extends StatelessWidget {
  const SafeZoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        // Llama automáticamente al obtener el token
        _obtenerTokenFCM(context);

        return MaterialApp(
          title: 'SafeZone',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2196F3),
            ),
            useMaterial3: true,
            fontFamily: 'Roboto',
          ),
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.generateRoute,
        );
      },
    );
  }
}

/// Obtiene el token FCM y lo muestra
void _obtenerTokenFCM(BuildContext context) async {
  try {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Pedir permisos (Android 13+ y iOS)
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Obtener token FCM
    String? token = await messaging.getToken();

    if (token != null) {
      debugPrint("=========== TOKEN FCM ===========");
      debugPrint(token);
      debugPrint("=================================");

      // Aviso en pantalla
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Token FCM generado (revisar consola)"),
            duration: Duration(seconds: 4),
          ),
        );
      });
    } else {
      debugPrint("⚠️ No se pudo obtener el token FCM");
    }
  } catch (e) {
    debugPrint("Error al obtener token FCM: $e");
  }
}
