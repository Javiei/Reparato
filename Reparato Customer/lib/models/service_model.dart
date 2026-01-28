enum ServiceType {
  plumbing,
  electrical,
  moving,
  cleaning,
  painting,
  carpentry,
  acRepair,
  applianceRepair,
  gardening,
}

class ServiceCategory {
  final ServiceType type;
  final String name;
  final String description;
  final String icon;
  final int color;
  final double basePrice;

  ServiceCategory({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.basePrice,
  });

  static List<ServiceCategory> getAllServices() {
    return [
      ServiceCategory(
        type: ServiceType.plumbing,
        name: 'Plomería',
        description: 'Reparación de tuberías, grifos, inodoros y más',
        icon: '🔧',
        color: 0xFF2196F3,
        basePrice: 50.0,
      ),
      ServiceCategory(
        type: ServiceType.electrical,
        name: 'Electricidad',
        description: 'Instalación y reparación eléctrica',
        icon: '⚡',
        color: 0xFFFFC107,
        basePrice: 60.0,
      ),
      ServiceCategory(
        type: ServiceType.moving,
        name: 'Mudanza',
        description: 'Servicio de mudanza y transporte',
        icon: '🚚',
        color: 0xFFFF5722,
        basePrice: 100.0,
      ),
      ServiceCategory(
        type: ServiceType.cleaning,
        name: 'Limpieza',
        description: 'Limpieza profunda de hogar y oficina',
        icon: '🧹',
        color: 0xFF4CAF50,
        basePrice: 40.0,
      ),
      ServiceCategory(
        type: ServiceType.painting,
        name: 'Pintura',
        description: 'Pintura interior y exterior',
        icon: '🎨',
        color: 0xFF9C27B0,
        basePrice: 70.0,
      ),
      ServiceCategory(
        type: ServiceType.carpentry,
        name: 'Carpintería',
        description: 'Reparación y fabricación de muebles',
        icon: '🔨',
        color: 0xFF795548,
        basePrice: 55.0,
      ),
      ServiceCategory(
        type: ServiceType.acRepair,
        name: 'Refrigeración',
        description: 'Reparación de aires acondicionados',
        icon: '❄️',
        color: 0xFF00BCD4,
        basePrice: 65.0,
      ),
      ServiceCategory(
        type: ServiceType.applianceRepair,
        name: 'Electrodomésticos',
        description: 'Reparación de electrodomésticos',
        icon: '📱',
        color: 0xFFFF9800,
        basePrice: 45.0,
      ),
      ServiceCategory(
        type: ServiceType.gardening,
        name: 'Jardinería',
        description: 'Mantenimiento de jardines y áreas verdes',
        icon: '🌳',
        color: 0xFF8BC34A,
        basePrice: 45.0,
      ),
    ];
  }

  static ServiceCategory getServiceByType(ServiceType type) {
    return getAllServices().firstWhere((service) => service.type == type);
  }
}

enum HouseSize { small, medium, large, extraLarge }

extension HouseSizeExtension on HouseSize {
  String get displayName {
    switch (this) {
      case HouseSize.small:
        return 'Pequeña (1-2 habitaciones)';
      case HouseSize.medium:
        return 'Mediana (3-4 habitaciones)';
      case HouseSize.large:
        return 'Grande (5-6 habitaciones)';
      case HouseSize.extraLarge:
        return 'Extra Grande (7+ habitaciones)';
    }
  }

  double get priceMultiplier {
    switch (this) {
      case HouseSize.small:
        return 1.0;
      case HouseSize.medium:
        return 1.5;
      case HouseSize.large:
        return 2.0;
      case HouseSize.extraLarge:
        return 2.5;
    }
  }
}
