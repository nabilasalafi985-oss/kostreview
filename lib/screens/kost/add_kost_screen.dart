import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/kost_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/facility_service.dart';
import '../../services/kost_service.dart';

class AddKostScreen extends StatefulWidget {
  final bool showAppBar;
  final Future<void> Function()? onSuccess;

  const AddKostScreen({
    super.key,
    this.showAppBar = true,
    this.onSuccess,
  });

  @override
  State<AddKostScreen> createState() => _AddKostScreenState();
}

class _AddKostScreenState extends State<AddKostScreen> {
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final rulesController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();
  final List<XFile> selectedImages = [];

  final KostService kostService = KostService();
  final FacilityService facilityService = FacilityService();

  late Future<List<FacilityModel>> facilitiesFuture;

  String selectedStatus = 'available';
  final Set<int> selectedFacilityIds = {};

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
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

  void _resetForm() {
    nameController.clear();
    addressController.clear();
    cityController.clear();
    priceController.clear();
    descriptionController.clear();
    rulesController.clear();

    setState(() {
      selectedStatus = 'available';
      selectedFacilityIds.clear();
      selectedImages.clear();
    });
  }

  Future<void> _submitKost() async {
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
        const SnackBar(
          content: Text('Harga harus berupa angka yang valid'),
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final token = authProvider.token;
    final user = authProvider.user;

    if (token == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kamu harus login terlebih dahulu'),
        ),
      );
      return;
    }

    if (user.role != 'pemilik') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya pemilik kost yang bisa menambahkan kost'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result = await kostService.createKost(
        token: token,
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
            content: Text(result['message'] ?? 'Kost berhasil ditambahkan'),
          ),
        );

        if (widget.showAppBar) {
          Navigator.pop(context, true);
        } else {
          _resetForm();

          if (widget.onSuccess != null) {
            await widget.onSuccess!();
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menambahkan kost'),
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

  Future<void> _pickImages() async {
    final images = await imagePicker.pickMultiImage(imageQuality: 80);

    if (!mounted) return;

    if (images.isNotEmpty) {
      setState(() {
        selectedImages.addAll(images);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  Widget _buildImagePickerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto Kost',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isLoading ? null : _pickImages,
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
                        onTap: isLoading ? null : () => _removeImage(index),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      enabled: !isLoading,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: selectedStatus,
      decoration: InputDecoration(
        labelText: 'Status Kost',
        prefixIcon: const Icon(Icons.info_outline),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      items: const [
        DropdownMenuItem(
          value: 'available',
          child: Text('Tersedia'),
        ),
        DropdownMenuItem(
          value: 'full',
          child: Text('Penuh'),
        ),
      ],
      onChanged: isLoading
          ? null
          : (value) {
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
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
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
                onPressed: isLoading
                    ? null
                    : () {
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
              onSelected: isLoading
                  ? null
                  : (selected) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: widget.showAppBar
          ? AppBar(
              automaticallyImplyLeading: false,
              title: const Text('Tambah Kost'),
              backgroundColor: const Color(0xFFF8FAFC),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Daftarkan Kost Kamu',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Lengkapi informasi kost agar mudah ditemukan mahasiswa.',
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
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildFacilitiesSection(),

            const SizedBox(height: 24),
            _buildImagePickerSection(),

            const SizedBox(height: 28),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: isLoading ? null : _submitKost,
                icon: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(isLoading ? 'Menyimpan...' : 'Simpan Kost'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}