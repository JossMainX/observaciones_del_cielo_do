import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/observacion_provider.dart';
import 'add_observation_screen.dart';
import 'observation_detail_screen.dart';
import '../../models/observation.dart';
import 'profile_screen.dart';
import 'about_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Provider.of<ObservationProvider>(context, listen: false).loadAll();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<ObservationProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Observaciones del Cielo'),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AboutScreen())),
          ),
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen())),
          ),
          PopupMenuButton<String>(
            onSelected: (s) async {
              if (s == 'delete_all') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text('Borrar todo'),
                    content: Text('¿Eliminar todas las observaciones del dispositivo? Esta acción no puede deshacerse.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancelar')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Borrar')),
                    ],
                  ),
                );
                if (ok == true) {
                  await prov.removeAll();
                }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'delete_all', child: Text('Borrar Todo')),
            ],
          )
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : prov.items.isEmpty
          ? Center(child: Text('No hay observaciones. Pulsa + para agregar.'))
          : ListView.builder(
        itemCount: prov.items.length,
        itemBuilder: (_, i) {
          final o = prov.items[i];
          final dt = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(o.datetime));
          return ListTile(
            title: Text(o.title),
            subtitle: Text('${o.category} • $dt'),
            leading: o.photoPath != null ? Image.file(File(o.photoPath!), width: 48, height: 48, fit: BoxFit.cover) : Icon(Icons.cloud),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ObservationDetailScreen(observation: o))),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddObservationScreen())),
      ),
    );
  }
}
