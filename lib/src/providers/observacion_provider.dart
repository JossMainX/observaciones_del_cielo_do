import 'package:flutter/material.dart';
import '../models/observation.dart';
import '../services/db_service.dart';

class ObservationProvider with ChangeNotifier {
  List<Observation> _items = [];
  final DBService _db = DBService();

  List<Observation> get items => _items;

  Future<void> loadAll() async {
    _items = await _db.getAllObservations();
    notifyListeners();
  }

  Future<void> add(Observation o) async {
    await _db.insertObservation(o);
    await loadAll();
  }

  Future<void> remove(int id) async {
    await _db.deleteObservation(id);
    await loadAll();
  }

  Future<void> removeAll() async {
    await _db.deleteAllObservations();
    await loadAll();
  }
}
