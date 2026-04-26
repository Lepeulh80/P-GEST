import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/design_system/design_system.dart';
import 'services/auth_service.dart';
import 'services/store_service.dart';
import 'providers/app_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser Firebase
  await Firebase.initializeApp();
  
  runApp(const FlaGestApp());
}

class FlaGestApp extends StatelessWidget {
  const FlaGestApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Créer les services
    final authService = AuthService();
    final storeService = StoreService();
    
    return MultiProvider(
      providers: [
        // Services
        Provider<AuthService>.value(value: authService),
        Provider<StoreService>.value(value: storeService),
        
        // Provider principal
        ChangeNotifierProvider(
          create: (context) => AppProvider(
            authService: authService,
            storeService: storeService,
          )..init(),
        ),
      ],
      child: const FlaGestAppContent(),
    );
  }
}

class FlaGestAppContent extends StatelessWidget {
  const FlaGestAppContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          
          // Thème dynamique
          theme: appProvider.currentTheme,
          
          // Routes
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreenWrapper(),
            '/login': (context) => const LoginScreen(),
            '/home': (context) => const HomeScreen(),
          },
          
          // Support multi-langue
          locale: Locale(appProvider.languageCode),
          supportedLocales: const [
            Locale('fr'),
            Locale('en'),
          ],
        );
      },
    );
  }
}

/// Wrapper pour la splash screen avec vérification d'authentification
class SplashScreenWrapper extends StatefulWidget {
  const SplashScreenWrapper({super.key});

  @override
  State<SplashScreenWrapper> createState() => _SplashScreenWrapperState();
}

class _SplashScreenWrapperState extends State<SplashScreenWrapper> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    final appProvider = context.read<AppProvider>();
    
    if (appProvider.isInitialized) {
      Navigator.of(context).pushReplacementNamed(
        appProvider.isAuthenticated ? '/home' : '/login',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}

/// Splash Screen animée
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: FlagestColors.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: FlagestShadows.lg,
                ),
                child: const Icon(
                  Icons.shop_2_rounded,
                  size: 60,
                  color: FlagestColors.primary,
                ),
              ),
              const SizedBox(height: 32),
              
              // Nom de l'application
              const Text(
                'FlaGest',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              
              // Slogan
              Text(
                'Gestion Commerciale Intelligente',
                style: FlagestTypography.bodyMedium.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 48),
              
              // Indicateur de chargement
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
