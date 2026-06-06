import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/review_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/review_service.dart';

class AddReviewScreen extends StatefulWidget {
  final int kostId;
  final ReviewModel? review;

  const AddReviewScreen({super.key, required this.kostId, this.review});

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final commentController = TextEditingController();
  final ReviewService reviewService = ReviewService();

  int rating = 5;
  int wifiRating = 5;
  int securityRating = 5;
  int cleanlinessRating = 5;
  bool isLoading = false;

  bool get isEditing => widget.review != null;

  @override
  void initState() {
    super.initState();

    final review = widget.review;

    if (review != null) {
      rating = review.rating == 0 ? 5 : review.rating;
      wifiRating = review.wifiRating ?? 5;
      securityRating = review.securityRating ?? 5;
      cleanlinessRating = review.cleanlinessRating ?? 5;
      commentController.text = review.comment;
    }
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final comment = commentController.text.trim();

    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Komentar review wajib diisi')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final token = authProvider.token;
    final user = authProvider.user;

    if (token == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kamu harus login terlebih dahulu')),
      );
      return;
    }

    if (user.role != 'mahasiswa') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya mahasiswa yang bisa memberikan review'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result = isEditing
          ? await reviewService.updateReview(
              token: token,
              reviewId: widget.review!.id,
              rating: rating,
              wifiRating: wifiRating,
              securityRating: securityRating,
              cleanlinessRating: cleanlinessRating,
              comment: comment,
            )
          : await reviewService.addReview(
              token: token,
              kostId: widget.kostId,
              rating: rating,
              wifiRating: wifiRating,
              securityRating: securityRating,
              cleanlinessRating: cleanlinessRating,
              comment: comment,
            );

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ??
                  (isEditing
                      ? 'Review berhasil diperbarui'
                      : 'Review berhasil ditambahkan'),
            ),
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ??
                  (isEditing
                      ? 'Gagal memperbarui review'
                      : 'Gagal menambahkan review'),
            ),
          ),
        );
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
          isLoading = false;
        });
      }
    }
  }

  Widget _buildRatingDropdown({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: List.generate(5, (index) {
        final ratingValue = index + 1;

        return DropdownMenuItem<int>(
          value: ratingValue,
          child: Text('$ratingValue Bintang'),
        );
      }),
      onChanged: (selectedValue) {
        if (selectedValue != null) {
          onChanged(selectedValue);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = isEditing ? 'Edit Review' : 'Tambah Review';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              isEditing ? 'Perbarui review kamu' : 'Bagikan pengalaman kamu',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              isEditing
                  ? 'Sesuaikan rating dan komentar sesuai pengalaman terbaru.'
                  : 'Review kamu akan membantu mahasiswa lain memilih kost yang tepat.',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            _buildRatingDropdown(
              label: 'Rating Keseluruhan',
              value: rating,
              onChanged: (value) {
                setState(() {
                  rating = value;
                });
              },
            ),
            const SizedBox(height: 16),
            _buildRatingDropdown(
              label: 'Rating WiFi',
              value: wifiRating,
              onChanged: (value) {
                setState(() {
                  wifiRating = value;
                });
              },
            ),
            const SizedBox(height: 16),
            _buildRatingDropdown(
              label: 'Rating Keamanan',
              value: securityRating,
              onChanged: (value) {
                setState(() {
                  securityRating = value;
                });
              },
            ),
            const SizedBox(height: 16),
            _buildRatingDropdown(
              label: 'Rating Kebersihan',
              value: cleanlinessRating,
              onChanged: (value) {
                setState(() {
                  cleanlinessRating = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: commentController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Komentar Review',
                hintText: 'Contoh: Kost nyaman, wifi cepat, dan dekat kampus.',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: isLoading ? null : _submitReview,
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isEditing ? 'Simpan Perubahan' : 'Kirim Review'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
