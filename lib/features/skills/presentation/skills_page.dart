import 'package:flutter/material.dart';

import '../../../core/storage/session_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../data/skills_api.dart';
import '../data/skills_models.dart';

class SkillsPage extends StatefulWidget {
  const SkillsPage({super.key});

  @override
  State<SkillsPage> createState() => _SkillsPageState();
}

class _SkillsPageState extends State<SkillsPage> {
  final SkillsApi _api = SkillsApi();
  final SessionStorage _session = SessionStorage.instance;

  List<SkillCategory> _categories = [];
  List<int> _currentSkills = [];
  final Map<int, bool> _checked = {};

  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final token = _session.token;

    final results = await Future.wait([
      _api.getAllSkills(),
      if (token.isNotEmpty) _api.getUserSkills(token) else Future.value(<int>[]),
    ]);

    if (!mounted) return;

    final categories = results[0] as List<SkillCategory>;
    final current = results[1] as List<int>;

    _checked.clear();
    for (final id in current) {
      _checked[id] = true;
    }

    setState(() {
      _categories = categories;
      _currentSkills = current;
      _loading = false;
    });
  }

  void _toggle(int id) {
    if (id <= 0) return;
    setState(() => _checked[id] = !(_checked[id] ?? false));
  }

  List<int> get _selectedIds => _checked.entries
      .where((e) => e.value)
      .map((e) => e.key)
      .toList();

  Future<void> _save() async {
    final selected = _selectedIds;
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Debes seleccionar, al menos, una habilidad.'),
        ),
      );
      return;
    }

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
    try {
      if (_currentSkills.isEmpty) {
        final ok = await _api.createUserSkills(token, selected);
        if (!mounted) return;
        setState(() => _saving = false);
        if (!ok) {
          _showError('No se pudieron guardar las habilidades.');
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Habilidades guardadas.')),
        );
        Navigator.of(context).pop();
        return;
      }

      final toRemove =
          _currentSkills.toSet().difference(selected.toSet()).toList();
      final toAdd =
          selected.toSet().difference(_currentSkills.toSet()).toList();

      if (toRemove.isEmpty && toAdd.isEmpty) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hay cambios para enviar.')),
        );
        return;
      }

      final changes = <Map<String, String>>[
        for (final id in toRemove)
          {'id_tipo_categoria_servicio': '$id', 'accion': 'ELIMINAR'},
        for (final id in toAdd)
          {'id_tipo_categoria_servicio': '$id', 'accion': 'AGREGAR'},
      ];

      final ok = await _api.sendSkillsToReview(token, changes);
      if (!mounted) return;
      setState(() => _saving = false);
      if (!ok) {
        _showError('No se pudo actualizar las habilidades.');
        return;
      }
      await _showSuccessDialog();
    } on ArgumentError catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showError(e.message?.toString() ?? e.toString());
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showError('Ha ocurrido un error inesperado.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text(message)),
    );
  }

  Future<void> _showSuccessDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Actualización en curso,',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'DMSans', fontSize: 14),
              ),
              Text(
                'estamos revisando tu solicitud,',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'DMSans', fontSize: 14),
              ),
              Text(
                'pronto se verán reflejados en tu perfil.',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'DMSans', fontSize: 14),
              ),
              Text(
                '¡Gracias!',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'DMSans', fontSize: 14),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: 180,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                ),
                child: const Text('Aceptar'),
              ),
            ),
          ],
        );
      },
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
          'Habilidades',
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
          : _categories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'No se pudieron cargar las habilidades.',
                        style: TextStyle(fontFamily: 'DMSans'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(onPressed: _load, child: const Text('Reintentar')),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
                  children: [
                    for (final category in _categories) ...[
                      Text(
                        '${category.nombre}:',
                        style: const TextStyle(
                          fontFamily: 'DMSans',
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final item in category.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _toggle(item.id),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: _checked[item.id] ?? false,
                                      activeColor: AppColors.primary,
                                      onChanged: (_) => _toggle(item.id),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        item.nombre,
                                        style: const TextStyle(
                                          fontFamily: 'DMSans',
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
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
                                _currentSkills.isEmpty
                                    ? 'Guardar'
                                    : 'Actualizar',
                                style: const TextStyle(
                                  fontFamily: 'DMSans',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
