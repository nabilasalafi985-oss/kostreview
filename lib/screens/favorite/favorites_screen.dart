import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/api_config.dart';
import '../../models/kost_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/kost_card.dart';
import '../kost/kost_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final bool showAppBar;

  const FavoritesScreen({
    super.key,
    this.showAppBar = true,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool isLoading = false;
  String? errorMessage;
  List<KostModel> favoriteKosts = [];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavorites();
    });
  }

  Future<void> _loadFavorites() async {
    final token = context.read<AuthProvider>().token;

    if (token == null) {
      setState(() {
        errorMessage = 'Kamu harus login terlebih dahulu';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/favorites');

      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      final decoded = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
        final data = decoded['data'];

        if (data is List) {
          final kosts = data
              .where((item) {
                if (item is! Map) return false;
                return item['kost'] is Map;
              })
              .map((item) {
                final favorite = Map<String, dynamic>.from(item as Map);
                final kostJson = Map<String, dynamic>.from(
                  favorite['kost'] as Map,
                );

                return KostModel.fromJson(kostJson);
              })
              .toList();

          setState(() {
            favoriteKosts = kosts;
          });
        } else {
          setState(() {
            favoriteKosts = [];
          });
        }
      } else {
        setState(() {
          errorMessage =
              decoded['message']?.toString() ?? 'Gagal mengambil favorite';
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            'Gagal mengambil favorite. Pastikan Laravel aktif dan IP API benar.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _openKostDetail(int kostId) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => KostDetailScreen(kostId: kostId),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadFavorites();
    }
  }

  Future<void> _removeFavorite(int kostId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Favorite'),
          content: const Text('Yakin ingin menghapus kost ini dari favorite?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Tidak'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              child: const Text('Ya'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    final token = context.read<AuthProvider>().token;

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kamu harus login terlebih dahulu'),
        ),
      );
      return;
    }

    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/favorites/$kostId');

      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      Map<String, dynamic> decoded = {};

      if (response.body.isNotEmpty) {
        final result = jsonDecode(response.body);

        if (result is Map<String, dynamic>) {
          decoded = result;
        }
      }

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          favoriteKosts.removeWhere((kost) => kost.id == kostId);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decoded['message']?.toString() ?? 'Kost dihapus dari favorite',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decoded['message']?.toString() ?? 'Gagal menghapus favorite',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $error'),
        ),
      );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_border,
              size: 72,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada kost favorite',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan kost ke favorite agar mudah ditemukan lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _loadFavorites,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loadFavorites,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return _buildErrorState();
    }

    if (favoriteKosts.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadFavorites,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: favoriteKosts.length,
        itemBuilder: (context, index) {
          final kost = favoriteKosts[index];

          return Column(
            children: [
              KostCard(
                kost: kost,
                onTap: () {
                  _openKostDetail(kost.id);
                },
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _removeFavorite(kost.id);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus dari Favorite'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: widget.showAppBar
          ? AppBar(
              automaticallyImplyLeading: false,
              title: const Text('Favorite Kost'),
              backgroundColor: const Color(0xFFF8FAFC),
              actions: [
                IconButton(
                  onPressed: isLoading ? null : _loadFavorites,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                ),
              ],
            )
          : null,
      body: _buildBody(),
    );
  }
}