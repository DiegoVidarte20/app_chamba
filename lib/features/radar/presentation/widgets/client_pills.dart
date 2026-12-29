import 'package:flutter/material.dart';

import '../../../../core/widgets/app_pill.dart';
import '../../domain/job_request.dart';

/// Lo que se sabe del cliente en el detalle.
class ClientPills extends StatelessWidget {
  const ClientPills(this.request, {super.key});

  final JobRequest request;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (request.verified)
          const AppPill('✓ Cliente verificado', positive: true),
        if (request.guaranteed)
          const AppPill('Pago garantizado', positive: true),
        if (request.company) const AppPill('Empresa'),
        if (request.wantsInvoice) const AppPill('Pide factura'),
        const AppPill('Paga en la app'),
      ],
    );
  }
}
