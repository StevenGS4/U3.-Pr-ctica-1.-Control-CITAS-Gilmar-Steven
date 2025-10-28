class Persona {
  int? idPersona;
  String nombre;
  String telefono;

  Persona({
    this.idPersona,
    required this.nombre,
    required this.telefono,
  });

  // Convierte el objeto a JSON para guardar en SQLite
  Map<String, dynamic> toJSON() {
    return {
      'IDPERSONA': idPersona,
      'NOMBRE': nombre,
      'TELEFONO': telefono,
    };
  }

  // Crea un objeto Persona a partir de un Map de SQLite
  factory Persona.fromMap(Map<String, dynamic> map) {
    return Persona(
      idPersona: map['IDPERSONA'] as int?,
      nombre: map['NOMBRE'] as String,
      telefono: map['TELEFONO'] as String,
    );
  }

  // Sobreescribimos el operador == para comparar por ID
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Persona &&
              runtimeType == other.runtimeType &&
              idPersona == other.idPersona;

  // hashCode también basado en el ID
  @override
  int get hashCode => idPersona.hashCode;

  // Para depuración (opcional)
  @override
  String toString() => 'Persona(id: $idPersona, nombre: $nombre, tel: $telefono)';
}
