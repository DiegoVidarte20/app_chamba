class ExamQuestion {
  const ExamQuestion(this.text, this.options);

  final String text;
  final List<String> options;
}

/// Las respuestas correctas no van aquí: las revisa el repositorio.
const examQuestions = [
  ExamQuestion(
    'Llegas por una fuga y el tomacorriente de la terma está mojado. '
    '¿Qué haces primero?',
    [
      'Cortar la llave general de luz',
      'Cerrar el agua y seguir',
      'Secar con un trapo',
    ],
  ),
  ExamQuestion(
    'El cliente te pide hacer un trabajo extra en efectivo. ¿Qué respondes?',
    [
      'Lo registro como ampliación en la app',
      'Acepto si es poco',
      'Le doy mi número',
    ],
  ),
  ExamQuestion('¿Cuándo pulsas "Llegué"?', [
    'Al estar en la puerta del domicilio',
    'Al salir de mi casa',
    'Al terminar',
  ]),
];
