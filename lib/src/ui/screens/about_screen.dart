import 'package:flutter/material.dart';
import '../../services/db_service.dart';
import '../../models/profile.dart';

class AboutScreen extends StatefulWidget {
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  Profile? _p;

  @override
  void initState() {
    super.initState();
    _load();
  }

  _load() async {
    final p = await DBService().getProfile();
    setState(() => _p = p);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Acerca de'),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_p != null) ...[
              Text('${_p!.name} ${_p!.surname}', style: TextStyle(fontSize: 20)),
              Text('Matrícula: ${_p!.matricula}'),
              SizedBox(height: 8),
              Text('Frase: ${_p!.phrase}'),
            ] else Text('Complete su perfil en la sección Perfil'),
            SizedBox(height: 12),
            Text('App para registrar observaciones del cielo. Funciona offline y guarda datos en la base local del dispositivo.'),
          ],
        ),
      ),
    );
  }
}
