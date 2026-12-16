import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/storage/session_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/presentation/add_phone_page.dart';
import '../../auth/services/auth_session.dart';
import '../../auth/services/google_auth_service.dart';
import '../data/personal_api.dart';
import '../data/personal_models.dart';
import '../data/sex_dictionary.dart';
import 'widgets/birth_date_picker.dart';

class PersonalProfilePage extends StatefulWidget {
  const PersonalProfilePage({super.key});

  @override
  State<PersonalProfilePage> createState() => _PersonalProfilePageState();
}

class _PersonalProfilePageState extends State<PersonalProfilePage> {
  final PersonalApi _api = PersonalApi();
  final SessionStorage _session = SessionStorage.instance;
  final GoogleAuthService _google = GoogleAuthService();
  final ImagePicker _picker = ImagePicker();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _cedulaController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _editing = false;
  bool _linkingEmail = false;

  /// Si ya vienen del backend, en V2 quedan bloqueados (solo lectura).
  bool _lockedPhone = false;
  bool _lockedEmail = false;
  bool _lockedCedula = false;

  String _imagePerfilUrl = '';
  String _cedulaFrontUrl = '';
  String _cedulaBackUrl = '';
  String _newPerfilBase64 = '';
  String _newCedulaFrontBase64 = '';
  String _newCedulaBackBase64 = '';
  File? _localPerfilFile;

  DateTime? _birthdate;
  String _sexShort = '';

  bool _errorName = false;
  bool _errorPhone = false;
  bool _errorEmail = false;
  bool _errorCedula = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cedulaController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final id = _session.idUser;
    PersonalProfile? profile;
    if (id > 0) {
      profile = await _api.getProfile(id);
    }

    if (!mounted) return;

    if (profile != null) {
      _applyProfile(profile);
      await AuthSession.instance.refreshProfilePreview(
        name: profile.nombreUsuario,
        email: profile.correoUsuario,
        phone: profile.numeroTelefonico,
        imageUrl: profile.imagePerfil,
        uidFirebase: profile.uidFirebase,
        cedula: profile.numeroDocumento,
        cedulaFront: profile.imageCedulaFront,
        cedulaBack: profile.imageCedulaBack,
        fechaNacimiento: profile.fechaNacimiento?.toIso8601String() ?? '',
        sexo: profile.sexo,
      );
    } else {
      _nameController.text = _session.name;
      _phoneController.text = _session.phone;
      _emailController.text = _session.email;
      _cedulaController.text = _session.cedula;
      _imagePerfilUrl = _session.imageUrl;
      _cedulaFrontUrl = _session.cedulaFront;
      _cedulaBackUrl = _session.cedulaBack;
      _birthdate = DateTime.tryParse(_session.fechaNacimiento);
      _sexShort = SexDictionary.shortLabel(
        SexDictionary.fromBackend(_session.sexo),
      );
      if (_sexShort == 'NA' && _session.sexo.isEmpty) _sexShort = '';
      _lockedPhone = _session.phone.trim().isNotEmpty;
      _lockedEmail = _session.email.trim().isNotEmpty;
      _lockedCedula = _session.cedula.trim().isNotEmpty;
    }

    setState(() {
      _loading = false;
      _editing = false;
    });
  }

  void _applyProfile(PersonalProfile profile) {
    _nameController.text = profile.nombreUsuario;
    _phoneController.text = profile.numeroTelefonico;
    _emailController.text = profile.correoUsuario;
    _cedulaController.text = profile.numeroDocumento;
    _imagePerfilUrl = profile.imagePerfil;
    _cedulaFrontUrl = profile.imageCedulaFront;
    _cedulaBackUrl = profile.imageCedulaBack;
    _birthdate = profile.fechaNacimiento;
    final sex = SexDictionary.fromBackend(profile.sexo);
    _sexShort = sex == Sex.no_asignado && profile.sexo.isEmpty
        ? ''
        : SexDictionary.shortLabel(sex);
    _lockedPhone = profile.numeroTelefonico.trim().isNotEmpty;
    _lockedEmail = profile.correoUsuario.trim().isNotEmpty;
    _lockedCedula = profile.numeroDocumento.trim().isNotEmpty;
    _newPerfilBase64 = '';
    _newCedulaFrontBase64 = '';
    _newCedulaBackBase64 = '';
    _localPerfilFile = null;
  }

  Future<void> _pickPerfil() async {
    if (!_editing) return;
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxHeight: 720,
      maxWidth: 720,
      imageQuality: 70,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _localPerfilFile = File(file.path);
      _newPerfilBase64 = base64Encode(bytes);
    });
  }

  Future<void> _pickCedula(int side) async {
    // V2: solo captura con isEnable (modo edición); sin edición no hace nada.
    if (!_editing) return;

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
    final encoded = base64Encode(bytes);
    setState(() {
      if (side == 1) {
        _newCedulaFrontBase64 = encoded;
      } else {
        _newCedulaBackBase64 = encoded;
      }
    });
  }

  Uint8List _decode(String value) {
    var data = value;
    if (data.contains(',')) data = data.split(',').last;
    return base64Decode(data);
  }

  Future<void> _linkGoogleEmail() async {
    if (_linkingEmail) return;
    setState(() => _linkingEmail = true);
    final result = await _google.signIn();
    if (!mounted) return;

    if (result == null) {
      setState(() => _linkingEmail = false);
      return;
    }

    final ok = await _api.createFirebaseUid(
      token: _session.token,
      uidFirebase: result.user.uid,
    );
    if (!mounted) return;
    setState(() => _linkingEmail = false);

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Este correo pertenece a otro perfil'),
        ),
      );
      return;
    }

    final email = result.user.email ?? '';
    setState(() {
      _emailController.text = email;
      _lockedEmail = email.isNotEmpty;
      _errorEmail = false;
    });
    await AuthSession.instance.refreshProfilePreview(
      email: email,
      uidFirebase: result.user.uid,
    );
  }

  bool _validateName(String name) =>
      RegExp(r'^[a-zA-ZÀ-ÿ\s]{2,50}$').hasMatch(name);

  bool _validatePhone(String phone) =>
      RegExp(r'^\+\d{1,3}\d{7,12}$').hasMatch(phone);

  bool _validateEmail(String email) =>
      RegExp(r'^[a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,6}$')
          .hasMatch(email);

  bool _validateCedula(String cedula) =>
      RegExp(r'^\d{1,2}-\d{1,3}-\d{3,5}$').hasMatch(cedula);

  bool _validate() {
    var ok = true;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final cedula = _cedulaController.text.trim();

    setState(() {
      _errorName = !_validateName(name);
      _errorPhone = !_validatePhone(phone);
      _errorEmail = !_validateEmail(email);
      // V2: solo valida cédula si aún no tenía documento.
      _errorCedula = !_lockedCedula && !_validateCedula(cedula);
      if (_errorName || _errorPhone || _errorEmail || _errorCedula) ok = false;
    });
    return ok;
  }

  Future<void> _onPrimary() async {
    if (!_editing) {
      setState(() => _editing = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Ahora ya puedes editar tu perfil'),
        ),
      );
      return;
    }

    if (!_validate()) {
      setState(() => _editing = true);
      return;
    }

    setState(() => _saving = true);

    final docs = <String>[];
    // Mismo orden que V2: reverso luego frontal si ambos vienen nuevos.
    if (_newCedulaBackBase64.isNotEmpty) docs.add(_newCedulaBackBase64);
    if (_newCedulaFrontBase64.isNotEmpty) docs.add(_newCedulaFrontBase64);

    final sexBackend = _sexShort.isNotEmpty
        ? SexDictionary.toBackend(SexDictionary.fromShort(_sexShort))
        : '';

    final request = PersonalUpdateRequest(
      nombreUsuario: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      correoUsuario: _emailController.text.trim(),
      numeroDocumento: _cedulaController.text.trim(),
      fotoDocumento: docs.isEmpty ? null : docs,
      fotoFacial: _newPerfilBase64.isEmpty ? null : [_newPerfilBase64],
      fechaNacimiento: _birthdate,
      sexo: sexBackend.isEmpty ? null : sexBackend,
    );

    final ok = await _api.updateProfile(request, _session.token);
    if (!mounted) return;

    if (!ok) {
      setState(() {
        _saving = false;
        _editing = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('No se pudo actualizar tu perfil'),
        ),
      );
      return;
    }

    await _load();
    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('Se actualizó todo correctamente'),
      ),
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _onWillPop() async {
    if (!_editing) return true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '¿Estás seguro que',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
              const Text(
                'deseas salir?',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Los cambios se perderán.',
                style: TextStyle(fontFamily: 'DMSans', fontSize: 13),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => Navigator.of(dialogContext).pop(true),
                    child: const Text(
                      'Sí, Salir',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFCB2D2D),
                        fontFamily: 'DMSans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    height: 30,
                    width: 90,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('No', style: TextStyle(fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_editing,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final leave = await _onWillPop();
        if (leave && mounted) navigator.pop();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: const Color(0xFFF7F7F7),
          foregroundColor: AppColors.textDark,
          title: const Text(
            'Perfil personal',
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
                    _avatar(),
                    const SizedBox(height: 16),
                    _label('Nombre completo'),
                    const SizedBox(height: 8),
                    _nameBlock(),
                    if (_errorName) _errorText('Ingresa un nombre valido'),
                    const SizedBox(height: 8),
                    _label('Número de teléfono'),
                    const SizedBox(height: 8),
                    _phoneBlock(),
                    if (_errorPhone) _errorText('Ingresa tu telefono'),
                    const SizedBox(height: 16),
                    _label('Correo electrónico'),
                    const SizedBox(height: 8),
                    _emailBlock(),
                    if (_errorEmail) _errorText('Ingresa tu email'),
                    const SizedBox(height: 20),
                    _label('Cédula o carnét de residencia'),
                    const SizedBox(height: 10),
                    _cedulaBlock(),
                    if (_errorCedula)
                      _errorText('Ingresa un número de documento valido'),
                    const SizedBox(height: 20),
                    _label('Fecha de nacimiento y género'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: BirthDatePicker(
                            enabled: _editing,
                            initialDate: _birthdate,
                            minimumDate: DateTime(1900, 1, 1),
                            onChanged: (value) {
                              setState(() => _birthdate = value);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: _sexDropdown(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Foto de cédula o carné de residencia vigente',
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Text(
                      '(ambos lados)',
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        _cedulaTile(1),
                        const SizedBox(width: 20),
                        _cedulaTile(2),
                      ],
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _onPrimary,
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
                                _editing ? 'Guardar Cambios' : 'Editar',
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
      ),
    );
  }

  Widget _avatar() {
    ImageProvider provider;
    if (_localPerfilFile != null) {
      provider = FileImage(_localPerfilFile!);
    } else if (_imagePerfilUrl.isNotEmpty) {
      provider = NetworkImage(_imagePerfilUrl);
    } else {
      provider = const AssetImage('assets/images/sidebar/user.png');
    }

    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.avatarBackground,
            backgroundImage: provider,
          ),
          if (_editing)
            Positioned(
              bottom: 0,
              right: 0,
              child: Material(
                color: AppColors.primary,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _pickPerfil,
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.add, size: 18, color: AppColors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'DMSans',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _errorText(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        message,
        style: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12,
          color: Color(0xFFFC6E5F),
        ),
      ),
    );
  }

  InputDecoration _decoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _readOnlyField(String value) {
    return InputDecorator(
      decoration: _decoration(),
      child: Text(
        value.isEmpty ? '—' : value,
        style: const TextStyle(
          fontFamily: 'DMSans',
          color: AppColors.textDark,
          fontSize: 14,
        ),
      ),
    );
  }

  /// Como CustomTextField V2: siempre TextField; `enabled` solo en edición.
  Widget _nameBlock() {
    return TextField(
      controller: _nameController,
      enabled: _editing,
      style: const TextStyle(
        fontFamily: 'DMSans',
        color: AppColors.textDark,
        fontSize: 14,
      ),
      textCapitalization: TextCapitalization.words,
      decoration: _decoration(hint: _nameController.text),
      onChanged: (_) {
        if (_errorName) setState(() => _errorName = false);
      },
    );
  }

  Future<void> _addPhoneViaOtp() async {
    final phone = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const AddPhonePage(fromProfile: true),
      ),
    );
    if (!mounted || phone == null || phone.isEmpty) return;
    setState(() {
      _phoneController.text = phone;
      _lockedPhone = true;
      _errorPhone = false;
    });
    await AuthSession.instance.refreshProfilePreview(phone: phone);
  }

  Widget _phoneBlock() {
    if (_lockedPhone) {
      return _readOnlyField(_phoneController.text);
    }
    if (!_editing) {
      return _readOnlyField('Agregar número de teléfono');
    }
    return _addActionButton(
      label: 'Agregar número de teléfono',
      onPressed: _addPhoneViaOtp,
    );
  }

  Widget _emailBlock() {
    if (_lockedEmail) {
      return _readOnlyField(_emailController.text);
    }
    if (!_editing) {
      return _readOnlyField('Agregar correo electrónico');
    }
    return _addActionButton(
      label: 'Agregar correo electrónico',
      onPressed: _linkingEmail ? null : _linkGoogleEmail,
      leading: Image.asset(
        'assets/images/icons/google.png',
        width: 20,
        height: 20,
      ),
      loading: _linkingEmail,
    );
  }

  Widget _cedulaBlock() {
    // V2: si ya hay cédula → solo lectura; si no → TextField habilitado en edición.
    if (_lockedCedula) {
      return _readOnlyField(_cedulaController.text);
    }
    return TextField(
      controller: _cedulaController,
      enabled: _editing,
      style: const TextStyle(
        fontFamily: 'DMSans',
        color: AppColors.textDark,
        fontSize: 14,
      ),
      decoration: _decoration(
        hint: _cedulaController.text.isEmpty
            ? 'Ingrese su número de cédula'
            : _cedulaController.text,
      ),
      onChanged: (_) {
        if (_errorCedula) setState(() => _errorCedula = false);
      },
    );
  }

  Widget _addActionButton({
    required String label,
    required VoidCallback? onPressed,
    Widget? leading,
    bool loading = false,
  }) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.textDark,
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : Row(
                children: [
                  if (leading != null) ...[
                    leading,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(fontFamily: 'DMSans'),
                    ),
                  ),
                  Image.asset(
                    'assets/images/icons/next_dark.png',
                    width: 16,
                    height: 16,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _sexDropdown() {
    final items = SexDictionary.getAllLabels(
      exclude: [Sex.desconocido, Sex.no_asignado, Sex.otro],
    );
    final value = items.contains(_sexShort) ? _sexShort : null;

    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(
            _sexShort.isNotEmpty ? _sexShort : 'Selecciona tu género',
            style: const TextStyle(
              fontFamily: 'DMSans',
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
          icon: const Icon(Icons.keyboard_arrow_down),
          dropdownColor: AppColors.white,
          items: !_editing
              ? null
              : items
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 14,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  )
                  .toList(),
          onChanged: !_editing
              ? null
              : (selected) {
                  if (selected == null) return;
                  setState(() => _sexShort = selected);
                },
          disabledHint: Text(
            _sexShort.isNotEmpty ? _sexShort : 'Selecciona tu género',
            style: const TextStyle(
              fontFamily: 'DMSans',
              fontSize: 14,
              color: AppColors.textDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cedulaTile(int side) {
    final local =
        side == 1 ? _newCedulaFrontBase64 : _newCedulaBackBase64;
    final url = side == 1 ? _cedulaFrontUrl : _cedulaBackUrl;

    Widget child;
    if (local.isNotEmpty) {
      child = Image.memory(_decode(local), fit: BoxFit.cover);
    } else if (url.isNotEmpty) {
      child = Image.network(url, fit: BoxFit.cover);
    } else {
      child = const Icon(
        Icons.photo_camera_outlined,
        color: AppColors.textMuted,
      );
    }

    return SizedBox(
      width: 82,
      height: 82,
      child: Material(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _pickCedula(side),
          borderRadius: BorderRadius.circular(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: child,
          ),
        ),
      ),
    );
  }
}
