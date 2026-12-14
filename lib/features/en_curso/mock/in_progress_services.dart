/// Datos fijos de servicios en curso. No representan servicios reales.
class InProgressService {
  const InProgressService({
    required this.clientLabel,
    required this.clientName,
    required this.dateLabel,
    required this.timeLabel,
    required this.place,
    required this.serviceName,
    required this.priceLabel,
    required this.priceCaption,
    required this.currencyLabel,
  });

  final String clientLabel;
  final String clientName;
  final String dateLabel;
  final String timeLabel;
  final String place;
  final String serviceName;
  final String priceLabel;
  final String priceCaption;
  final String currencyLabel;
}

const inProgressServices = <InProgressService>[
  InProgressService(
    clientLabel: 'Cliente',
    clientName: 'Maria Becerra',
    dateLabel: 'Martes 24 agosto 2025',
    timeLabel: '5:10 PM a 5:30 PM',
    place: 'PH Vista Hermosa',
    serviceName: 'Servicio electrico',
    priceLabel: '\$ 950.00',
    priceCaption: 'Precio',
    currencyLabel: 'USD',
  ),
];
