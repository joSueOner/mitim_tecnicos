import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/storage/session_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../data/business_api.dart';
import '../data/business_models.dart';

/// Formulario de perfil de negocio (desde sidebar / onboarding).
class BusinessProfilePage extends StatefulWidget {
  const BusinessProfilePage({
    super.key,
    this.fromProfile = true,
  });

  /// `true` cuando se abre desde el menú (modo ver → editar → guardar).
  final bool fromProfile;

  @override
  State<BusinessProfilePage> createState() => _BusinessProfilePageState();
}

class _BusinessProfilePageState extends State<BusinessProfilePage> {
  static const int _maxPhotos = 4;

  final BusinessApi _api = BusinessApi();
  final SessionStorage _session = SessionStorage.instance;
  final ImagePicker _picker = ImagePicker();

  final _nameController = TextEditingController();
  final _yearsController = TextEditingController(text: '1');
  final _experienceController = TextEditingController();

  final List<String> _photoPaths = List.filled(_maxPhotos, '');

  bool _loading = true;
  bool _saving = false;
  bool _editing = false;
  bool _hasExisting = false;
  int _years = 1;

  bool _errorName = false;
  bool _errorYears = false;
  bool _errorExperience = false;

  bool get _fieldsEnabled => !widget.fromProfile || _editing;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _yearsController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final token = _session.token;
      if (token.isEmpty) {
        setState(() {
          _loading = false;
          _editing = true;
        });
        return;
      }

      final profile = await _api.getProfile(token);
      if (!mounted) return;

      if (profile != null && profile.idNegocio > 0) {
        await _session.setIdBusiness(profile.idNegocio);
        _applyProfile(profile);
        setState(() {
          _hasExisting = true;
          _editing = false;
          _loading = false;
        });
      } else {
        setState(() {
          _hasExisting = false;
          _editing = true;
          _loading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _editing = true;
      });
    }
  }

  void _applyProfile(BusinessProfile profile) {
    _nameController.text = profile.nombreNegocio;
    _experienceController.text = profile.descripcionExperiencia;
    _years = _parseYears(profile.experiencia);
    _yearsController.text = '$_years';

    for (var i = 0; i < _maxPhotos; i++) {
      _photoPaths[i] =
          i < profile.fotosTrabajo.length ? profile.fotosTrabajo[i].url : '';
    }
  }

  int _parseYears(String raw) {
    final digits = RegExp(r'\d+').firstMatch(raw)?.group(0);
    return int.tryParse(digits ?? '') ?? 1;
  }

  void _changeYears(int delta) {
    if (!_fieldsEnabled) return;
    setState(() {
      _years = (_years + delta).clamp(1, 60);
      _yearsController.text = '$_years';
    });
  }

  Future<void> _pickPhoto(int index) async {
    if (!_fieldsEnabled) {
      final path = _photoPaths[index];
      if (path.isNotEmpty) {
        _showPhotoPreview(path);
      }
      return;
    }

    final granted = await Permission.camera.request();
    if (!granted.isGranted && !granted.isLimited) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Se necesita permiso de cámara.'),
        ),
      );
      return;
    }

    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
      maxWidth: 1280,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final base64 = base64Encode(bytes);
    setState(() => _photoPaths[index] = base64);
  }

  void _showPhotoPreview(String path) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          child: InteractiveViewer(
            child: path.startsWith('http')
                ? Image.network(path, fit: BoxFit.contain)
                : Image.memory(_decodePhoto(path), fit: BoxFit.contain),
          ),
        );
      },
    );
  }

  Uint8List _decodePhoto(String value) {
    final clean = value.contains(',') ? value.split(',').last : value;
    return base64Decode(clean);
  }

  bool _validate() {
    final name = _nameController.text.trim();
    final exp = _experienceController.text.trim();
    setState(() {
      _errorName = name.isEmpty;
      _errorYears = _years < 1;
      _errorExperience = exp.isEmpty;
    });
    return !_errorName && !_errorYears && !_errorExperience;
  }

  List<String> _photosPayload() {
    return _photoPaths
        .where((path) => path.trim().isNotEmpty)
        .map((path) => path.trim())
        .toList();
  }

  Future<void> _onPrimaryAction() async {
    if (widget.fromProfile && !_editing) {
      setState(() => _editing = true);
      return;
    }

    if (!_validate() || _saving) return;

    final token = _session.token;
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Sesión no válida. Vuelve a iniciar sesión.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final request = BusinessUpsertRequest(
      nombreNegocio: _nameController.text.trim(),
      experiencia: '$_years',
      descripcionExperiencia: _experienceController.text.trim(),
      fotosTrabajo: _photosPayload(),
    );

    try {
      final result = _hasExisting || _session.idBusiness > 0
          ? await _api.update(request, token)
          : await _api.create(request, token);

      if (!mounted) return;
      setState(() => _saving = false);

      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text('Ha ocurrido un error inesperado, intente nuevamente'),
          ),
        );
        return;
      }

      if (result.idNegocio > 0) {
        await _session.setIdBusiness(result.idNegocio);
        _hasExisting = true;
      }
      if (result.token.isNotEmpty) {
        await _session.saveSession(
          token: result.token,
          idUser: _session.idUser,
          name: _session.name,
          email: _session.email,
          phone: _session.phone,
          uidFirebase: _session.uidFirebase,
          tokenFcm: _session.tokenFcm,
          imageUrl: _session.imageUrl,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil de negocio guardado.')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Ha ocurrido un error inesperado, intente nuevamente'),
        ),
      );
    }
  }

  String get _buttonLabel {
    if (!widget.fromProfile) return 'Guardar';
    if (!_editing) return 'Editar';
    return 'Guardar cambios';
  }

  @override
  Widget build(BuildContext context) {
    final imgSize = ((MediaQuery.sizeOf(context).width - 64) / 4) - 8;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF7F7F7),
        foregroundColor: AppColors.textDark,
        title: const Text(
          'Formulario de negocio',
          style: TextStyle(
            fontFamily: 'DMSans',
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(32, 8, 32, 40),
                children: [
                  _label('Nombre comercial / tu nombre', required: true),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _nameController,
                    enabled: _fieldsEnabled,
                    maxLength: 30,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(
                        RegExp(
                          r'(\u00a9|\u00ae|[\u2000-\u3300]|\ud83c[\ud000-\udfff]|\ud83d[\ud000-\udfff]|\ud83e[\ud000-\udfff])',
                        ),
                      ),
                    ],
                    decoration: _fieldDecoration(),
                    style: const TextStyle(fontFamily: 'DMSans'),
                  ),
                  if (_errorName) _errorText(),
                  const SizedBox(height: 12),
                  _label('Años de experiencia', required: true),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (_fieldsEnabled) _yearButton('-', () => _changeYears(-1)),
                      if (_fieldsEnabled) const SizedBox(width: 6),
                      SizedBox(
                        width: 56,
                        height: 40,
                        child: TextField(
                          controller: _yearsController,
                          readOnly: true,
                          textAlign: TextAlign.center,
                          decoration: _fieldDecoration(compact: true),
                          style: TextStyle(
                            fontFamily: 'DMSans',
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      if (_fieldsEnabled) const SizedBox(width: 6),
                      if (_fieldsEnabled) _yearButton('+', () => _changeYears(1)),
                    ],
                  ),
                  if (_errorYears) _errorText(),
                  const SizedBox(height: 16),
                  const Text(
                    'Describa su experiencia sobre los servicios',
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.textDark,
                    ),
                  ),
                  _label('que presta', required: true),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _experienceController,
                    enabled: _fieldsEnabled,
                    minLines: 4,
                    maxLines: null,
                    maxLength: 500,
                    decoration: _fieldDecoration(),
                    style: const TextStyle(fontFamily: 'DMSans'),
                  ),
                  if (_errorExperience) _errorText(),
                  const SizedBox(height: 16),
                  _label('Fotos de tus trabajos más recientes'),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < _maxPhotos; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          _photoSlot(i, imgSize),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _onPrimaryAction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              _buttonLabel,
                              style: const TextStyle(
                                fontFamily: 'DMSans',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'DMSans',
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textDark,
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
          ),
      ],
    );
  }

  Widget _errorText() {
    return const Padding(
      padding: EdgeInsets.only(top: 4, bottom: 4),
      child: Text(
        'Complete este campo',
        style: TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12,
          color: Color(0xFFFC6E5F),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({bool compact = false}) {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.white,
      counterText: compact ? '' : null,
      contentPadding: EdgeInsets.only(
        left: compact ? 8 : 12,
        right: 12,
        top: compact ? 8 : 14,
        bottom: compact ? 8 : 14,
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.white),
        borderRadius: BorderRadius.circular(8),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.primary),
        borderRadius: BorderRadius.circular(8),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.white),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _yearButton(String label, VoidCallback onTap) {
    return Material(
      color: const Color(0xFFF8F8F8),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 12,
                  color: Color(0xFF767676),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoSlot(int index, double size) {
    final path = _photoPaths[index];
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => _pickPhoto(index),
          borderRadius: BorderRadius.circular(18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: path.isEmpty
                ? const Icon(Icons.photo_camera_outlined, color: AppColors.textMuted)
                : path.startsWith('http')
                    ? Image.network(path, fit: BoxFit.cover)
                    : Image.memory(_decodePhoto(path), fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}
