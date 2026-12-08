/// Datos fijos de la primera etapa. No representan servicios reales.
class TechnicianPreview {
  const TechnicianPreview({
    required this.name,
    required this.notificationCount,
    required this.agendaBadge,
    required this.earningsBadge,
  });

  final String name;
  final int notificationCount;
  final int agendaBadge;
  final int earningsBadge;
}

const technicianPreview = TechnicianPreview(
  name: 'José',
  notificationCount: 3,
  agendaBadge: 3,
  earningsBadge: 3,
);

class PendingService {
  const PendingService({
    required this.clientLabel,
    required this.clientName,
    required this.dateLabel,
    required this.timeLabel,
    required this.place,
    required this.serviceName,
  });

  final String clientLabel;
  final String clientName;
  final String dateLabel;
  final String timeLabel;
  final String place;
  final String serviceName;
}

const pendingServices = <PendingService>[
  PendingService(
    clientLabel: 'Cliente',
    clientName: 'Maria Becerra',
    dateLabel: 'Martes 24 agosto 2025',
    timeLabel: '5:10 PM a 5:30 PM',
    place: 'PH Vista Hermosa',
    serviceName: 'Servicio electrico',
  ),
];
