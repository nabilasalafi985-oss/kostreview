import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/api_config.dart';
import '../../models/kost_model.dart';
import '../../models/review_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/kost_service.dart';
import '../../services/review_service.dart';
import 'add_review_screen.dart';
import 'edit_kost_screen.dart';

class KostDetailScreen extends StatefulWidget {
  final int kostId;

  const KostDetailScreen({super.key, required this.kostId});

  @override
  State<KostDetailScreen> createState() => _KostDetailScreenState();
}

class _KostDetailScreenState extends State<KostDetailScreen> {
  final KostService kostService = KostService();
  final ReviewService reviewService = ReviewService();

  KostModel? kost;
  bool isLoading = true;
  bool isDeleting = false;
  bool isFavoriteLoading = false;
  int? processingReviewId;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadKostDetail();
  }

  Future<void> _loadKostDetail() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await kostService
          .getKostDetail(widget.kostId)
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;

      setState(() {
        kost = result;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            'Gagal mengambil detail kost. Pastikan Laravel aktif dan IP API benar.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  String formatPrice(int price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return formatter.format(price);
  }

  bool get isOwner {
    final user = context.read<AuthProvider>().user;

    if (user == null || kost == null) {
      return false;
    }

    return user.role == 'pemilik' && user.id == kost!.ownerId;
  }

  bool get isMahasiswa {
    final user = context.read<AuthProvider>().user;
    return user?.role == 'mahasiswa';
  }

  ReviewModel? _currentUserReview(KostModel data) {
    final user = context.read<AuthProvider>().user;

    if (user == null) {
      return null;
    }

    for (final review in data.reviews) {
      if (review.userId == user.id) {
        return review;
      }
    }

    return null;
  }

  bool _canManageReview(ReviewModel review) {
    final user = context.read<AuthProvider>().user;

    return user?.role == 'mahasiswa' && review.userId == user?.id;
  }

  String _formatReviewDate(String? createdAt) {
    if (createdAt == null || createdAt.isEmpty) {
      return '';
    }

    try {
      final parsedDate = DateTime.parse(createdAt).toLocal();
      return DateFormat('dd/MM/yyyy HH:mm').format(parsedDate);
    } catch (_) {
      return createdAt;
    }
  }

  Future<void> _toggleFavorite() async {
    final token = context.read<AuthProvider>().token;

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kamu harus login terlebih dahulu')),
      );
      return;
    }

    if (!isMahasiswa) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya mahasiswa yang bisa memakai fitur favorite'),
        ),
      );
      return;
    }

    setState(() {
      isFavoriteLoading = true;
    });

    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/favorites/${widget.kostId}');

      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      final decoded = jsonDecode(response.body);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decoded['message']?.toString() ?? 'Favorite berhasil diperbarui',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $error')));
    } finally {
      if (mounted) {
        setState(() {
          isFavoriteLoading = false;
        });
      }
    }
  }

  Future<void> _openAddReviewScreen() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddReviewScreen(kostId: widget.kostId)),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadKostDetail();
    }
  }

  Future<void> _openEditReviewScreen(ReviewModel review) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddReviewScreen(kostId: widget.kostId, review: review),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadKostDetail();
    }
  }

  Future<void> _deleteReview(ReviewModel review) async {
    if (!_canManageReview(review)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kamu hanya bisa menghapus review milikmu sendiri'),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Review'),
          content: const Text('Yakin ingin menghapus review ini?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    final token = context.read<AuthProvider>().token;

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kamu harus login terlebih dahulu')),
      );
      return;
    }

    setState(() {
      processingReviewId = review.id;
    });

    try {
      final result = await reviewService.deleteReview(
        token: token,
        reviewId: review.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Review berhasil dihapus')),
      );

      if (result['success'] == true) {
        await _loadKostDetail();
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak bisa terhubung ke server. Pastikan Laravel aktif.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          processingReviewId = null;
        });
      }
    }
  }

  Future<void> _openEditKostScreen() async {
    if (kost == null) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditKostScreen(kost: kost!)),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadKostDetail();

      if (!mounted) return;

      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteKost() async {
    if (kost == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Kost'),
          content: Text(
            'Yakin ingin menghapus ${kost!.name}? Data foto, review, dan favorite juga akan terhapus.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    final token = context.read<AuthProvider>().token;

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kamu harus login terlebih dahulu')),
      );
      return;
    }

    if (!isOwner) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kamu tidak punya akses untuk menghapus kost ini'),
        ),
      );
      return;
    }

    setState(() {
      isDeleting = true;
    });

    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/kosts/${widget.kostId}');

      final response = await http
          .delete(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      final decoded = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decoded['message']?.toString() ?? 'Kost berhasil dihapus',
            ),
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decoded['message']?.toString() ?? 'Gagal menghapus kost',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $error')));
    } finally {
      if (mounted) {
        setState(() {
          isDeleting = false;
        });
      }
    }
  }

  Widget _buildImages(KostModel kost) {
    if (kost.images.isEmpty) {
      return Container(
        height: 250,
        width: double.infinity,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.home_work_outlined, size: 72),
      );
    }

    return SizedBox(
      height: 250,
      child: PageView.builder(
        itemCount: kost.images.length,
        itemBuilder: (context, index) {
          final imageUrl =
              '${ApiConfig.storageUrl}/${kost.images[index].image}';

          return Stack(
            children: [
              CachedNetworkImage(
                imageUrl: imageUrl,
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) {
                  return const SizedBox(
                    height: 250,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                errorWidget: (context, url, error) {
                  return Container(
                    height: 250,
                    width: double.infinity,
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.broken_image_outlined, size: 72),
                  );
                },
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${index + 1}/${kost.images.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final isAvailable = status == 'available';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isAvailable ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isAvailable ? 'Tersedia' : 'Penuh',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: isAvailable
              ? const Color(0xFF166534)
              : const Color(0xFF991B1B),
        ),
      ),
    );
  }

  Widget _buildFacilities(KostModel kost) {
    if (kost.facilities.isEmpty) {
      return const Text(
        'Belum ada fasilitas',
        style: TextStyle(color: Colors.grey),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: kost.facilities.map((facility) {
        return Chip(label: Text(facility.name));
      }).toList(),
    );
  }

  Widget _buildRating(KostModel kost) {
    final hasRating = kost.ratingAverage > 0;

    return Row(
      children: [
        Icon(
          Icons.star_rounded,
          color: hasRating ? const Color(0xFFF59E0B) : Colors.grey,
        ),
        const SizedBox(width: 4),
        Text(
          hasRating
              ? '${kost.ratingAverage.toStringAsFixed(1)} (${kost.reviewsCount} review)'
              : 'Belum ada rating',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildOwnerActions() {
    if (!isOwner) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _openEditKostScreen,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Kost'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isDeleting ? null : _deleteKost,
            icon: isDeleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline),
            label: Text(isDeleting ? 'Menghapus...' : 'Hapus'),
          ),
        ),
      ],
    );
  }

  Widget _buildMahasiswaActions(KostModel kost) {
    if (!isMahasiswa) {
      return const SizedBox.shrink();
    }

    final userReview = _currentUserReview(kost);
    final isReviewProcessing =
        userReview != null && processingReviewId == userReview.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: isFavoriteLoading ? null : _toggleFavorite,
          icon: isFavoriteLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.favorite_border),
          label: Text(
            isFavoriteLoading ? 'Memproses...' : 'Tambahkan ke Favorite',
          ),
        ),
        const SizedBox(height: 10),
        if (userReview == null)
          FilledButton.icon(
            onPressed: _openAddReviewScreen,
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text('Tambah Review'),
          )
        else
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    _openEditReviewScreen(userReview);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Review'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isReviewProcessing
                      ? null
                      : () {
                          _deleteReview(userReview);
                        },
                  icon: isReviewProcessing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                  label: Text(isReviewProcessing ? 'Menghapus...' : 'Hapus'),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildStars(int rating, {double size = 18}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star_rounded : Icons.star_border_rounded,
          size: size,
          color: const Color(0xFFF59E0B),
        );
      }),
    );
  }

  Widget _buildReviewMetric({
    required String label,
    required int? value,
    required IconData icon,
  }) {
    if (value == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF64748B)),
          const SizedBox(width: 5),
          Text(
            '$label $value/5',
            style: const TextStyle(
              color: Color(0xFF475569),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    final canManage = _canManageReview(review);
    final reviewerName = review.user?.name.isNotEmpty == true
        ? review.user!.name
        : 'Mahasiswa';
    final date = _formatReviewDate(review.createdAt);
    final isProcessing = processingReviewId == review.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFEFF6FF),
                foregroundColor: const Color(0xFF2563EB),
                child: Text(
                  reviewerName.isEmpty ? '?' : reviewerName[0].toUpperCase(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            reviewerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (canManage) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Review kamu',
                              style: TextStyle(
                                color: Color(0xFF047857),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        _buildStars(review.rating, size: 17),
                        if (date.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (canManage)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit review',
                      onPressed: () {
                        _openEditReviewScreen(review);
                      },
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Hapus review',
                      onPressed: isProcessing
                          ? null
                          : () {
                              _deleteReview(review);
                            },
                      icon: isProcessing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.comment,
            style: const TextStyle(height: 1.45, color: Color(0xFF334155)),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildReviewMetric(
                label: 'WiFi',
                value: review.wifiRating,
                icon: Icons.wifi,
              ),
              _buildReviewMetric(
                label: 'Keamanan',
                value: review.securityRating,
                icon: Icons.security_outlined,
              ),
              _buildReviewMetric(
                label: 'Kebersihan',
                value: review.cleanlinessRating,
                icon: Icons.cleaning_services_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviews(KostModel kost) {
    if (kost.reviews.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Text(
          'Belum ada review untuk kost ini.',
          style: TextStyle(color: Color(0xFF64748B)),
        ),
      );
    }

    return Column(children: kost.reviews.map(_buildReviewCard).toList());
  }

  Widget _buildContent(KostModel kost) {
    return RefreshIndicator(
      onRefresh: _loadKostDetail,
      child: ListView(
        children: [
          _buildImages(kost),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        kost.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _buildStatusBadge(kost.status),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${kost.city} • ${kost.address}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '${formatPrice(kost.price)} / bulan',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(height: 12),
                _buildRating(kost),
                const SizedBox(height: 20),
                _buildOwnerActions(),
                _buildMahasiswaActions(kost),
                _buildSectionTitle('Deskripsi'),
                Text(kost.description ?? '-'),
                _buildSectionTitle('Aturan Kost'),
                Text(kost.rules ?? '-'),
                _buildSectionTitle('Fasilitas'),
                _buildFacilities(kost),
                _buildSectionTitle('Review'),
                if (kost.reviewsCount > 0) ...[
                  Text(
                    'Terdapat ${kost.reviewsCount} review untuk kost ini.',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                ],
                _buildReviews(kost),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64),
            const SizedBox(height: 16),
            Text(
              errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loadKostDetail,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = kost;

    return Scaffold(
      appBar: AppBar(title: Text(data?.name ?? 'Detail Kost')),
      body: Builder(
        builder: (context) {
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (errorMessage != null) {
            return _buildError();
          }

          if (data == null) {
            return const Center(child: Text('Data kost tidak ditemukan'));
          }

          return _buildContent(data);
        },
      ),
    );
  }
}
