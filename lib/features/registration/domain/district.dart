enum LimaZone {
  centro('Lima Centro'),
  norte('Lima Norte'),
  este('Lima Este'),
  sur('Lima Sur'),
  callao('Callao');

  const LimaZone(this.label);

  final String label;
}

class District {
  const District(this.name, this.zone);

  final String name;
  final LimaZone zone;

  /// Busca sin importar tildes ni mayúsculas.
  bool matches(String query) => _plain(name).contains(_plain(query.trim()));

  static String _plain(String value) {
    const accents = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ñ': 'n',
    };
    return value.toLowerCase().split('').map((c) => accents[c] ?? c).join();
  }

  static final List<District> all = [
    for (final MapEntry(key: zone, value: names) in _names.entries)
      for (final name in names) District(name, zone),
  ];

  static const _names = {
    LimaZone.centro: [
      'Barranco',
      'Breña',
      'Cercado de Lima',
      'Jesús María',
      'La Victoria',
      'Lince',
      'Magdalena del Mar',
      'Miraflores',
      'Pueblo Libre',
      'Rímac',
      'San Borja',
      'San Isidro',
      'San Luis',
      'San Miguel',
      'Santiago de Surco',
      'Surquillo',
    ],
    LimaZone.norte: [
      'Ancón',
      'Carabayllo',
      'Comas',
      'Independencia',
      'Los Olivos',
      'Puente Piedra',
      'San Martín de Porres',
      'Santa Rosa',
    ],
    LimaZone.este: [
      'Ate',
      'Chaclacayo',
      'Cieneguilla',
      'El Agustino',
      'La Molina',
      'Lurigancho-Chosica',
      'San Juan de Lurigancho',
      'Santa Anita',
    ],
    LimaZone.sur: [
      'Chorrillos',
      'Lurín',
      'Pachacámac',
      'Pucusana',
      'Punta Hermosa',
      'Punta Negra',
      'San Bartolo',
      'San Juan de Miraflores',
      'Santa María del Mar',
      'Villa El Salvador',
      'Villa María del Triunfo',
    ],
    LimaZone.callao: [
      'Bellavista',
      'Callao',
      'Carmen de la Legua Reynoso',
      'La Perla',
      'La Punta',
      'Mi Perú',
      'Ventanilla',
    ],
  };
}
