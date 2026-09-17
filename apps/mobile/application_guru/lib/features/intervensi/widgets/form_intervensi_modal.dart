import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../intervensi_provider.dart';

class FormIntervensiModal extends ConsumerStatefulWidget {
  final String stageId;
  final String phase;

  const FormIntervensiModal({
    super.key,
    required this.stageId,
    required this.phase,
  });

  @override
  ConsumerState<FormIntervensiModal> createState() => _FormIntervensiModalState();
}

class _FormIntervensiModalState extends ConsumerState<FormIntervensiModal> {
  final _formKey = GlobalKey<FormState>();
  
  final _kondisiController = TextEditingController();
  final _upayaController = TextEditingController();
  final _perubahanController = TextEditingController();
  final _alasanController = TextEditingController();
  final _tagController = TextEditingController();
  
  final List<String> _tags = [];
  final List<String> _popularTags = [
    'Literasi', 'Numerasi', 'Pedagogi', 'Fasilitas', 'Karakter', 'Dukungan Orang Tua'
  ];

  void _addTag(String tag) {
    final trimmed = tag.trim();
    if (trimmed.isNotEmpty && !_tags.contains(trimmed)) {
      setState(() {
        _tags.add(trimmed);
      });
    }
    _tagController.clear();
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  @override
  void dispose() {
    _kondisiController.dispose();
    _upayaController.dispose();
    _perubahanController.dispose();
    _alasanController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tags.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal pilih 1 tag intervensi!')),
      );
      return;
    }

    final success = await ref.read(intervensiProvider.notifier).submitIntervensi(
      stageId: widget.stageId,
      phase: widget.phase,
      kondisiAwal: _kondisiController.text,
      upaya: _upayaController.text,
      perubahan: _perubahanController.text,
      alasan: _alasanController.text,
      tags: _tags,
    );

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan intervensi berhasil disimpan!')),
      );
    } else if (!success && mounted) {
      final errorMsg = ref.read(intervensiProvider).error ?? 'Gagal menyimpan laporan';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(intervensiProvider);
    final isSubmitting = state.isSubmitting;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: 24,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24, // adjust for keyboard
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Form Laporan Intervensi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
          Text(
            'Fase: ${widget.phase}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildField(
                      label: '1. Kondisi Awal / Diagnosa Asesmen',
                      controller: _kondisiController,
                      hint: 'Ceritakan kondisi awal siswa...',
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      label: '2. Upaya Intervensi yang Dilakukan',
                      controller: _upayaController,
                      hint: 'Jelaskan metode intervensi...',
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      label: '3. Perubahan Signifikan / Dampak Nyata',
                      controller: _perubahanController,
                      hint: 'Sebutkan perubahan positif...',
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      label: '4. Alasan Mengapa Praktik Ini Bermakna',
                      controller: _alasanController,
                      hint: 'Berikan opini Anda...',
                    ),
                    const SizedBox(height: 16),
                    _buildTagsSection(),
                    if (state.error != null) ...[
                       const SizedBox(height: 16),
                       Text(
                         state.error!,
                         style: const TextStyle(color: Colors.red, fontSize: 13),
                       )
                    ]
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: isSubmitting ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.birNavy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(isSubmitting ? 'Menyimpan...' : 'Kirim Laporan', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: 3,
          validator: (value) => value == null || value.trim().isEmpty ? 'Wajib diisi' : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.birNavy),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC), // Slate 50
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '5. Tag & Kata Kunci Intervensi *',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Ketik kata kunci lalu tekan Enter atau Koma. Anda juga bisa menyalin (paste) banyak tag sekaligus.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFFF8FAFC),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _tags.map((tag) => Chip(
                  label: Text(tag, style: const TextStyle(fontSize: 12)),
                  backgroundColor: const Color(0xFFE0F2FE),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => _removeTag(tag),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Colors.transparent)),
                )).toList(),
              ),
              TextField(
                controller: _tagController,
                decoration: const InputDecoration(
                  hintText: 'Tambah tag...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onSubmitted: (value) => _addTag(value),
                onChanged: (value) {
                  if (value.endsWith(',')) {
                    _addTag(value.substring(0, value.length - 1));
                  }
                },
              ),
            ],
          ),
        ),
        if (_tags.isEmpty)
           const Padding(
             padding: EdgeInsets.only(top: 4.0),
             child: Text('Minimal pilih 1 tag', style: TextStyle(color: Colors.red, fontSize: 12)),
           ),
        const SizedBox(height: 12),
        const Text('Tag Populer:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _popularTags.map((tag) {
            final isSelected = _tags.contains(tag);
            return InkWell(
              onTap: () {
                if (isSelected) {
                  _removeTag(tag);
                } else {
                  _addTag(tag);
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.birNavy : Colors.white,
                  border: Border.all(color: isSelected ? AppColors.birNavy : AppColors.border),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected ? Icons.check : Icons.add,
                      size: 14,
                      color: isSelected ? Colors.white : AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tag,
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected ? Colors.white : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
