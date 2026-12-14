import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class PreguntasFrecuentesPage extends StatefulWidget {
  const PreguntasFrecuentesPage({super.key});

  @override
  State<PreguntasFrecuentesPage> createState() =>
      _PreguntasFrecuentesPageState();
}

class _PreguntasFrecuentesPageState extends State<PreguntasFrecuentesPage> {
  final List<_FaqItem> _items = const [
    _FaqItem(
      question: '¿Qué es MITIM?',
      answer:
          'Mitim es el punto de encuentro entre tus necesidades de reparación y técnicos expertos.\n\n'
          'Nuestra plataforma simplifica el mantenimiento de tu hogar o empresa, permitiéndote cotizar, agendar y gestionar servicios especializados en un solo lugar.',
    ),
    _FaqItem(
      question: '¿Cómo gestionamos el servicio?',
      subItems: [
        _FaqSubItem(
          question: '¿Qué es una inspección?',
          answer:
              'Es la revisión o diagnóstico que realiza un técnico para evaluar el estado de un equipo o servicio. '
              'No implica reparación, únicamente permite identificar posibles fallas o necesidades.',
        ),
        _FaqSubItem(
          question: '¿Qué es una cotización?',
          answer:
              'Es el cálculo o estimación del costo de un servicio antes de ejecutarlo. '
              'Incluye mano de obra, materiales y tiempo estimado.',
        ),
        _FaqSubItem(
          question: '¿Qué es una reparación?',
          answer:
              'Es la acción de corregir una falla o daño en un equipo, '
              'con el objetivo de restablecer su correcto funcionamiento.',
        ),
        _FaqSubItem(
          question: '¿Qué es un mantenimiento?',
          answer:
              'Es el servicio preventivo o periódico que se realiza para evitar fallas '
              'y prolongar la vida útil de los equipos.',
        ),
      ],
    ),
    _FaqItem(
      question: '¿Qué métodos de pago tenemos?',
      answer:
          'Yappy: Nos encuentras en el directorio como MitimApp.\n\n'
          'ACH: A nombre de MitimApp, S.A. — Banco General / Cuenta corriente 03-97-01-143853-6.\n\n'
          'Por la aplicación: Puedes pagar con tarjeta de crédito o Yappy.',
    ),
    _FaqItem(
      question: '¿Se debe pagar inspección?',
      answer:
          'La inspección se debe pagar únicamente cuando, después de realizada y presentada la cotización, el cliente decide no aceptar el trabajo cotizado. En este caso, se cobra el servicio de inspección realizado.',
    ),
    _FaqItem(
      question: '¿Cómo validamos a los técnicos?',
      answer:
          'Validamos a los técnicos mediante una entrevista formal dentro de nuestras oficinas, solicitándoles su idoneidad y datos personales que nos permitan corroborar su experiencia, con el objetivo de contar con técnicos mejor calificados.',
    ),
    _FaqItem(
      question: '¿Cómo ser parte del equipo Mitim?',
      answer:
          'Para ser parte del equipo MITIM, debes comunicarte al teléfono +507 6901-9693 e indicar que deseas formar parte del equipo MITIM.',
    ),
    _FaqItem(
      question: '¿Cuánto tiempo dura tu garantía?',
      answer:
          'La garantía por la mano de obra de nuestros servicios es de un (1) mes, contado a partir de la fecha de realización del trabajo.',
    ),
  ];

  int? _expandedIndex;
  final Map<int, int?> _expandedSubIndexByParent = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: AppColors.primary,
              ),
              const SizedBox(height: 8),
              const Text(
                'Preguntas',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(_items.length, (index) {
                final item = _items[index];
                final expanded = _expandedIndex == index;
                return _FaqAccordionItem(
                  question: item.question,
                  answer: item.answer ?? '',
                  subItems: item.subItems,
                  expandedSubIndex: _expandedSubIndexByParent[index],
                  expanded: expanded,
                  onTap: () {
                    setState(() {
                      _expandedIndex = expanded ? null : index;
                    });
                  },
                  onSubItemTap: (subIndex) {
                    setState(() {
                      final current = _expandedSubIndexByParent[index];
                      _expandedSubIndexByParent[index] =
                          current == subIndex ? null : subIndex;
                    });
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqAccordionItem extends StatelessWidget {
  const _FaqAccordionItem({
    required this.question,
    required this.answer,
    required this.subItems,
    required this.expandedSubIndex,
    required this.expanded,
    required this.onTap,
    required this.onSubItemTap,
  });

  final String question;
  final String answer;
  final List<_FaqSubItem> subItems;
  final int? expandedSubIndex;
  final bool expanded;
  final VoidCallback onTap;
  final ValueChanged<int> onSubItemTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E9E9),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            title: Text(
              question,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF393939),
              ),
            ),
            trailing: Icon(
              expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: const Color(0xFF6B6B6B),
            ),
            onTap: onTap,
          ),
          if (expanded)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E5E5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: subItems.isEmpty
                  ? Text(
                      answer,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        height: 1.35,
                        color: Color(0xFF393939),
                      ),
                    )
                  : Column(
                      children: List.generate(subItems.length, (index) {
                        final subItem = subItems[index];
                        return _FaqSubAccordionItem(
                          question: subItem.question,
                          answer: subItem.answer,
                          expanded: expandedSubIndex == index,
                          onTap: () => onSubItemTap(index),
                        );
                      }),
                    ),
            ),
        ],
      ),
    );
  }
}

class _FaqSubAccordionItem extends StatelessWidget {
  const _FaqSubAccordionItem({
    required this.question,
    required this.answer,
    required this.expanded,
    required this.onTap,
  });

  final String question;
  final String answer;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            title: Text(
              question,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF393939),
              ),
            ),
            trailing: Icon(
              expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: const Color(0xFF6B6B6B),
              size: 20,
            ),
            onTap: onTap,
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                answer,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  height: 1.35,
                  color: Color(0xFF393939),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FaqItem {
  const _FaqItem({
    required this.question,
    this.answer,
    this.subItems = const [],
  });

  final String question;
  final String? answer;
  final List<_FaqSubItem> subItems;
}

class _FaqSubItem {
  const _FaqSubItem({required this.question, required this.answer});

  final String question;
  final String answer;
}
