import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'mock/agenda_services.dart';
import 'widgets/agenda_segment_bar.dart';
import 'widgets/agenda_service_card.dart';

class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  AgendaSegment _segment = AgendaSegment.generales;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime(2026, 11, 23);
  DateTime _selectedDay = DateTime(2026, 11, 23);
  bool _localeReady = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('es_ES').then((_) {
      if (mounted) setState(() => _localeReady = true);
    });
  }

  List<AgendaService> get _dayServices => agendaServicesForDay(_selectedDay);

  bool _hasEvents(DateTime day) {
    return agendaMarkedDays.any((marked) => isSameDay(marked, day));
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
                    'Agenda de servicios',
                    style: AppTextStyles.sectionTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: AgendaSegmentBar(
            selected: _segment,
            onSelected: (segment) {
              setState(() => _segment = segment);
            },
          ),
        ),
        Expanded(
          child: _segment == AgendaSegment.generales
              ? _buildGenerales()
              : _buildPlaceholder(
                  _segment == AgendaSegment.recurrentes
                      ? 'Recurrentes (próximamente)'
                      : 'Crear nuevo (próximamente)',
                ),
        ),
      ],
    );
  }

  Widget _buildGenerales() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (_localeReady) _buildCalendar() else const SizedBox(height: 280),
        const SizedBox(height: 16),
        if (_dayServices.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Sin servicios para este día',
              textAlign: TextAlign.center,
              style: AppTextStyles.emptyState,
            ),
          )
        else
          ...[
            for (var i = 0; i < _dayServices.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              AgendaServiceCard(service: _dayServices[i]),
            ],
          ],
      ],
    );
  }

  Widget _buildCalendar() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: TableCalendar<AgendaService>(
          locale: 'es_ES',
          firstDay: DateTime(2020),
          lastDay: DateTime(2100),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          calendarFormat: _calendarFormat,
          availableCalendarFormats: const {
            CalendarFormat.month: 'Mes',
            CalendarFormat.twoWeeks: '2 semanas',
            CalendarFormat.week: 'Semana',
          },
          startingDayOfWeek: StartingDayOfWeek.sunday,
          eventLoader: (day) => agendaServicesForDay(day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          onFormatChanged: (format) {
            setState(() => _calendarFormat = format);
          },
          onPageChanged: (focusedDay) {
            _focusedDay = focusedDay;
          },
          headerStyle: HeaderStyle(
            titleCentered: false,
            formatButtonVisible: true,
            formatButtonShowsNext: false,
            titleTextFormatter: (date, locale) {
              final raw = DateFormat.yMMMM(locale).format(date);
              if (raw.isEmpty) return raw;
              return raw[0].toUpperCase() + raw.substring(1);
            },
            titleTextStyle: AppTextStyles.place.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
            formatButtonDecoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            formatButtonTextStyle: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            leftChevronIcon: const Icon(
              Icons.chevron_left,
              color: AppColors.primary,
            ),
            rightChevronIcon: const Icon(
              Icons.chevron_right,
              color: AppColors.primary,
            ),
          ),
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: AppTextStyles.clientCaption,
            weekendStyle: AppTextStyles.clientCaption,
          ),
          calendarStyle: CalendarStyle(
            defaultTextStyle: AppTextStyles.place.copyWith(
              color: AppColors.primary,
            ),
            weekendTextStyle: AppTextStyles.place.copyWith(
              color: AppColors.primary,
            ),
            outsideTextStyle: AppTextStyles.place.copyWith(
              color: AppColors.textMuted,
            ),
            selectedDecoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            todayDecoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.35),
              shape: BoxShape.circle,
            ),
            markerDecoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            markersMaxCount: 1,
            markerSize: 6,
          ),
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, day, events) {
              if (!_hasEvents(day) || isSameDay(day, _selectedDay)) {
                return null;
              }
              return Positioned(
                bottom: 6,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(String message) {
    return Center(child: Text(message, style: AppTextStyles.emptyState));
  }
}
