import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/app_toggles.dart';
import '../domain/exam.dart';
import '../domain/registration_draft.dart';
import '../domain/registration_repository.dart';
import 'registration_providers.dart';
import 'widgets/registration_scaffold.dart';

/// Figma: 06 · Registro · Paso 4 Examen
class RegistrationExamScreen extends ConsumerStatefulWidget {
  const RegistrationExamScreen({super.key});

  @override
  ConsumerState<RegistrationExamScreen> createState() =>
      _RegistrationExamScreenState();
}

class _RegistrationExamScreenState
    extends ConsumerState<RegistrationExamScreen> {
  /// Preguntas falladas en el último intento.
  Set<int> _wrong = {};
  bool _grading = false;
  String? _error;

  void _answer(int question, int option) {
    if (_grading) return;
    ref
        .read(registrationProvider.notifier)
        .edit((d) => d.copyWith(answers: {...d.answers, question: option}));
    setState(() {
      _wrong = {..._wrong}..remove(question);
      _error = null;
    });
  }

  Future<void> _grade() async {
    if (_grading) return;
    setState(() {
      _grading = true;
      _error = null;
    });
    try {
      final wrong = await ref
          .read(registrationRepositoryProvider)
          .gradeExam(ref.read(registrationProvider).answers);
      if (!mounted) return;
      if (wrong.isEmpty) {
        context.push(AppRoutes.registerSunat);
      } else {
        setState(() {
          _wrong = wrong;
          _error = 'Revisa las respuestas marcadas y vuelve a intentar';
        });
      }
    } on RegistrationException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _grading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(registrationProvider);
    final answers = draft.answers;
    final complete = draft.isComplete(RegistrationStep.exam);

    return RegistrationScaffold(
      step: RegistrationStep.exam,
      trailing: AppTag(
        '${answers.length} DE ${examQuestions.length}',
        tone: AppTagTone.neutral,
      ),
      actionLabel: complete ? 'Continuar' : 'Responde las 3 para seguir',
      loading: _grading,
      error: _error,
      onContinue: complete ? _grade : null,
      children: [
        for (final (i, question) in examQuestions.indexed)
          AppCard(
            spacing: 2,
            borderColor: _wrong.contains(i)
                ? AppColors.error
                : AppColors.border,
            borderWidth: _wrong.contains(i) ? 1.5 : 1,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${i + 1}. ${question.text}',
                  style: AppText.body(
                    12.5,
                    weight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
              for (final (j, option) in question.options.indexed)
                _Option(
                  option,
                  selected: answers[i] == j,
                  onTap: () => _answer(i, j),
                ),
            ],
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option(this.text, {required this.selected, required this.onTap});

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            spacing: 8,
            children: [
              AppRadioDot(selected: selected),
              Expanded(
                child: Text(text, style: AppText.body(12, height: 1.4)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
