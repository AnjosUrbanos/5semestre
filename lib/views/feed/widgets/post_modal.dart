import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../view_models/feed_view_model.dart';

class PostModal extends StatefulWidget {
  const PostModal({super.key});

  @override
  State<PostModal> createState() => _PostModalState();
}

class _PostModalState extends State<PostModal> {
  final TextEditingController _msgController = TextEditingController();
  String _selectedType = 'pedido';
  String _selectedCategory = 'Alimentos';
  bool _isPublishing = false;

  static const categorias = [
    'Alimentos',
    'Roupas',
    'Transporte',
    'Saúde',
    'Educação',
    'Abrigo',
    'Trabalho',
    'Outros',
  ];

  Future<void> _publicar() async {
    if (_msgController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Escreva uma mensagem antes de publicar.")),
      );
      return;
    }

    setState(() => _isPublishing = true);

    final success = await context.read<FeedViewModel>().createPost(
          mensagem: _msgController.text.trim(),
          tags: [_selectedCategory],
          type: _selectedType,
        );

    if (!mounted) return;
    setState(() => _isPublishing = false);

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Publicado com sucesso! 🙌")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Não foi possível publicar.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.cinzaBorda,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Nova Publicação',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.marromEscuro,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Compartilhe um pedido ou uma oferta de ajuda.',
                style: TextStyle(color: AppColors.cinzaTexto, fontSize: 13),
              ),
              const SizedBox(height: 20),

              const Text('Tipo:',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.marromEscuro)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _TypeButton(
                      label: '🆘 Pedido',
                      selected: _selectedType == 'pedido',
                      color: AppColors.terracota,
                      bgClaro: AppColors.terracotaClaro,
                      onTap: () => setState(() => _selectedType = 'pedido'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TypeButton(
                      label: '🤝 Oferta',
                      selected: _selectedType == 'oferta',
                      color: AppColors.mentaEscuro,
                      bgClaro: AppColors.mentaClaro,
                      onTap: () => setState(() => _selectedType = 'oferta'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text('Categoria:',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.marromEscuro)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.cremeSuave,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.cinzaBorda),
                ),
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: categorias
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v!),
                ),
              ),
              const SizedBox(height: 20),

              const Text('Mensagem:',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.marromEscuro)),
              const SizedBox(height: 8),
              TextField(
                controller: _msgController,
                maxLines: 4,
                maxLength: 300,
                decoration: InputDecoration(
                  hintText:
                      'Descreva o que você precisa ou está oferecendo...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: AppColors.cremeSuave,
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.terracota,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _isPublishing ? null : _publicar,
                  child: _isPublishing
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Publicar',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final Color bgClaro;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.bgClaro,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? bgClaro : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? color : AppColors.cinzaBorda,
            width: selected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? color : AppColors.cinzaTexto,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}