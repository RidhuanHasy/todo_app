import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';

// Define your Hardware-Backed Secure Storage Adapter
class SecureSupabaseStorage extends LocalStorage {
  // FIXED: Removed the invalid named constructor parameter
  SecureSupabaseStorage() : super();

  final _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // FIXED: Overriding initialize() as an instance method instead of passing it to super()
  @override
  Future<void> initialize() async {
    // No initialization setup needed for flutter_secure_storage
    return;
  }

  @override
  Future<String?> accessToken() async {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
      return null; 
    }
    try {
      return await _secureStorage.read(key: 'supabase_session_vault');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> hasAccessToken() async {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
      return false;
    }
    try {
      return await _secureStorage.containsKey(key: 'supabase_session_vault');
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) return;
    await _secureStorage.write(
      key: 'supabase_session_vault',
      value: persistSessionString,
    );
  }

  @override
  Future<void> removePersistedSession() async {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) return;
    await _secureStorage.delete(key: 'supabase_session_vault');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final secureLocalStorage = SecureSupabaseStorage();

  await Supabase.initialize(
    url: 'https://zppcpadfgtsfsmpukojn.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpwcGNwYWRmZ3RzZnNtcHVrb2puIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI4NjY0MDUsImV4cCI6MjA5ODQ0MjQwNX0.KwcrLmVP7yhYPG9tRSOq1Gmc1jGhKoYgNnhC_l8M8tA',
    authOptions: FlutterAuthClientOptions(
      localStorage: secureLocalStorage,
    ),
  );

  runApp(
    DevicePreview(
      enabled: !kReleaseMode, 
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      AppRouter.router.refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Todo Mobile App',
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      routerConfig: AppRouter.router,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
    );
  }
}