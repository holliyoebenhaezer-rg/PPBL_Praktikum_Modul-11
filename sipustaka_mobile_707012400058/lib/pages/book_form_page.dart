import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../models/book.dart';
import '../models/upload_file.dart';
import '../utils/helpers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/attachment_tile.dart';
import '../widgets/gradient_button.dart';

class BookFormPage extends StatefulWidget {
  final Book? book;

  const BookFormPage({super.key, this.book});

  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _penulisController;
  late final TextEditingController _penerbitController;
  late final TextEditingController _tahunController;
  late final TextEditingController _stokController;

  UploadFile? _newCover;
  bool _removeOldCover = false;

  bool get isEdit => widget.book != null;

  bool get _showOldCover =>
      isEdit && widget.book!.hasCover && !_removeOldCover && _newCover == null;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.book?.judul ?? '');
    _penulisController =
        TextEditingController(text: widget.book?.penulis ?? '');
    _penerbitController =
        TextEditingController(text: widget.book?.penerbit ?? '');
    _tahunController = TextEditingController(
      text: widget.book != null ? '${widget.book!.tahunTerbit}' : '2026',
    );
    _stokController = TextEditingController(
      text: widget.book != null ? '${widget.book!.stok}' : '5',
    );
  }

  @override
  void dispose() {
    _judulController.dispose();
    _penulisController.dispose();
    _penerbitController.dispose();
    _tahunController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final picked = await FilePicker.pickFile(type: FileType.any);
    if (picked == null) return;

    if (!isAllowedCover(picked.name)) {
      showMessage(
        'Format sampul buku harus berupa jpg, jpeg, atau png.',
        isError: true,
      );
      return;
    }

    final bytes = await picked.readAsBytes();
    if (bytes.length > maxCoverSize) {
      showMessage('Ukuran sampul buku maksimal 2 MB.', isError: true);
      return;
    }

    setState(() {
      _newCover = UploadFile(name: picked.name, bytes: bytes);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final tahun = int.tryParse(_tahunController.text.trim()) ?? 0;
    final stok = int.tryParse(_stokController.text.trim()) ?? -1;
    final bookCubit = context.read<BookCubit>();

    final bool success;
    if (isEdit) {
      success = await bookCubit.updateBook(
        widget.book!.id,
        judul: _judulController.text.trim(),
        penulis: _penulisController.text.trim(),
        penerbit: _penerbitController.text.trim(),
        tahunTerbit: tahun,
        stok: stok,
        cover: _newCover,
        removeCover: _removeOldCover && _newCover == null,
      );
    } else {
      success = await bookCubit.createBook(
        judul: _judulController.text.trim(),
        penulis: _penulisController.text.trim(),
        penerbit: _penerbitController.text.trim(),
        tahunTerbit: tahun,
        stok: stok,
        cover: _newCover,
      );
    }

    if (success && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Buku' : 'Tambah Buku Baru'),
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    AppTextField(
                      controller: _judulController,
                      label: 'Judul Buku',
                      icon: Icons.menu_book_rounded,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Judul buku wajib diisi';
                        }
                        if (v.length > 200) return 'Judul maksimal 200 karakter';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _penulisController,
                      label: 'Penulis',
                      icon: Icons.person_outline_rounded,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Penulis wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _penerbitController,
                      label: 'Penerbit',
                      icon: Icons.apartment_rounded,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Penerbit wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _tahunController,
                            label: 'Tahun Terbit',
                            icon: Icons.calendar_today_rounded,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Wajib diisi';
                              }
                              if (int.tryParse(v.trim()) == null) {
                                return 'Harus angka';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            controller: _stokController,
                            label: 'Stok',
                            icon: Icons.inventory_2_outlined,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Wajib diisi';
                              }
                              if (int.tryParse(v.trim()) == null) {
                                return 'Harus angka';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCoverCard(),
              const SizedBox(height: 24),
              BlocBuilder<BookCubit, BookState>(
                builder: (context, state) {
                  return GradientButton(
                    text: isEdit ? 'Simpan Perubahan' : 'Simpan Buku',
                    icon: isEdit ? Icons.save_rounded : Icons.check_rounded,
                    isLoading: state.isSaving,
                    onPressed: _save,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoverCard() {
    final hasCover = _newCover != null || _showOldCover;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.image_outlined, color: AppColors.primary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Sampul Buku (opsional)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_newCover != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                _newCover!.bytes,
                height: 190,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 10),
            AttachmentTile(
              fileName: _newCover!.name,
              subtitle: '${_newCover!.sizeText} • sampul baru',
              trailing: IconButton(
                tooltip: 'Batal pilih',
                icon: const Icon(Icons.close_rounded, color: AppColors.danger),
                onPressed: () => setState(() => _newCover = null),
              ),
            ),
          ] else if (_showOldCover) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                widget.book!.coverImageUrl,
                height: 190,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 10),
            AttachmentTile(
              fileName: widget.book!.coverName ?? 'cover.png',
              subtitle: 'Sampul saat ini di server',
              trailing: IconButton(
                tooltip: 'Hapus sampul',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                onPressed: () => setState(() => _removeOldCover = true),
              ),
            ),
          ],
          if (hasCover) const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickCover,
            icon: Icon(
              hasCover ? Icons.swap_horiz_rounded : Icons.cloud_upload_outlined,
            ),
            label: Text(hasCover ? 'Ganti Sampul' : 'Pilih Sampul Buku'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(
                color: AppColors.primary.withValues(alpha: 0.5),
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Format: JPG, JPEG, atau PNG • Ukuran maksimal 2 MB',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}
