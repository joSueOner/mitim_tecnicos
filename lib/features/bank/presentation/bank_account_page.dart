import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/storage/session_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../data/bank_api.dart';
import '../data/bank_models.dart';

class BankAccountPage extends StatefulWidget {
  const BankAccountPage({super.key});

  @override
  State<BankAccountPage> createState() => _BankAccountPageState();
}

class _BankAccountPageState extends State<BankAccountPage> {
  final BankApi _api = BankApi();
  final SessionStorage _session = SessionStorage.instance;

  final _titularController = TextEditingController();
  final _bancoController = TextEditingController();
  final _numeroController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _editing = false;
  bool _hasData = false;
  bool _cuentaAhorro = true;
  bool _cuentaCorriente = false;

  bool _errorTitular = false;
  bool _errorBanco = false;
  bool _errorNumero = false;

  bool get _fieldsEnabled => _editing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titularController.dispose();
    _bancoController.dispose();
    _numeroController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final token = _session.token;
    if (token.isEmpty) {
      setState(() {
        _loading = false;
        _editing = true;
      });
      return;
    }

    final info = await _api.getInfo(token);
    if (!mounted) return;

    if (info != null && info.hasData) {
      _titularController.text = info.titular;
      _bancoController.text = info.nombreBanco;
      _numeroController.text = info.numeroCuenta;
      final isCorriente = info.tipoCuenta == 'Cuenta Corriente';
      if (info.idCuentaBancaria > 0) {
        await _session.setIdBank(info.idCuentaBancaria);
      }
      setState(() {
        _hasData = true;
        _editing = false;
        _cuentaCorriente = isCorriente;
        _cuentaAhorro = !isCorriente;
        _loading = false;
      });
    } else {
      setState(() {
        _hasData = false;
        _editing = true;
        _loading = false;
      });
    }
  }

  String get _tipoCuenta {
    if (_cuentaCorriente && !_cuentaAhorro) return 'Cuenta Corriente';
    if (_cuentaAhorro && !_cuentaCorriente) return 'Cuenta Ahorro';
    return '';
  }

  bool _validate() {
    setState(() {
      _errorTitular = _titularController.text.trim().isEmpty;
      _errorBanco = _bancoController.text.trim().isEmpty;
      _errorNumero = _numeroController.text.trim().isEmpty;
    });
    return !_errorTitular && !_errorBanco && !_errorNumero && _tipoCuenta.isNotEmpty;
  }

  Future<void> _onPrimaryAction() async {
    if (!_editing) {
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
    final request = BankUpsertRequest(
      titular: _titularController.text.trim(),
      nombreBanco: _bancoController.text.trim(),
      tipoCuenta: _tipoCuenta,
      numeroCuenta: _numeroController.text.trim(),
    );

    try {
      if (_hasData) {
        final ok = await _api.update(token, request);
        if (!mounted) return;
        setState(() => _saving = false);
        if (!ok) {
          _showError();
          return;
        }
      } else {
        final created = await _api.create(token, request);
        if (!mounted) return;
        setState(() => _saving = false);
        if (created == null) {
          _showError();
          return;
        }
        if (created.idCuentaBancaria > 0) {
          await _session.setIdBank(created.idCuentaBancaria);
        }
        _hasData = true;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Datos bancarios guardados.')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showError();
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Ha ocurrido un error inesperado, intente nuevamente'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF7F7F7),
        foregroundColor: AppColors.textDark,
        title: const Text(
          'Información bancaria',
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
                  _label('Titular de la cuenta'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _titularController,
                    enabled: _fieldsEnabled,
                    decoration: _decoration(),
                    style: const TextStyle(fontFamily: 'DMSans'),
                  ),
                  if (_errorTitular) _errorText(),
                  const SizedBox(height: 20),
                  _label('Nombre del banco'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _bancoController,
                    enabled: _fieldsEnabled,
                    decoration: _decoration(),
                    style: const TextStyle(fontFamily: 'DMSans'),
                  ),
                  if (_errorBanco) _errorText(),
                  const SizedBox(height: 20),
                  _label('Tipo de cuenta'),
                  const SizedBox(height: 10),
                  _accountTypeBox(),
                  const SizedBox(height: 20),
                  _label('Número de cuenta'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _numeroController,
                    enabled: _fieldsEnabled,
                    keyboardType: TextInputType.number,
                    maxLength: 20,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _decoration(),
                    style: const TextStyle(fontFamily: 'DMSans'),
                  ),
                  if (_errorNumero) _errorText(),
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
                              _editing ? 'Guardar cambios' : 'Editar',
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

  Widget _accountTypeBox() {
    return Material(
      color: AppColors.white,
      elevation: 1,
      shadowColor: Colors.grey.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(10),
      child: Column(
        children: [
          CheckboxListTile(
            value: _cuentaAhorro,
            onChanged: _fieldsEnabled
                ? (value) {
                    setState(() {
                      _cuentaAhorro = value ?? false;
                      if (_cuentaAhorro) _cuentaCorriente = false;
                    });
                  }
                : null,
            activeColor: AppColors.primary,
            title: const Text(
              'Cuenta de ahorros',
              style: TextStyle(fontFamily: 'DMSans', fontSize: 14),
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const Divider(height: 1),
          CheckboxListTile(
            value: _cuentaCorriente,
            onChanged: _fieldsEnabled
                ? (value) {
                    setState(() {
                      _cuentaCorriente = value ?? false;
                      if (_cuentaCorriente) _cuentaAhorro = false;
                    });
                  }
                : null,
            activeColor: AppColors.primary,
            title: const Text(
              'Cuenta corriente',
              style: TextStyle(fontFamily: 'DMSans', fontSize: 14),
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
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
        const Text(
          ' *',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _errorText() {
    return const Padding(
      padding: EdgeInsets.only(top: 4),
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

  InputDecoration _decoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.white),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.primary),
        borderRadius: BorderRadius.circular(12),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.white),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
