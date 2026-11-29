import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/demo_repositories.dart';
import 'data/repositories/item_repository.dart';
import 'data/repositories/loan_repository.dart';
import 'data/services/ai_assistant_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/storage_service.dart';
import 'domain/models/app_user.dart';
import 'firebase_options.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/auth/views/login_view.dart';
import 'ui/features/dashboard/views/dashboard_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final isFirebaseConfigured = kIsWeb
      ? !DefaultFirebaseOptions.web.apiKey.startsWith('REPLACE_WITH_')
      : !DefaultFirebaseOptions.android.apiKey.startsWith('REPLACE_WITH_');

  if (isFirebaseConfigured) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  runApp(BorrowBackApp(useDemoMode: !isFirebaseConfigured));
}

/// Root widget configuring dependency injection and auth-gated routing.
class BorrowBackApp extends StatelessWidget {
  const BorrowBackApp({super.key, this.useDemoMode = false});

  final bool useDemoMode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>(
          create: (_) =>
              useDemoMode ? DemoAuthRepository() : FirebaseAuthRepository(),
        ),
        Provider<ItemRepository>(
          create: (_) =>
              useDemoMode ? DemoItemRepository() : FirestoreItemRepository(),
        ),
        Provider<LoanRepository>(
          create: (_) =>
              useDemoMode ? DemoLoanRepository() : FirestoreLoanRepository(),
        ),
        Provider<StorageService>(
          create: (_) =>
              useDemoMode ? DemoStorageService() : FirebaseStorageService(),
        ),
        Provider<NotificationService>(create: (_) => NotificationService()),
        Provider<AiAssistantService>(create: (_) => AiAssistantService()),
      ],
      child: MaterialApp(
        title: 'BorrowBack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final authRepo = context.read<AuthRepository>();
    return StreamBuilder<AppUser?>(
      stream: authRepo.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return const LoginView();
        }
        return DashboardView(currentUser: user);
      },
    );
  }
}
