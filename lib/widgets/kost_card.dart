import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/api_config.dart';
import '../core/app_theme.dart';
import '../models/kost_model.dart';

class KostCard extends StatelessWidget {
  final KostModel kost;
  final VoidCallback? onTap;

  const KostCard({super.key, required this.kost, this.onTap});

  String get formattedPrice {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return formatter.format(kost.price);
  }

  String get imageUrl {
    if (kost.images.isEmpty) {
      return '';
    }

    return '${ApiConfig.storageUrl}/${kost.images.first.image}';
  }

  Widget _buildImage(BuildContext context) {
    if (imageUrl.isEmpty) {
      return Container(
        height: 170,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: const Icon(
          Icons.home_work_outlined,
          size: 56,
          color: AppTheme.mutedTextColor,
        ),
      );
    }

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        height: 170,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) {
          return Container(
            height: 170,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Center(child: CircularProgressIndicator()),
          );
        },
        errorWidget: (context, url, error) {
          return Container(
            height: 170,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Icon(
              Icons.broken_image_outlined,
              size: 52,
              color: AppTheme.mutedTextColor,
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isAvailable = kost.status == 'available';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isAvailable ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isAvailable ? 'Tersedia' : 'Penuh',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isAvailable
              ? const Color(0xFF166534)
              : const Color(0xFF991B1B),
        ),
      ),
    );
  }

  Widget _buildRating() {
    final hasRating = kost.ratingAverage > 0;

    return Row(
      children: [
        Icon(
          Icons.star_rounded,
          size: 18,
          color: hasRating ? const Color(0xFFF59E0B) : AppTheme.mutedTextColor,
        ),
        const SizedBox(width: 4),
        Text(
          hasRating
              ? '${kost.ratingAverage.toStringAsFixed(1)} (${kost.reviewsCount})'
              : 'Belum ada rating',
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.mutedTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFacilities() {
    if (kost.facilities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: kost.facilities.take(3).map((facility) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            facility.name,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  _buildImage(context),
                  Positioned(top: 12, right: 12, child: _buildStatusBadge()),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kost.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 17,
                          color: AppTheme.mutedTextColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${kost.city} • ${kost.address}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.mutedTextColor,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$formattedPrice / bulan',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildRating(),
                    if (kost.facilities.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildFacilities(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
