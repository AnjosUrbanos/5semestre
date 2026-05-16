import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../view_models/feed_view_model.dart';
import 'widgets/post_item.dart';
import 'widgets/filter_bar.dart';
import 'widgets/post_modal.dart';

class FeedView extends StatefulWidget {
  const FeedView({super.key});

  @override
  State<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<FeedView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<FeedViewModel>().fetchPosts());
  }

  void _abrirNovoPost() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PostModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<FeedViewModel>();

    return Scaffold(
      backgroundColor: AppColors.cremeSuave,
      appBar: AppBar(
        backgroundColor: AppColors.vinho,
        elevation: 0,
        title: const Text(
          'Anjos Urbanos',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => _showSearchDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => feed.fetchPosts(),
          ),
        ],
      ),
      body: Column(
        children: [
          const FilterBar(),
          const Divider(height: 1, color: AppColors.cinzaBorda),
          Expanded(child: _buildFeedBody(feed)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.terracota,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Publicar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: _abrirNovoPost,
      ),
    );
  }

  Widget _buildFeedBody(FeedViewModel feed) {
    if (feed.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.terracota),
      );
    }

    if (feed.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.cinzaTexto),
            const SizedBox(height: 12),
            Text(feed.errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => feed.fetchPosts(),
              child: const Text(
                'Tentar novamente',
                style: TextStyle(color: AppColors.terracota),
              ),
            ),
          ],
        ),
      );
    }

    final posts = feed.posts;

    if (posts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.inbox_outlined,
                size: 56,
                color: AppColors.cinzaTexto,
              ),
              const SizedBox(height: 16),
              const Text(
                'Nenhuma publicação encontrada.',
                style: TextStyle(
                  color: AppColors.marromEscuro,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Tente ajustar os filtros ou seja o primeiro a publicar!',
                style: TextStyle(color: AppColors.cinzaTexto, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => feed.clearFilters(),
                child: const Text(
                  'Limpar filtros',
                  style: TextStyle(color: AppColors.terracota),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => feed.fetchPosts(),
      color: AppColors.terracota,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: posts.length,
        itemBuilder: (context, i) => PostItem(post: posts[i]),
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    final controller = TextEditingController(
      text: context.read<FeedViewModel>().filterCategory,
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buscar'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Buscar por palavra, cidade ou nome...',
          ),
          onSubmitted: (v) {
            context.read<FeedViewModel>().setSearchText(v);
            Navigator.pop(ctx);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<FeedViewModel>().setSearchText('');
              Navigator.pop(ctx);
            },
            child: const Text('Limpar'),
          ),
          TextButton(
            onPressed: () {
              context.read<FeedViewModel>().setSearchText(controller.text);
              Navigator.pop(ctx);
            },
            child: const Text('Buscar'),
          ),
        ],
      ),
    );
  }
}
