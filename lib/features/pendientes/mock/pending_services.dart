/// Datos fijos de la primera etapa. No representan servicios reales.
class TechnicianPreview {
  const TechnicianPreview({
    required this.name,
    required this.fullName,
    required this.notificationCount,
    required this.agendaBadge,
    required this.earningsBadge,
  });

  final String name;
  final String fullName;
  final int notificationCount;
  final int agendaBadge;
  final int earningsBadge;
}

const technicianPreview = TechnicianPreview(
  name: 'José',
  fullName: 'José Carrera',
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
    required this.imagePaths,
    this.comments = '',
    this.provider = '',
  });

  final String clientLabel;
  final String clientName;
  final String dateLabel;
  final String timeLabel;
  final String place;
  final String serviceName;
  final List<String> imagePaths;
  final String comments;
  final String provider;
}

const _mockImage = 'assets/images/mock/image.png';

const pendingServices = <PendingService>[
  PendingService(
    clientLabel: 'Cliente',
    clientName: 'Maria Becerra',
    dateLabel: 'Martes 24 agosto 2025',
    timeLabel: '5:10 PM a 5:30 PM',
    place: 'PH Vista Hermosa',
    serviceName: 'Servicio electrico',
    imagePaths: [_mockImage, _mockImage, _mockImage, _mockImage],
    comments: '',
    provider: '',
  ),
];
