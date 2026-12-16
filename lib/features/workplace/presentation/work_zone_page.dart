import 'package:flutter/material.dart';

import '../../../core/storage/session_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../data/workplace_api.dart';
import '../data/workplace_models.dart';
import 'add_corregimientos_page.dart';

/// Zona de trabajo: listado de corregimientos + agregar/guardar.
class WorkZonePage extends StatefulWidget {
  const WorkZonePage({super.key, this.fromProfile = true});

  final bool fromProfile;

  @override
  State<WorkZonePage> createState() => _WorkZonePageState();
}

class _WorkZonePageState extends State<WorkZonePage> {
  final WorkplaceApi _api = WorkplaceApi();
  final SessionStorage _session = SessionStorage.instance;

  final Map<int, GeoArea> _selected = {};
  bool _loading = true;
  bool _saving = false;
  bool _hasExisting = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    setState(() => _loading = true);
    final token = _session.token;
    if (token.isEmpty) {
      setState(() => _loading = false);
      return;
    }

    final info = await _api.getWorkZone(token);
    if (!mounted) return;

    if (info != null && info.hasData) {
      for (final item in info.corregimientos) {
        _selected[item.id] = item;
      }
      _hasExisting = true;
    }

    setState(() => _loading = false);
  }

  Future<void> _openAddCorregimientos() async {
    final result = await Navigator.of(context).push<Map<int, GeoArea>>(
      MaterialPageRoute(builder: (_) => const AddCorregimientosPage()),
    );
    if (result == null || !mounted) return;

    setState(() {
      result.forEach((id, area) {
        if (id > 0) _selected[id] = area;
      });
    });
  }

  Future<void> _save() async {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Seleccione corregimientos'),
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
    final list = _selected.values.toList();
    final ok = _hasExisting
        ? await _api.updateWorkZone(token: token, corregimientos: list)
        : await _api.createWorkZone(token: token, corregimientos: list);

    if (!mounted) return;
    setState(() => _saving = false);

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            _hasExisting
                ? 'No se pudo actualizar la zona. Verifica que el perfil de negocio y personal estén completos.'
                : 'Error al guardar corregimientos',
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Zona de trabajo guardada.')),
    );
    if (widget.fromProfile) {
      Navigator.of(context).pop();
    }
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
          'Zona de trabajo',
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
          : ListView(
              padding: const EdgeInsets.fromLTRB(32, 8, 32, 40),
              children: [
                Text(
                  'Establece tu zona de trabajo',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'DMSans',
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Solo recibirás ofertas dentro de las zonas seleccionadas.',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'DMSans',
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 20),
                for (final area in _selected.values) _chip(area),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _openAddCorregimientos,
                  child: const Row(
                    children: [
                      Icon(Icons.add_circle_outline, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'Agregar corregimientos',
                        style: TextStyle(
                          fontFamily: 'DMSans',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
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
                        : const Text(
                            'Guardar cambios',
                            style: TextStyle(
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

  Widget _chip(GeoArea area) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              area.nombre,
              style: const TextStyle(
                fontFamily: 'DMSans',
                fontSize: 13,
                color: AppColors.textDark,
              ),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _selected.remove(area.id)),
            child: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
