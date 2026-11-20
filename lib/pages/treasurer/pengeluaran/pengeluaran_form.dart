import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:wargaja/theme/app_colors.dart';
import 'package:wargaja/pages/treasurer/pemasukan/widgets/proof_area.dart'
    as pemasukan_widgets;
import 'package:wargaja/pages/treasurer/pemasukan/widgets/camera_capture.dart'
    as pemasukan_camera;
import 'package:wargaja/pages/treasurer/pengeluaran/widgets/pengeluaran_header.dart';
import 'package:wargaja/pages/treasurer/pengeluaran/widgets/form_fields_card.dart';
import 'package:wargaja/pages/treasurer/pengeluaran/widgets/notes_card.dart';
import 'package:wargaja/pages/treasurer/pengeluaran/widgets/submit_button.dart';

enum ProofMode { photo, manual }

class PengeluaranForm extends StatefulWidget {
  const PengeluaranForm({super.key});

  @override
  State<PengeluaranForm> createState() => _PengeluaranFormState();
}

class _PengeluaranFormState extends State<PengeluaranForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String? _category;
  DateTime? _pickedDate;
  ProofMode _proofMode = ProofMode.photo;
  final ImagePicker _picker = ImagePicker();

  Uint8List? _pickedBytes;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) setState(() => _pickedDate = picked);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        if (mounted) _showAppSnack('Ukuran file maksimal 5MB');
        return;
      }
      setState(() {
        _pickedBytes = bytes;
      });
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) _showAppSnack('Gagal memilih gambar: $e');
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_proofMode == ProofMode.photo && _pickedBytes == null) {
      _showAppSnack('Unggah bukti pengeluaran terlebih dahulu');
      return;
    }
    _showAppSnack('Catatan pengeluaran disimpan');
    Navigator.of(context).pop();
  }

  Widget _buildProofArea() {
    return pemasukan_widgets.ProofArea(
      isPhotoMode: _proofMode == ProofMode.photo,
      pickedBytes: _pickedBytes,
      onPickGallery: () => _pickImage(ImageSource.gallery),
      onPickCamera: _openCameraCapture,
      onClearImage: () => setState(() => _pickedBytes = null),
    );
  }

  Future<void> _openCameraCapture() async {
    try {
      final bytes = await Navigator.of(context).push<Uint8List?>(
        MaterialPageRoute(
          builder: (ctx) => const pemasukan_camera.CameraCapturePage(),
        ),
      );
      if (bytes != null) {
        if (bytes.length > 5 * 1024 * 1024) {
          _showAppSnack('Ukuran file maksimal 5MB');
          return;
        }
        setState(() {
          _pickedBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint('Camera capture error: $e');
      if (mounted) _showAppSnack('Gagal membuka kamera');
    }
  }

  void _showAppSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PengeluaranHeader(),
          FormFieldsCard(
            category: _category,
            onCategoryChanged: (v) => setState(() => _category = v),
            amountCtrl: _amountCtrl,
            pickedDate: _pickedDate,
            onPickDate: _pickDate,
          ),

          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Bukti Transaksi',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              RadioListTile<ProofMode>(
                title: const Text('Transfer (Foto Struk)'),
                value: ProofMode.photo,
                groupValue: _proofMode,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _proofMode = v!),
              ),
              RadioListTile<ProofMode>(
                title: const Text('Tunai (Uang Asli)'),
                value: ProofMode.manual,
                groupValue: _proofMode,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _proofMode = v!),
              ),
              const SizedBox(height: 8),
              _buildProofArea(),
            ],
          ),

          const SizedBox(height: 12),
          NotesCard(notesCtrl: _notesCtrl),
          const SizedBox(height: 16),
          SubmitButton(onPressed: _submit),
        ],
      ),
    );
  }
}
