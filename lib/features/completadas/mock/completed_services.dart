/// Datos fijos de servicios completados. No representan servicios reales.
class CompletedService {
  const CompletedService({
    required this.clientLabel,
    required this.clientName,
    required this.dateLabel,
    required this.timeLabel,
    required this.place,
    required this.serviceName,
    required this.priceLabel,
    required this.currencyLabel,
    required this.statusLabel,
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
  final String priceLabel;
  final String currencyLabel;
  final String statusLabel;
  final List<String> imagePaths;
  final String comments;
  final String provider;
}

const _mockImage = 'assets/images/mock/image.png';

const completedServices = <CompletedService>[
  CompletedService(
    clientLabel: 'Cliente',
    clientName: 'Maria Becerra',
    dateLabel: 'Martes 24 agosto 2025',
    timeLabel: '5:10 PM a 5:30 PM',
    place: 'PH Vista Hermosa',
    serviceName: 'Servicio electrico',
    priceLabel: '\$30.00',
    currencyLabel: 'USD',
    statusLabel: 'Completado',
    imagePaths: [_mockImage, _mockImage, _mockImage, _mockImage],
  ),
];
