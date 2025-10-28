class Cita {
  int? idCita;
  String lugar;
  String fecha;
  String hora;
  String anotaciones;
  int idPersona; // FK a PERSONA

  Cita({
    this.idCita,
    required this.lugar,
    required this.fecha,
    required this.hora,
    required this.anotaciones,
    required this.idPersona,
  });

  Map<String, dynamic> toJSON() {
    return {
      'IDCITA': idCita,
      'LUGAR': lugar,
      'FECHA': fecha,
      'HORA': hora,
      'ANOTACIONES': anotaciones,
      'IDPERSONA': idPersona,
    };
  }

  factory Cita.fromMap(Map<String, dynamic> map) {
    return Cita(
      idCita: map['IDCITA'] as int?,
      lugar: map['LUGAR'] as String,
      fecha: map['FECHA'] as String,
      hora: map['HORA'] as String,
      anotaciones: map['ANOTACIONES'] as String,
      idPersona: map['IDPERSONA'] as int,
    );
  }
}
