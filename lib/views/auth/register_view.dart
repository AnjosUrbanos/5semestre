import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/wave_background.dart';
import '../../view_models/auth_view_model.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _sobrenomeController = TextEditingController();
  final TextEditingController _estadoController = TextEditingController();
  final TextEditingController _cidadeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  final TextEditingController _repetirSenhaController = TextEditingController();

  String? _localError;

  InputDecoration _campoDecor(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.pessego.withOpacity(0.4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();

    return Scaffold(
      body: WaveBackground(
        waveHeight: 200,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.vinho, size: 26),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('anjos',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w300,
                                color: AppColors.vinho,
                                fontStyle: FontStyle.italic,
                                height: 0.95)),
                        Text('urbanos',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w400,
                                color: AppColors.vinho,
                                fontStyle: FontStyle.italic,
                                height: 0.95)),
                      ],
                    ),
                    const SizedBox(width: 4),
                    Transform.rotate(
                      angle: -0.2,
                      child: const Icon(Icons.air,
                          size: 36, color: AppColors.vinho),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(24),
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: Text('Cadastro',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.vinho)),
                      ),
                      const SizedBox(height: 20),
                      if (_localError != null ||
                          authViewModel.errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEE),
                            border:
                                Border.all(color: const Color(0xFFC62828)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _localError ?? authViewModel.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Color(0xFFC62828),
                                fontWeight: FontWeight.bold,
                                fontSize: 13),
                          ),
                        ),
                      TextField(
                        controller: _nomeController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _campoDecor('Primeiro nome'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _sobrenomeController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _campoDecor('Sobrenome'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _estadoController,
                              textCapitalization:
                                  TextCapitalization.characters,
                              maxLength: 2,
                              decoration: _campoDecor('Estado (UF)')
                                  .copyWith(counterText: ''),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _cidadeController,
                              textCapitalization: TextCapitalization.words,
                              decoration: _campoDecor('Cidade'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textCapitalization: TextCapitalization.none,
                        decoration: _campoDecor('Email'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _senhaController,
                        obscureText: true,
                        decoration: _campoDecor('Senha'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _repetirSenhaController,
                        obscureText: true,
                        decoration: _campoDecor('Repetir senha'),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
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
                                  if (_senhaController.text !=
                                      _repetirSenhaController.text) {
                                    setState(() => _localError =
                                        "As senhas não coincidem!");
                                    return;
                                  }
                                  setState(() => _localError = null);

                                  final nomeCompleto =
                                      "${_nomeController.text.trim()} ${_sobrenomeController.text.trim()}";
                                  final localizacao =
                                      "${_cidadeController.text.trim()} - ${_estadoController.text.trim().toUpperCase()}";
                                  final emailNormalizado = _emailController
                                      .text
                                      .trim()
                                      .toLowerCase();

                                  final success =
                                      await authViewModel.register(
                                    nomeCompleto,
                                    emailNormalizado,
                                    _senhaController.text,
                                    localizacao,
                                  );

                                  if (success && mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(
                                            content: Text(
                                                "Cadastro realizado com sucesso!")));
                                    Navigator.pushReplacementNamed(
                                        context, '/home');
                                  }
                                },
                          child: authViewModel.isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text('Cadastrar',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}