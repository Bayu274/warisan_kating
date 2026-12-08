import 'package:flutter/material.dart';

/// Search field. Border, fill and fonts come from the sketchbook theme.
class SearchBarWidget extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  const SearchBarWidget({super.key, this.onChanged, this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari nama atau deskripsi barang',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller == null
            ? null
            : ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller!,
                builder: (context, value, child) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          controller!.clear();
                          onChanged?.call('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}
