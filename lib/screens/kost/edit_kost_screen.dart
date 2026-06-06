import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/api_config.dart';
import '../../models/kost_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/facility_service.dart';
import '../../services/kost_service.dart';

class EditKostScreen extends StatefulWidget {
  final KostModel kost;

  const EditKostScreen({super.key, required this.kost});

  @override
  State<EditKostScreen> createState() => _EditKostScreenState();
}

class _EditKostScreenState extends State<EditKostScreen> {
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final rulesController = TextEditingController();

  final KostService kostService = KostService();
  final FacilityService facilityService = FacilityService();
  final ImagePicker imagePicker = ImagePicker();

  late Future<List<FacilityModel>> facilitiesFuture;
  late List<KostImageModel> existingImages;

  final Set<int> selectedFacilityIds = {};
  final List<XFile> selectedImages = [];

  String selectedStatus = 'available';
  bool isLoading = false;
  bool isDeletingImage = false;

  @override
  void initState() {
    super.initState();

    nameController.text = widget.kost.name;
    addressController.text = widget.kost.address;
    cityController.text = widget.kost.city;
    priceController.text = widget.kost.price.toString();
    descriptionController.text = widget.kost.description ?? '';
    rulesController.text = widget.kost.rules ?? '';
    selectedStatus = widget.kost.status;

    selectedFacilityIds.addAll(
      widget.kost.facilities.map((facility) => facility.id),
    );

    existingImages = List<KostImageModel>.from(widget.kost.images);
    facilitiesFuture = facilityService.getFacilities();
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    cityController.dispose();
    priceController.dispose();
    descriptionController.dispose();
    rulesController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final images = await imagePicker.pickMultiImage(imageQuality: 80);

      if (!mounted) return;

      if (images.isNotEmpty) {
        setState(() {
          selectedImages.addAll(images);
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memilih foto: $error')));
    }
  }

  void _removeSelectedImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  Future<void> _deleteExistingImage(KostImageModel image) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Foto'),
          content: const Text('Yakin ingin menghapus foto ini?'),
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
      isDeletingImage = true;
    });

    try {
      final result = await kostService.deleteKostImage(
        token: token,
        imageId: image.id,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          existingImages.removeWhere((item) => item.id == image.id);
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Foto berhasil dihapus')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak bisa menghapus foto. Pastikan Laravel aktif.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeletingImage = false;
        });
      }
    }
  }

  Future<void> _submitUpdate() async {
    final name = nameController.text.trim();
    final address = addressController.text.trim();
    final city = cityController.text.trim();
    final priceText = priceController.text.trim();
    final description = descriptionController.text.trim();
    final rules = rulesController.text.trim();

    if (name.isEmpty || address.isEmpty || city.isEmpty || priceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama, alamat, kota, dan harga wajib diisi'),
        ),
      );
      return;
    }

    final price = int.tryParse(priceText);

    if (price == null || price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga harus berupa angka yang valid')),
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

    if (user.role != 'pemilik' || user.id != widget.kost.ownerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kamu tidak punya akses untuk mengubah kost ini'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result = await kostService.updateKost(
        token: token,
        kostId: widget.kost.id,
        name: name,
        address: address,
        city: city,
        price: price,
        description: description,
        rules: rules,
        status: selectedStatus,
        facilityIds: selectedFacilityIds.toList(),
        images: selectedImages,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Kost berhasil diperbarui'),
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal memperbarui kost'),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: selectedStatus,
      decoration: const InputDecoration(
        labelText: 'Status Kost',
        prefixIcon: Icon(Icons.info_outline),
        border: OutlineInputBorder(),
      ),
      items: const [
        DropdownMenuItem(value: 'available', child: Text('Tersedia')),
        DropdownMenuItem(value: 'full', child: Text('Penuh')),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() {
            selectedStatus = value;
          });
        }
      },
    );
  }

  Widget _buildFacilitiesSection() {
    return FutureBuilder<List<FacilityModel>>(
      future: facilitiesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Gagal mengambil fasilitas',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () {
                  setState(() {
                    facilitiesFuture = facilityService.getFacilities();
                  });
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          );
        }

        final facilities = snapshot.data ?? [];

        if (facilities.isEmpty) {
          return const Text('Belum ada data fasilitas');
        }

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: facilities.map((facility) {
            final isSelected = selectedFacilityIds.contains(facility.id);

            return FilterChip(
              label: Text(facility.name),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    selectedFacilityIds.add(facility.id);
                  } else {
                    selectedFacilityIds.remove(facility.id);
                  }
                });
              },
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildExistingImagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto Saat Ini',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (existingImages.isEmpty)
          const Text('Belum ada foto lama')
        else
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: existingImages.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 10);
              },
              itemBuilder: (context, index) {
                final image = existingImages[index];
                final imageUrl = '${ApiConfig.storageUrl}/${image.image}';

                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        placeholder: (context, url) {
                          return const SizedBox(
                            width: 120,
                            height: 120,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        },
                        errorWidget: (context, url, error) {
                          return Container(
                            width: 120,
                            height: 120,
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.broken_image_outlined),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: isDeletingImage
                            ? null
                            : () {
                                _deleteExistingImage(image);
                              },
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.delete_outline, size: 18),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildImagePickerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tambah Foto Baru',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _pickImages,
            icon: const Icon(Icons.image_outlined),
            label: const Text('Pilih Foto dari Galeri'),
          ),
        ),
        const SizedBox(height: 12),
        if (selectedImages.isNotEmpty)
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: selectedImages.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 10);
              },
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(selectedImages[index].path),
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () => _removeSelectedImage(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 18),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Kost')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Ubah Data Kost',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pastikan informasi kost sesuai kondisi terbaru.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            _buildTextField(
              controller: nameController,
              label: 'Nama Kost',
              icon: Icons.home_work_outlined,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: addressController,
              label: 'Alamat Lengkap',
              icon: Icons.location_on_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: cityController,
              label: 'Kota',
              icon: Icons.location_city_outlined,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: priceController,
              label: 'Harga per Bulan',
              icon: Icons.payments_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _buildStatusDropdown(),
            const SizedBox(height: 16),
            _buildTextField(
              controller: descriptionController,
              label: 'Deskripsi Kost',
              icon: Icons.description_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: rulesController,
              label: 'Aturan Kost',
              icon: Icons.rule_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            const Text(
              'Fasilitas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildFacilitiesSection(),
            const SizedBox(height: 28),
            _buildExistingImagesSection(),
            const SizedBox(height: 28),
            _buildImagePickerSection(),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: isLoading ? null : _submitUpdate,
                icon: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(isLoading ? 'Menyimpan...' : 'Simpan Perubahan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
