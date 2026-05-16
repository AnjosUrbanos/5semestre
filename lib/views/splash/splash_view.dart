import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/wave_background.dart';
import '../../view_models/auth_view_model.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _verificarSessao();
  }

  Future<void> _verificarSessao() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    final autoLogado = await context.read<AuthViewModel>().tryAutoLogin();
    if (!mounted) return;

    if (autoLogado) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WaveBackground(
        waveHeight: 320,
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo com asinha (inspirada no figma)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'anjos',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w300,
                            color: AppColors.vinho,
                            fontStyle: FontStyle.italic,
                            height: 0.95,
                          ),
                        ),
                        Text(
                          'urbanos',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w400,
                            color: AppColors.vinho,
                            fontStyle: FontStyle.italic,
                            height: 0.95,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    // Asinha (ícone)
                    Transform.rotate(
                      angle: -0.2,
                      child: const Icon(
                        Icons.air,
                        size: 56,
                        color: AppColors.vinho,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 80),
                const Text(
                  'Conectando quem ajuda\na quem precisa',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.marromEscuro,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    color: AppColors.vinho,
                    strokeWidth: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}