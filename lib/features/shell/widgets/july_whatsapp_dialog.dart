import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Contacto mock de July hasta conectar teléfonos reales.
const _mockJulyPhone = '584121234567';
const _mockJulyMessage = 'Hola July, necesito ayuda con MITIM Técnicos.';

/// Popup de WhatsApp de July (mismo flujo visual que Clientes).
Future<void> showJulyWhatsappDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: const Color(0xFFECECEC),
        contentPadding: const EdgeInsets.all(30),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.asset(
              'assets/images/chat/july_WS2.png',
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  await _launchWhatsapp(context);
                },
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.badgeGreen,
                  foregroundColor: AppColors.white,
                  shape: const StadiumBorder(),
                  textStyle: AppTextStyles.helpButton,
                ),
                child: const Text('Escríbenos'),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _launchWhatsapp(BuildContext context) async {
  final whatsappUri = Uri.parse(
    'https://wa.me/$_mockJulyPhone?text=${Uri.encodeComponent(_mockJulyMessage)}',
  );
  final launched = await launchUrl(
    whatsappUri,
    mode: LaunchMode.externalApplication,
  );

  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo abrir WhatsApp.')),
    );
  }
}
