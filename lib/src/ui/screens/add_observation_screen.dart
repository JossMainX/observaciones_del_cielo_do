import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../models/observation.dart';
import '../../services/media_service.dart';
import '../../services/db_service.dart';
import '../../providers/observacion_provider.dart';
import '../../services/storage_service.dart';
import 'package:record/record.dart';

class AddObservationScreen extends StatefulWidget {
  @override
  State<AddObservationScreen> createState() => _AddObservationScreenState();
}

class _AddObservationScreenState extends State<AddObservationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locTextCtrl = TextEditingController();

  String _category = 'Fenómeno atmosférico';
  String _skyCond = 'Despejado';
  int? _duration;
  String? _photoPath;
  String? _audioPath;
  double? _lat, _lng;

  final MediaService _media = MediaService();
  final AudioRecorder _recorder = AudioRecorder();   // ✅ USAR AudioRecorder

  Future<void> _getLocation() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
    }
  }

  Future<void> _takePhoto() async {
    final p = await _media.takePhoto();
    if (p != null) setState(() => _photoPath = p);
  }

  Future<void> _startStopRecording() async {
    final isRec = await _recorder.isRecording();

    if (isRec) {
      final path = await _recorder.stop();   // ✅ Nuevo API
      if (path != null) setState(() => _audioPath = path);
    } else {
      final status = await Permission.microphone.request();
      if (!status.isGranted) return;

      final filePath = await StorageService.uniqueFilePath('audio', 'm4a');

      // ✅ NUEVA API DE RECORD 6.x
      await _recorder.start(
        RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();

    final o = Observation(
      title: _titleCtrl.text,
      datetime: now.toIso8601String(),
      lat: _lat,
      lng: _lng,
      locationText: _locTextCtrl.text.isEmpty ? null : _locTextCtrl.text,
      durationSec: _duration,
      category: _category,
      skyCondition: _skyCond,
      description: _descCtrl.text,
      photoPath: _photoPath,
      audioPath: _audioPath,
      createdAt: now.toIso8601String(),
    );

    await DBService().insertObservation(o);
    await Provider.of<ObservationProvider>(context, listen: false).loadAll();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locTextCtrl.dispose();
    _recorder.dispose();   // ❗ Sigue igual
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Agregar Observación'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(labelText: 'Título'),
                validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
              ),
              SizedBox(height: 8),

              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _getLocation,
                    icon: Icon(Icons.my_location),
                    label: Text('Capturar GPS'),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _lat != null
                          ? 'Lat: ${_lat!.toStringAsFixed(4)}'
                          : 'GPS no capturado',
                    ),
                  ),
                ],
              ),

              TextFormField(
                controller: _locTextCtrl,
                decoration: InputDecoration(labelText: 'Ubicación (texto)'),
              ),

              SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: _category,
                items: [
                  'Fenómeno atmosférico',
                  'Astronomía',
                  'Aves',
                  'Aeronave/Objeto artificial'
                ]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
                decoration: InputDecoration(labelText: 'Categoría'),
              ),

              SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: _skyCond,
                items: [
                  'Despejado',
                  'Nublado',
                  'Bruma',
                  'Lluvia ligera'
                ]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _skyCond = v!),
                decoration: InputDecoration(labelText: 'Condiciones del cielo'),
              ),

              SizedBox(height: 8),

              TextFormField(
                controller: _descCtrl,
                decoration: InputDecoration(labelText: 'Descripción'),
                maxLines: 4,
              ),

              SizedBox(height: 8),

              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _takePhoto,
                    icon: Icon(Icons.camera_alt),
                    label: Text('Foto'),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _startStopRecording,
                    icon: Icon(Icons.mic),
                    label: FutureBuilder<bool>(
                      future: _recorder.isRecording(),
                      builder: (_, snap) {
                        final rec = snap.data ?? false;
                        return Text(rec ? 'Detener' : 'Grabar');
                      },
                    ),
                  ),
                ],
              ),

              if (_photoPath != null)
                Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Image.file(
                    File(_photoPath!),
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),

              SizedBox(height: 12),

              ElevatedButton(
                onPressed: _save,
                child: Text('Guardar Observación'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
