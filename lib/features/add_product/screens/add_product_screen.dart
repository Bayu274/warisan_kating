import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:warisan_kating/core/constants/app_constants.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/image_picker_service.dart';
import 'package:warisan_kating/services/item_service.dart';
import 'package:warisan_kating/shared/models/item_model.dart';
import 'package:warisan_kating/shared/widgets/auth_guard_view.dart';

const _uuid = Uuid();

/// Conditions the seller can pick from.
const List<String> _conditions = [
  'Baru',
  'Bekas - Layak',
  'Bekas - Perlu Perbaikan',
];

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Stream<List<String>> _categoriesStream;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();

  String _condition = _conditions.first;
  String _listingType = AppConstants.listingTypes.first;
  File? _imageFile;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _categoriesStream = context.read<ItemService>().categoriesStream();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<_ImageSourceChoice>(
      context: context,
      builder: (_) => const _ImageSourceSheet(),
    );
    if (source == null || !mounted) return;

    final service = context.read<ImagePickerService>();
    File? file;
    try {
      file = switch (source) {
        _ImageSourceChoice.camera => await service.pickFromCamera(),
        _ImageSourceChoice.gallery => await service.pickFromGallery(),
      };
    } on PlatformException catch (e) {
      if (!mounted) return;
      final label = source == _ImageSourceChoice.camera ? 'kamera' : 'galeri';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak bisa membuka $label: ${e.message ?? e.code}')),
      );
      return;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses foto: $e')),
      );
      return;
    }
    if (!mounted) return;

    if (file != null) {
      setState(() => _imageFile = file);

      final size = await file.length();
      if (!mounted) return;
      final kb = (size / 1024).toStringAsFixed(1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Foto dikompresi ke $kb KB'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _submit(String userId) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      final parsedPrice = _listingType == 'Jual'
          ? (double.tryParse(_priceCtrl.text.trim()) ?? 0)
          : 0.0;

      final item = Item(
        id: _uuid.v4(),
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: parsedPrice,
        condition: _condition,
        category: _categoryCtrl.text.trim(),
        listingType: _listingType,
        imageUrl: '',
        sellerId: userId,
        timestamp: DateTime.now(),
      );

      final itemService = context.read<ItemService>();
      if (item.category.isNotEmpty) {
        await itemService.addCategory(item.category);
      }
      await itemService.addItem(item, imageFile: _imageFile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barang berhasil ditambahkan!')),
      );

      _formKey.currentState!.reset();
      _titleCtrl.clear();
      _descCtrl.clear();
      _priceCtrl.clear();
      _categoryCtrl.clear();
      setState(() {
        _imageFile = null;
        _condition = _conditions.first;
        _listingType = AppConstants.listingTypes.first;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e is TimeoutException
          ? 'Unggah melebihi batas waktu. Pastikan Firestore aktif & internet stabil.'
          : e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $msg')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUserId;

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Barang')),
      body: userId == null
          ? const AuthGuardView(
              title: 'Masuk untuk unggah barang',
              subtitle:
                  'Login dulu agar pembeli tahu siapa pemilik barang dan bisa menghubungimu.',
              icon: Icons.add_a_photo_outlined,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ImagePreview(file: _imageFile, onTap: _pickImage),
                    const SizedBox(height: 18),

                    // --- listing type selector (Jual / Barter / Gratis / Pinjam) ---
                    Text(
                      'Jenis Penawaran',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: AppConstants.listingTypes.map((type) {
                        final selected = type == _listingType;
                        return ChoiceChip(
                          label: Text(type),
                          selected: selected,
                          onSelected: (_) => setState(() {
                            _listingType = type;
                            if (type != 'Jual') _priceCtrl.clear();
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul',
                                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Judul wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                                      ),
                      maxLines: 3,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Deskripsi wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    StreamBuilder<List<String>>(
                      stream: _categoriesStream,
                      builder: (context, snapshot) {
                        final categories = <String>{
                          ...AppConstants.defaultCategories,
                          ...?snapshot.data,
                        }.toList()
                          ..sort(
                            (a, b) =>
                                a.toLowerCase().compareTo(b.toLowerCase()),
                          );
                        return TextFormField(
                          controller: _categoryCtrl,
                          decoration: InputDecoration(
                            labelText: 'Kategori',
                            hintText: 'Contoh: Buku, Elektronik, Pakaian',
                            helperText:
                                'Pilih kategori atau tulis kategori baru',
                            suffixIcon: categories.isEmpty
                                ? null
                                : PopupMenuButton<String>(
                                    tooltip: 'Pilih kategori tersimpan',
                                    icon: const Icon(Icons.expand_more_rounded),
                                    onSelected: (value) =>
                                        _categoryCtrl.text = value,
                                    itemBuilder: (context) => categories
                                        .map(
                                          (category) => PopupMenuItem(
                                            value: category,
                                            child: Text(category),
                                          ),
                                        )
                                        .toList(),
                                  ),
                          ),
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Kategori wajib diisi'
                              : null,
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    if (_listingType == 'Jual') ...[
                      TextFormField(
                        controller: _priceCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Harga (Rp)',
                                            prefixText: 'Rp ',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (_listingType != 'Jual') return null;
                          final price = double.tryParse(v?.trim() ?? '');
                          if (price == null || price < 0) {
                            return 'Masukkan nominal harga yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],

                    DropdownButtonFormField<String>(
                      initialValue: _condition,
                      decoration: const InputDecoration(
                        labelText: 'Kondisi',
                                      ),
                      items: _conditions
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _condition = v);
                      },
                    ),
                    const SizedBox(height: 24),

                    FilledButton.icon(
                      onPressed: _submitting ? null : () => _submit(userId),
                      icon: _submitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload),
                      label: Text(
                        _submitting ? 'Mengunggah...' : 'Simpan Barang',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

enum _ImageSourceChoice { camera, gallery }

class _ImageSourceSheet extends StatelessWidget {
  const _ImageSourceSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Ambil Foto'),
              onTap: () => Navigator.pop(context, _ImageSourceChoice.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.pop(context, _ImageSourceChoice.gallery),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final File? file;
  final VoidCallback onTap;

  const _ImagePreview({required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 210,
        child: SketchBox(
          color: SketchPalette.paperShade,
          radius: 10,
          strokeWidth: 1.7,
          seed: 91,
          tape: SketchPalette.tapePink,
          padding: const EdgeInsets.all(6),
          child: file != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.file(
                    file!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_a_photo_outlined,
                      size: 46,
                      color: SketchPalette.inkSoft,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tempel foto di sini',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: SketchPalette.inkSoft,
                          ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
