import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'mock/earnings_services.dart';
import 'widgets/earnings_service_card.dart';

class GananciasPage extends StatefulWidget {
  const GananciasPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<GananciasPage> createState() => _GananciasPageState();
}

class _GananciasPageState extends State<GananciasPage> {
  DateTimeRange _date = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  );

  String get _dateRangeLabel =>
      '${_date.start.day}/${_date.start.month}/${_date.start.year} - '
      '${_date.end.day}/${_date.end.month}/${_date.end.year}';

  Future<void> _pickDateRange() async {
    final newDate = await showDateRangePicker(
      context: context,
      locale: const Locale('es', 'ES'),
      helpText: 'Selecciona el rango de fechas',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      saveText: 'Guardar',
      fieldStartHintText: 'Fecha de inicio',
      fieldEndHintText: 'Fecha de fin',
      fieldStartLabelText: 'Fecha de inicio',
      fieldEndLabelText: 'Fecha de fin',
      errorFormatText: 'Formato de fecha inválido',
      errorInvalidText: 'Fecha inválida',
      errorInvalidRangeText: 'Rango de fecha inválido',
      initialDateRange: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (newDate == null || !mounted) return;
    setState(() => _date = newDate);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Historial de ganancias',
                    style: AppTextStyles.sectionTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Text(
                'Fecha a consultar',
                style: AppTextStyles.cardLabel.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 8),
              _DateRangeField(
                label: _dateRangeLabel,
                onTap: _pickDateRange,
              ),
              const SizedBox(height: 24),
              const Text(
                'Servicios realizados',
                style: AppTextStyles.cardLabel,
              ),
              const SizedBox(height: 12),
              if (earningsServices.isEmpty)
                Text(
                  'No se encontraron servicios realizados para estas fechas',
                  style: AppTextStyles.meta.copyWith(
                    color: AppColors.segmentIdleText,
                  ),
                )
              else
                ...[
                  for (var i = 0; i < earningsServices.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    EarningsServiceCard(service: earningsServices[i]),
                  ],
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DateRangeField extends StatelessWidget {
  const _DateRangeField({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.fieldBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.place.copyWith(
                      color: AppColors.segmentIdleText,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.primary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
