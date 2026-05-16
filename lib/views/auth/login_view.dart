import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/wave_background.dart';
import '../../view_models/auth_view_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();

    return Scaffold(
      body: WaveBackground(
        waveHeight: 240,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('anjos',
                            style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w300,
                                color: AppColors.vinho,
                                fontStyle: FontStyle.italic,
                                height: 0.95)),
                        Text('urbanos',
                            style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w400,
                                color: AppColors.vinho,
                                fontStyle: FontStyle.italic,
                                height: 0.95)),
                      ],
                    ),
                    const SizedBox(width: 6),
                    Transform.rotate(
                      angle: -0.2,
                      child: const Icon(Icons.air,
                          size: 40, color: AppColors.vinho),
                    ),
                  ],
                ),
                const SizedBox(height: 60),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text('Login',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.vinho)),
                        const SizedBox(height: 8),
                        const Text('Preencha seus dados:',
                            style: TextStyle(
                                color: AppColors.cinzaTexto, fontSize: 13)),
                        const SizedBox(height: 24),
                        if (authViewModel.errorMessage != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              border:
                                  Border.all(color: const Color(0xFFC62828)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              authViewModel.errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Color(0xFFC62828),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13),
                            ),
                          ),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          textCapitalization: TextCapitalization.none,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            filled: true,
                            fillColor: AppColors.pessego.withOpacity(0.4),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: 'Senha',
                            filled: true,
                            fillColor: AppColors.pessego.withOpacity(0.4),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.vinho,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: authViewModel.isLoading
                                ? null
                                : () async {
                                    final emailNormalizado = _emailController
                                        .text
                                        .trim()
                                        .toLowerCase();
                                    final success =
                                        await authViewModel.login(
                                      emailNormalizado,
                                      _passwordController.text,
                                    );
                                    if (success && mounted) {
                                      Navigator.pushReplacementNamed(
                                          context, '/home');
                                    }
                                  },
                            child: authViewModel.isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : const Text('Logar',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Não tem uma conta? ',
                        style: TextStyle(color: AppColors.marromEscuro)),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/cadastro'),
                      child: const Text(
                        'Cadastre-se',
                        style: TextStyle(
                          color: AppColors.vinho,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}