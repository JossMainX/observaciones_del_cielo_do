import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../../services/db_service.dart';
import '../../models/profile.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _surname = TextEditingController();
  final _matricula = TextEditingController();
  final _phrase = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  _load() async {
    final p = await DBService().getProfile();
    if (p != null) {
      _name.text = p.name;
      _surname.text = p.surname;
      _matricula.text = p.matricula;
      _phrase.text = p.phrase;
    }
  }

  _save() async {
    if (!_formKey.currentState!.validate()) return;
    final p = Profile(
      id: 1,
      name: _name.text,
      surname: _surname.text,
      matricula: _matricula.text,
      phrase: _phrase.text,
    );
    await DBService().saveProfile(p);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Perfil guardado')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Perfil del observador'),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(controller: _name, decoration: InputDecoration(labelText: 'Nombre'), validator: (v)=> v==null||v.isEmpty?'Requerido':null),
              TextFormField(controller: _surname, decoration: InputDecoration(labelText: 'Apellido')),
              TextFormField(controller: _matricula, decoration: InputDecoration(labelText: 'Matrícula'), validator: (v)=> v==null||v.isEmpty?'Requerido':null),
              TextFormField(controller: _phrase, decoration: InputDecoration(labelText: 'Frase motivadora')),
              SizedBox(height: 12),
              ElevatedButton(onPressed: _save, child: Text('Guardar Perfil')),
            ],
          ),
        ),
      ),
    );
  }
}
