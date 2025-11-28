import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/observation.dart';
import 'package:audioplayers/audioplayers.dart';

class ObservationDetailScreen extends StatefulWidget {
  final Observation observation;
  ObservationDetailScreen({required this.observation});

  @override
  State<ObservationDetailScreen> createState() => _ObservationDetailScreenState();
}

class _ObservationDetailScreenState extends State<ObservationDetailScreen> {
  final AudioPlayer _player = AudioPlayer();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.observation;
    return Scaffold(
      appBar: AppBar(title: Text(o.title)),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          if (o.photoPath != null) Image.file(File(o.photoPath!), height: 220, fit: BoxFit.cover),
          SizedBox(height: 8),
          Text('Fecha: ${o.datetime}'),
          if (o.lat != null && o.lng != null) Text('GPS: ${o.lat}, ${o.lng}'),
          if (o.locationText != null) Text('Ubicación: ${o.locationText}'),
          Text('Categoría: ${o.category}'),
          Text('Condición: ${o.skyCondition}'),
          SizedBox(height: 8),
          Text('Descripción:\n${o.description}'),
          SizedBox(height: 12),
          if (o.audioPath != null) Row(
            children: [
              ElevatedButton.icon(
                icon: Icon(Icons.play_arrow),
                label: Text('Reproducir nota'),
                onPressed: () => _player.play(DeviceFileSource(o.audioPath!)),
              ),
              SizedBox(width: 8),
              ElevatedButton.icon(
                icon: Icon(Icons.stop),
                label: Text('Detener'),
                onPressed: () => _player.stop(),
              )
            ],
          ),
        ],
      ),
    );
  }
}
