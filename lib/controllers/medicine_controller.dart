import 'package:flutter/foundation.dart';

import '../models/company_repository_dtos.dart';
import '../repositories/company_repository.dart';

class MedicineController extends ChangeNotifier {
  MedicineController({CompanyRepository? repository})
    : _repository = repository;

  final CompanyRepository? _repository;
  List<MedicineDto> _records = const [];
  bool _isLoading = false;
  String? _error;
  String _query = '';

  List<MedicineDto> get records => List.unmodifiable(_records);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get query => _query;

  List<MedicineDto> get filteredRecords {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return List.unmodifiable(_records);
    }
    return _records
        .where((record) {
          return [
            record.name,
            record.strength ?? '',
            record.dosageForm ?? '',
            record.description ?? '',
          ].any((value) => value.toLowerCase().contains(query));
        })
        .toList(growable: false);
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  Future<void> load() async {
    if (_repository == null) {
      _isLoading = false;
      _error = null;
      notifyListeners();
      return;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _records = await _repository.listMedicines();
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> create({
    required String name,
    String? strength,
    String? dosageForm,
    String? description,
  }) async {
    if (_repository == null) {
      _error = 'Medicine API is unavailable.';
      notifyListeners();
      return false;
    }
    final repository = _repository;
    try {
      await repository.createMedicine(
        name: name,
        strength: strength,
        dosageForm: dosageForm,
        description: description,
      );
      await load();
      return _error == null;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> update(
    MedicineDto medicine, {
    required String name,
    String? strength,
    String? dosageForm,
    String? description,
  }) async {
    if (_repository == null) {
      _error = 'Medicine API is unavailable.';
      notifyListeners();
      return false;
    }
    final repository = _repository;
    try {
      await repository.updateMedicine(
        medicine.id,
        name: name,
        strength: strength,
        dosageForm: dosageForm,
        description: description,
      );
      await load();
      return _error == null;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deactivate(MedicineDto medicine) async {
    if (_repository == null) {
      _error = 'Medicine API is unavailable.';
      notifyListeners();
      return false;
    }
    final repository = _repository;
    try {
      await repository.deactivateMedicine(medicine.id);
      await load();
      return _error == null;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
