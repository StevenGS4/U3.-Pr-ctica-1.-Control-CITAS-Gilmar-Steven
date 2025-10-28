import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'basededatosforaneas.dart';
import 'persona.dart';
import 'cita.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // 👈 elimina el banner rojo DEBUG
      title: 'Agenda con SQLite',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true, // 👈 activa el nuevo diseño Material
      ),
      home: const HomePage(),
    );
  }
}

// -------------------- HOME --------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int idx = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const PersonasPage(),
      const CitasPage(),
      const HoyPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Agenda'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: pages[idx],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: idx,
        selectedItemColor: Colors.indigo,
        onTap: (i) => setState(() => idx = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Personas'),
          BottomNavigationBarItem(icon: Icon(Icons.event_note), label: 'Citas'),
          BottomNavigationBarItem(icon: Icon(Icons.today), label: 'Hoy'),
        ],
      ),
    );
  }
}

// -------------------- PERSONAS --------------------
class PersonasPage extends StatefulWidget {
  const PersonasPage({super.key});
  @override
  State<PersonasPage> createState() => _PersonasPageState();
}

class _PersonasPageState extends State<PersonasPage> {
  Future<List<Persona>> _load() => DB.obtenerPersonas();

  void _openForm([Persona? edit]) async {
    final res = await showDialog<Persona>(
      context: context,
      builder: (_) => PersonaDialog(persona: edit),
    );
    if (res != null) {
      if (res.idPersona == null) {
        await DB.insertarPersona(res);
      } else {
        await DB.actualizarPersona(res);
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _load(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final personas = snap.data as List<Persona>;
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.indigo,
            onPressed: () => _openForm(),
            child: const Icon(Icons.add),
          ),
          body: personas.isEmpty
              ? const Center(child: Text("No hay personas registradas"))
              : ListView.builder(
            itemCount: personas.length,
            itemBuilder: (_, i) {
              final p = personas[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(p.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(p.telefono),
                  onTap: () => _openForm(p),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () async {
                      await DB.eliminarPersona(p.idPersona!);
                      setState(() {});
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class PersonaDialog extends StatefulWidget {
  final Persona? persona;
  const PersonaDialog({super.key, this.persona});
  @override
  State<PersonaDialog> createState() => _PersonaDialogState();
}

class _PersonaDialogState extends State<PersonaDialog> {
  final _form = GlobalKey<FormState>();
  late TextEditingController _nombre;
  late TextEditingController _telefono;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.persona?.nombre ?? '');
    _telefono = TextEditingController(text: widget.persona?.telefono ?? '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    super.dispose();
  }

  InputDecoration _decorar(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.indigo),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.grey[100],
    );
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.persona != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              edit ? 'Editar persona' : 'Nueva persona',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.indigo),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombre,
              decoration: _decorar('Nombre', Icons.badge),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _telefono,
              decoration: _decorar('Teléfono', Icons.phone),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                  onPressed: () {
                    if (_form.currentState!.validate()) {
                      Navigator.pop(
                        context,
                        Persona(
                          idPersona: widget.persona?.idPersona,
                          nombre: _nombre.text.trim(),
                          telefono: _telefono.text.trim(),
                        ),
                      );
                    }
                  },
                  child: Text(edit ? 'Guardar' : 'Crear'),
                ),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

// -------------------- CITAS --------------------
class CitasPage extends StatefulWidget {
  const CitasPage({super.key});
  @override
  State<CitasPage> createState() => _CitasPageState();
}

class _CitasPageState extends State<CitasPage> {
  Future<List<Cita>> _load() => DB.obtenerCitas();

  void _openForm([Cita? edit]) async {
    final res = await showDialog<Cita>(
      context: context,
      builder: (_) => CitaDialog(cita: edit),
    );
    if (res != null) {
      if (res.idCita == null) {
        await DB.insertarCita(res);
      } else {
        await DB.actualizarCita(res);
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _load(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final citas = snap.data as List<Cita>;
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.indigo,
            onPressed: () => _openForm(),
            child: const Icon(Icons.add),
          ),
          body: citas.isEmpty
              ? const Center(child: Text("No hay citas registradas"))
              : ListView.builder(
            itemCount: citas.length,
            itemBuilder: (_, i) {
              final c = citas[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.event, color: Colors.indigo),
                  title: Text('${c.lugar}  •  ${c.fecha} ${c.hora}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Notas: ${c.anotaciones}\nIDPERSONA: ${c.idPersona}'),
                  isThreeLine: true,
                  onTap: () => _openForm(c),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () async {
                      await DB.eliminarCita(c.idCita!);
                      setState(() {});
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}


// -------------------- CITAS DIALOG --------------------
class CitaDialog extends StatefulWidget {
  final Cita? cita;
  const CitaDialog({super.key, this.cita});

  @override
  State<CitaDialog> createState() => _CitaDialogState();
}

class _CitaDialogState extends State<CitaDialog> {
  final _form = GlobalKey<FormState>();

  late TextEditingController _lugar;
  late TextEditingController _fecha;
  late TextEditingController _hora;
  late TextEditingController _anot;

  Persona? _personaSeleccionada;

  @override
  void initState() {
    super.initState();
    _lugar = TextEditingController(text: widget.cita?.lugar ?? '');
    _fecha = TextEditingController(
        text: widget.cita?.fecha ??
            DateFormat('yyyy-MM-dd').format(DateTime.now()));
    _hora = TextEditingController(text: widget.cita?.hora ?? '12:00');
    _anot = TextEditingController(text: widget.cita?.anotaciones ?? '');
  }

  @override
  void dispose() {
    _lugar.dispose();
    _fecha.dispose();
    _hora.dispose();
    _anot.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_fecha.text) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      _fecha.text = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {});
    }
  }

  Future<void> _pickTime() async {
    final initial = TimeOfDay(
      hour: int.tryParse(_hora.text.split(':').first) ?? 12,
      minute: int.tryParse(_hora.text.split(':').last) ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      _hora.text = '$hh:$mm';
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.cita != null;

    return FutureBuilder<List<Persona>>(
      future: DB.obtenerPersonas(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final personas = snapshot.data!;


        if (editando && _personaSeleccionada == null) {
          final encontrada = personas.firstWhere(
                (p) => p.idPersona == widget.cita!.idPersona,
            orElse: () => personas.first,
          );
          _personaSeleccionada = encontrada;
        }

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.grey[100],
          title: Text(
            editando ? 'Editar cita' : 'Nueva cita',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          content: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ---------- Dropdown Personas ----------
                  DropdownButtonFormField<Persona>(
                    isExpanded: true, // evita overflow horizontal
                    decoration: const InputDecoration(
                      labelText: 'Selecciona persona',
                      prefixIcon: Icon(Icons.person, color: Colors.indigo),
                      border: OutlineInputBorder(),
                    ),
                    initialValue: personas.contains(_personaSeleccionada)
                        ? _personaSeleccionada
                        : null,
                    items: personas.map((p) {
                      return DropdownMenuItem<Persona>(
                        value: p,
                        child: Text(
                          '${p.nombre} (${p.telefono})',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(fontSize: 14),
                        ),
                      );
                    }).toList(),
                    onChanged: (p) => setState(() => _personaSeleccionada = p),
                    validator: (v) => v == null ? 'Selecciona una persona' : null,
                  ),
                  const SizedBox(height: 12),

                  // ---------- Campo Lugar ----------
                  TextFormField(
                    controller: _lugar,
                    decoration: const InputDecoration(
                      labelText: 'Lugar',
                      prefixIcon: Icon(Icons.location_on, color: Colors.indigo),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),

                  // ---------- Fecha y Hora ----------
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _fecha,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Fecha (YYYY-MM-DD)',
                            prefixIcon: Icon(Icons.date_range, color: Colors.indigo),
                            border: OutlineInputBorder(),
                          ),
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _hora,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Hora (HH:mm)',
                            prefixIcon: Icon(Icons.access_time, color: Colors.indigo),
                            border: OutlineInputBorder(),
                          ),
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ---------- Anotaciones ----------
                  TextFormField(
                    controller: _anot,
                    decoration: const InputDecoration(
                      labelText: 'Anotaciones',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.note_alt, color: Colors.indigo),
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.only(right: 15, bottom: 10),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (_form.currentState!.validate()) {
                  final cita = Cita(
                    idCita: widget.cita?.idCita,
                    lugar: _lugar.text.trim(),
                    fecha: _fecha.text.trim(),
                    hora: _hora.text.trim(),
                    anotaciones: _anot.text.trim(),
                    idPersona: _personaSeleccionada!.idPersona!,
                  );
                  Navigator.pop(context, cita);
                }
              },
              child: Text(editando ? 'Guardar' : 'Crear'),
            ),
          ],
        );
      },
    );
  }
}

// -------------------- HOY --------------------
class HoyPage extends StatelessWidget {
  const HoyPage({super.key});

  String get hoyISO => DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DB.obtenerCitasConPersonaHoy(hoyISO),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final rows = snap.data!;
        if (rows.isEmpty) {
          return const Center(child: Text('Sin citas para hoy'));
        }
        return ListView.builder(
          itemCount: rows.length,
          itemBuilder: (_, i) {
            final r = rows[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: Colors.indigo),
                title: Text('${r['NOMBRE']} • ${r['LUGAR']}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${r['FECHA']} ${r['HORA']}\n${r['ANOTACIONES'] ?? ''}'),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }
}
