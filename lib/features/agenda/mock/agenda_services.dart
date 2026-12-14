/// Datos fijos de agenda. No representan servicios reales.
class AgendaService {
  const AgendaService({
    required this.title,
    required this.subtitle,
    required this.clientLabel,
    required this.clientName,
    required this.priceLabel,
    required this.timeLabel,
    required this.place,
    required this.imagePath,
    required this.date,
  });

  final String title;
  final String subtitle;
  final String clientLabel;
  final String clientName;
  final String priceLabel;
  final String timeLabel;
  final String place;
  final String imagePath;
  final DateTime date;
}

DateTime _day(int year, int month, int day) => DateTime(year, month, day);

final agendaServices = <AgendaService>[
  AgendaService(
    title: 'Mantenimiento',
    subtitle: 'Aire acondicionado',
    clientLabel: 'Cliente',
    clientName: 'Ana Chávez',
    priceLabel: '40.00',
    timeLabel: '5:30 PM',
    place: 'Calle 74 San Francisco',
    imagePath: 'assets/images/mock/image.png',
    date: _day(2026, 11, 23),
  ),
  AgendaService(
    title: 'Mantenimiento',
    subtitle: 'Aire acondicionado',
    clientLabel: 'Cliente',
    clientName: 'Ana Chávez',
    priceLabel: '40.00',
    timeLabel: '10:00 AM',
    place: 'Calle 74 San Francisco',
    imagePath: 'assets/images/mock/image.png',
    date: _day(2026, 11, 2),
  ),
  AgendaService(
    title: 'Revisión',
    subtitle: 'Instalación eléctrica',
    clientLabel: 'Cliente',
    clientName: 'Luis Pérez',
    priceLabel: '55.00',
    timeLabel: '3:00 PM',
    place: 'PH Vista Hermosa',
    imagePath: 'assets/images/mock/image.png',
    date: _day(2026, 11, 13),
  ),
  AgendaService(
    title: 'Diagnóstico',
    subtitle: 'Refrigeración',
    clientLabel: 'Cliente',
    clientName: 'Maria Becerra',
    priceLabel: '30.00',
    timeLabel: '11:30 AM',
    place: 'Via España',
    imagePath: 'assets/images/mock/image.png',
    date: _day(2026, 11, 18),
  ),
];

List<AgendaService> agendaServicesForDay(DateTime day) {
  return agendaServices
      .where(
        (service) =>
            service.date.year == day.year &&
            service.date.month == day.month &&
            service.date.day == day.day,
      )
      .toList();
}

Set<DateTime> get agendaMarkedDays {
  return {
    for (final service in agendaServices)
      DateTime(service.date.year, service.date.month, service.date.day),
  };
}
