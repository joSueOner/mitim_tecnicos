import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/workplace_api.dart';
import '../data/workplace_models.dart';

class AddCorregimientosPage extends StatefulWidget {
  const AddCorregimientosPage({super.key});

  @override
  State<AddCorregimientosPage> createState() => _AddCorregimientosPageState();
}

class _AddCorregimientosPageState extends State<AddCorregimientosPage> {
  final WorkplaceApi _api = WorkplaceApi();

  List<GeoArea> _provincias = [];
  List<GeoArea> _distritos = [];
  List<GeoArea> _corregimientos = [];

  GeoArea? _selectedProvincia;
  GeoArea? _selectedDistrito;
  final Map<int, GeoArea> _checked = {};

  bool _loadingProvincias = true;
  bool _loadingDistritos = false;
  bool _loadingCorregimientos = false;

  @override
  void initState() {
    super.initState();
    _loadProvincias();
  }

  Future<void> _loadProvincias() async {
    setState(() => _loadingProvincias = true);
    final list = await _api.getProvincias();
    if (!mounted) return;
    setState(() {
      _provincias = list;
      _loadingProvincias = false;
    });
  }

  Future<void> _onProvinciaChanged(GeoArea? value) async {
    setState(() {
      _selectedProvincia = value;
      _selectedDistrito = null;
      _distritos = [];
      _corregimientos = [];
      _checked.clear();
    });
    if (value == null) return;
    setState(() => _loadingDistritos = true);
    final list = await _api.getDistritos(value.id);
    if (!mounted) return;
    setState(() {
      _distritos = list;
      _loadingDistritos = false;
    });
  }

  Future<void> _onDistritoChanged(GeoArea? value) async {
    setState(() {
      _selectedDistrito = value;
      _corregimientos = [];
      _checked.clear();
    });
    if (value == null) return;
    setState(() => _loadingCorregimientos = true);
    final list = await _api.getCorregimientos(value.id);
    if (!mounted) return;
    setState(() {
      _corregimientos = [
        const GeoArea(id: 0, nombre: 'Todos'),
        ...list,
      ];
      _loadingCorregimientos = false;
    });
  }

  void _toggleCorregimiento(GeoArea item, bool? value) {
    final checked = value ?? false;
    setState(() {
      if (item.id == 0) {
        for (final c in _corregimientos) {
          if (c.id == 0) continue;
          if (checked) {
            _checked[c.id] = c;
          } else {
            _checked.remove(c.id);
          }
        }
        _corregimientos = _corregimientos
            .map((c) => c.copyWith(isSelected: checked))
            .toList();
      } else {
        if (checked) {
          _checked[item.id] = item;
        } else {
          _checked.remove(item.id);
        }
        _corregimientos = _corregimientos.map((c) {
          if (c.id == item.id) return c.copyWith(isSelected: checked);
          if (c.id == 0) return c.copyWith(isSelected: false);
          return c;
        }).toList();
      }
    });
  }

  void _confirm() {
    Navigator.of(context).pop(Map<int, GeoArea>.from(_checked));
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
          'Agrega nuevas zonas',
          style: TextStyle(
            fontFamily: 'DMSans',
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          _dropdownLabel('Selecciona la provincia'),
          const SizedBox(height: 6),
          _dropdown<GeoArea>(
            hint: 'Provincias',
            value: _selectedProvincia,
            items: _provincias,
            loading: _loadingProvincias,
            onChanged: _onProvinciaChanged,
          ),
          const SizedBox(height: 16),
          _dropdownLabel('Selecciona el distrito'),
          const SizedBox(height: 6),
          _dropdown<GeoArea>(
            hint: 'Distritos',
            value: _selectedDistrito,
            items: _distritos,
            loading: _loadingDistritos,
            onChanged: _onDistritoChanged,
          ),
          const SizedBox(height: 16),
          _dropdownLabel('Selecciona los corregimientos'),
          const SizedBox(height: 6),
          if (_loadingCorregimientos)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_corregimientos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Selecciona un distrito para ver corregimientos.',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  color: AppColors.textMuted,
                ),
              ),
            )
          else
            Card(
              elevation: 0,
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  for (final item in _corregimientos)
                    CheckboxListTile(
                      value: item.id == 0
                          ? item.isSelected
                          : _checked.containsKey(item.id),
                      onChanged: (value) => _toggleCorregimiento(item, value),
                      dense: true,
                      activeColor: AppColors.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        item.nombre,
                        style: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 13,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _checked.isEmpty ? null : _confirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: AppColors.segmentTrack,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Agregar seleccionados',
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

  Widget _dropdownLabel(String text) {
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

  Widget _dropdown<T extends GeoArea>({
    required String hint,
    required T? value,
    required List<T> items,
    required bool loading,
    required ValueChanged<T?> onChanged,
  }) {
    return Card(
      elevation: 0,
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: loading
            ? const SizedBox(
                height: 48,
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            : DropdownButtonHideUnderline(
                child: DropdownButton<T>(
                  isExpanded: true,
                  hint: Text(hint, style: const TextStyle(color: Colors.black54)),
                  value: items.contains(value) ? value : null,
                  items: items
                      .map(
                        (e) => DropdownMenuItem<T>(
                          value: e,
                          child: Text(
                            e.nombre,
                            style: const TextStyle(
                              fontFamily: 'DMSans',
                              fontSize: 13,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: onChanged,
                ),
              ),
      ),
    );
  }
}
