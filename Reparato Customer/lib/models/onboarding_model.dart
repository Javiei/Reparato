class OnboardingData {
  final String title;
  final String description;
  final String emoji;
  final List<int> gradientColors;

  OnboardingData({
    required this.title,
    required this.description,
    required this.emoji,
    required this.gradientColors,
  });

  static List<OnboardingData> getPages() {
    return [
      OnboardingData(
        title: 'Proceso Fácil',
        description:
            'Encuentra todo lo que tu hogar necesita en un solo lugar. Ofrecemos todos los servicios para que tu experiencia sea perfecta.',
        emoji: '📦',
        gradientColors: [0xFF007AFF, 0xFF5AC8FA],
      ),
      OnboardingData(
        title: 'Transporte Rápido',
        description:
            'Brindamos el mejor servicio de transporte y organizamos tus pertenencias con el mayor cuidado.',
        emoji: '🚚',
        gradientColors: [0xFF34C759, 0xFF30D158],
      ),
      OnboardingData(
        title: 'Expertos a tu Servicio',
        description:
            'Contamos con los mejores profesionales capacitados para resolver cualquier necesidad que tengas.',
        emoji: '👨‍🔧',
        gradientColors: [0xFFFF9500, 0xFFFFCC00],
      ),
    ];
  }
}
