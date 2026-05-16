import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../view_models/feed_view_model.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  // Categorias inspiradas no seu Filter.jsx
  static const List<String> categorias = [
    'todas',
    'Alimentos',
    'Roupas',
    'Transporte',
    'Saúde',
    'Educação',
    'Abrigo',
    'Trabalho',
    'Outros',
  ];

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<FeedViewModel>();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Linha 1: Tipo (Todos / Pedidos / Ofertas)
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _Chip(
                  label: 'Todos',
                  selected: feed.filterType == 'todos',
                  onTap: () => feed.setFilterType('todos'),
                ),
                const SizedBox(width: 8),
                _Chip(
                  label: '🆘 Precisam de Ajuda',
                  selected: feed.filterType == 'pedido',
                  selectedColor: AppColors.terracota,
                  onTap: () => feed.setFilterType('pedido'),
                ),
                const SizedBox(width: 8),
                _Chip(
                  label: '🤝 Querem Ajudar',
                  selected: feed.filterType == 'oferta',
                  selectedColor: AppColors.mentaEscuro,
                  onTap: () => feed.setFilterType('oferta'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Linha 2: Categorias
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categorias.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final cat = categorias[index];
                return _Chip(
                  label: cat == 'todas' ? 'Todas Categorias' : cat,
                  selected: feed.filterCategory == cat,
                  small: true,
                  onTap: () => feed.setFilterCategory(cat),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? selectedColor;
  final bool small;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? (selectedColor ?? AppColors.marromEscuro)
        : AppColors.cremeSuave;
    final fg = selected ? Colors.white : AppColors.marromEscuro;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: small ? 12 : 14,
          vertical: small ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.cinzaBorda,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: small ? 12 : 13,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}