import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_snack.dart';
import '../domain/job.dart';
import '../domain/jobs_repository.dart';
import 'job_screen.dart';
import 'jobs_providers.dart';
import 'widgets/conversation.dart';

/// Chat con el cliente. No está en el Figma de Chamba Pro: es el mismo de la
/// App Cliente (17), visto desde el otro lado.
class JobChatScreen extends ConsumerWidget {
  const JobChatScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobsProvider).value?.byId(id);
    if (job == null) return const Scaffold();

    Future<void> send(String text) async {
      try {
        await ref.read(jobsProvider.notifier).sendMessage(id, text);
      } on JobException catch (e) {
        if (context.mounted) showAppSnack(context, e.message);
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: job.client,
              subtitle: job.title,
              onBack: () => context.pop(),
              trailing: AppIconButton(
                icon: AppIcons.phone,
                tooltip: 'Llamar a ${job.clientFirstName}',
                onPressed: () => showCallSoon(context),
              ),
            ),
            Expanded(
              child: Conversation(
                messages: job.chat,
                emptyText: 'Escríbele a ${job.clientFirstName}',
                hint: 'Escribe…',
                quickReplies: switch (job.stage) {
                  JobStage.assigned || JobStage.onTheWay => const [
                    'Voy en camino',
                    'Llego en 10 minutos',
                    'Estoy en la puerta',
                  ],
                  _ => const ['Ya casi termino', '¿Puede venir un momento?'],
                },
                onSend: send,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
