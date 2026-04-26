import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/design_system.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/app_provider.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLogin = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = context.read<AuthService>();
    final appProvider = context.read<AppProvider>();

    try {
      if (_isLogin) {
        await authService.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await authService.signUpWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }

      if (!mounted) return;

      // Initialiser les magasins après connexion
      if (appProvider.isAuthenticated) {
        final userId = appProvider.currentUser!.id;
        await appProvider.storeService.init(userId);
        
        // Créer un magasin par défaut si aucun n'existe
        if (appProvider.storeService.stores.isEmpty) {
          await appProvider.storeService.createDefaultStore(userId);
        }
      }

      Navigator.of(context).pushReplacementNamed('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: FlagestColors.error,
        ),
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    final authService = context.read<AuthService>();
    final appProvider = context.read<AppProvider>();

    try {
      final credential = await authService.signInWithGoogle();
      
      if (credential == null) return; // Annulé par l'utilisateur

      if (!mounted) return;

      // Initialiser les magasins après connexion
      if (appProvider.isAuthenticated) {
        final userId = appProvider.currentUser!.id;
        await appProvider.storeService.init(userId);
        
        if (appProvider.storeService.stores.isEmpty) {
          await appProvider.storeService.createDefaultStore(userId);
        }
      }

      Navigator.of(context).pushReplacementNamed('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: FlagestColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(FlagestSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: FlagestSpacing.xxl),
              
              // Logo
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: FlagestColors.primaryGradient,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: FlagestShadows.lg,
                  ),
                  child: const Icon(
                    Icons.shop_2_rounded,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
              
              const SizedBox(height: FlagestSpacing.lg),
              
              // Titre
              Text(
                AppConstants.appName,
                textAlign: TextAlign.center,
                style: FlagestTypography.h1.copyWith(
                  gradient: FlagestColors.primaryGradient,
                  foreground: Paint()..shader = FlagestColors.primaryGradient.createShader(
                    const Rect.fromLTWH(0, 0, 200, 70),
                  ),
                ),
              ),
              
              Text(
                'Gestion Commerciale Intelligente',
                textAlign: TextAlign.center,
                style: FlagestTypography.bodyMedium.copyWith(
                  color: FlagestColors.textSecondary,
                ),
              ),
              
              const SizedBox(height: FlagestSpacing.xxl),
              
              // Formulaire
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre email';
                        }
                        if (!value.contains('@')) {
                          return 'Email invalide';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: FlagestSpacing.md),
                    
                    // Mot de passe
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outlined),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre mot de passe';
                        }
                        if (value.length < 6) {
                          return 'Le mot de passe doit contenir au moins 6 caractères';
                        }
                        return null;
                      },
                    ),
                    
                    if (!_isLogin) ...[
                      const SizedBox(height: FlagestSpacing.md),
                      
                      // Confirmation mot de passe
                      TextFormField(
                        obscureText: _obscurePassword,
                        decoration: const InputDecoration(
                          labelText: 'Confirmer le mot de passe',
                          prefixIcon: Icon(Icons.lock_outlined),
                        ),
                        validator: (value) {
                          if (value != _passwordController.text) {
                            return 'Les mots de passe ne correspondent pas';
                          }
                          return null;
                        },
                      ),
                    ],
                    
                    const SizedBox(height: FlagestSpacing.lg),
                    
                    // Bouton de connexion/inscription
                    Consumer<AuthService>(
                      builder: (context, authService, child) {
                        return ElevatedButton(
                          onPressed: authService.isLoading ? null : _handleAuth,
                          child: Padding(
                            padding: const EdgeInsets.all(FlagestSpacing.sm),
                            child: authService.isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : Text(_isLogin ? 'Se connecter' : "S'inscrire"),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: FlagestSpacing.lg),
              
              // Séparateur
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: FlagestSpacing.md),
                    child: Text(
                      'OU',
                      style: FlagestTypography.bodySmall.copyWith(
                        color: FlagestColors.textTertiary,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              
              const SizedBox(height: FlagestSpacing.lg),
              
              // Bouton Google
              OutlinedButton.icon(
                onPressed: _signInWithGoogle,
                icon: Image.network(
                  'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                  height: 24,
                ),
                label: const Text('Continuer avec Google'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(FlagestSpacing.md),
                ),
              ),
              
              const SizedBox(height: FlagestSpacing.xl),
              
              // Toggle login/inscription
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isLogin
                        ? "Vous n'avez pas de compte ? "
                        : 'Vous avez déjà un compte ? ',
                    style: FlagestTypography.bodyMedium.copyWith(
                      color: FlagestColors.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLogin = !_isLogin;
                      });
                    },
                    child: Text(_isLogin ? "S'inscrire" : 'Se connecter'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
