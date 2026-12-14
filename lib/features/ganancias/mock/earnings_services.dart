/// Datos fijos del historial de ganancias. No representan servicios reales.
class EarningsService {
  const EarningsService({
    required this.title,
    required this.subtitle,
    required this.clientName,
    required this.fullAmountLabel,
    required this.earningLabel,
    required this.imagePath,
  });

  final String title;
  final String subtitle;
  final String clientName;
  final String fullAmountLabel;
  final String earningLabel;
  final String imagePath;
}

const earningsServices = <EarningsService>[
  EarningsService(
    title: 'Mantenimiento',
    subtitle: 'Aire acondicionado',
    clientName: 'Ana Chávez',
    fullAmountLabel: '\$40.00',
    earningLabel: '+ \$32.00',
    imagePath: 'assets/images/mock/image.png',
  ),
  EarningsService(
    title: 'Reparación',
    subtitle: 'Lavadora',
    clientName: 'Luis Pérez',
    fullAmountLabel: '\$55.00',
    earningLabel: '+ \$44.00',
    imagePath: 'assets/images/mock/image.png',
  ),
];
