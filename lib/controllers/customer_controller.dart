import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/mock_customers.dart';
import '../models/customer_record.dart';
import '../models/directory_filter.dart';
import '../repositories/company_repository.dart';

class CustomerController extends ChangeNotifier {
  CustomerController({this.pageSize = 5, CompanyRepository? companyRepository})
    : _companyRepository = companyRepository,
      _records = companyRepository == null
          ? List.of(MockCustomers.records)
          : <CustomerRecord>[],
      _nextId = companyRepository == null
          ? MockCustomers.records.length + 1
          : 1;

  final int pageSize;
  final CompanyRepository? _companyRepository;
  final List<CustomerRecord> _records;
  int _nextId;
  String _query = '';
  DirectoryFilter _filter = DirectoryFilter.all;
  int _currentPage = 0;

  String get query => _query;
  DirectoryFilter get filter => _filter;
  int get currentPage => _currentPage;
  bool get usesApi => _companyRepository != null;
  String? _error;
  String? get error => _error;
  List<CustomerRecord> get records => List.unmodifiable(_records);
  List<CustomerRecord> get assignableRecords =>
      _records.where((record) => !record.archived).toList(growable: false);

  CustomerRecord recordById(String id) {
    for (final record in _records) {
      if (record.id == id) {
        return record;
      }
    }
    throw StateError('Customer $id was not found.');
  }

  List<CustomerRecord> get filteredRecords {
    final normalizedQuery = _query.trim().toLowerCase();
    return _records
        .where((record) {
          if (record.archived) {
            return false;
          }
          if (_filter == DirectoryFilter.active && !record.isActive) {
            return false;
          }
          if (_filter == DirectoryFilter.inactive && record.isActive) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }
          return [
            record.name,
            record.address,
            record.city,
            record.phone,
            record.email,
          ].any((value) => value.toLowerCase().contains(normalizedQuery));
        })
        .toList(growable: false);
  }

  List<CustomerRecord> get pageRecords {
    final records = filteredRecords;
    final start = _currentPage * pageSize;
    final end = math.min(start + pageSize, records.length);
    if (start >= records.length) {
      return const [];
    }
    return records.sublist(start, end);
  }

  int get pageCount => math.max(1, (filteredRecords.length / pageSize).ceil());

  int get rangeStart =>
      filteredRecords.isEmpty ? 0 : _currentPage * pageSize + 1;

  int get rangeEnd =>
      math.min((_currentPage + 1) * pageSize, filteredRecords.length);

  Future<void> load() async {
    final repository = _companyRepository;
    if (repository == null) {
      return;
    }
    _error = null;
    notifyListeners();
    try {
      final clients = await repository.listClients();
      _records
        ..clear()
        ..addAll(
          clients.map(
            (client) => CustomerRecord(
              id: client.id.toString(),
              name: client.name,
              address: client.address ?? '',
              city: '',
              phone: client.phone ?? '',
              email: '',
              isActive: client.isActive,
              latitude: client.latitude,
              longitude: client.longitude,
            ),
          ),
        );
      _currentPage = 0;
    } catch (error) {
      _error = error.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<bool> createApi(CustomerRecord record) async {
    if (_companyRepository == null) {
      add(record);
      return true;
    }
    try {
      final client = await _companyRepository.createClient(
        name: record.name,
        address: record.address,
        phone: record.phone,
        latitude: record.latitude!,
        longitude: record.longitude!,
      );
      final created = CustomerRecord(
        id: client.id.toString(),
        name: client.name,
        address: client.address ?? '',
        city: '',
        phone: client.phone ?? '',
        email: '',
        isActive: client.isActive,
        latitude: client.latitude,
        longitude: client.longitude,
      );
      if (!record.isActive) {
        await _companyRepository.deactivateClient(client.id);
        _upsertApiRecord(created.copyWith(isActive: false));
      } else {
        _upsertApiRecord(created);
      }
      await load();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateApi(CustomerRecord record) async {
    if (_companyRepository == null) {
      update(record);
      return true;
    }
    try {
      final clientId = int.tryParse(record.id);
      if (clientId == null) {
        throw const FormatException('Client ID is invalid.');
      }
      final updated = await _companyRepository.updateClient(
        clientId,
        name: record.name,
        address: record.address,
        phone: record.phone,
      );
      var saved = record.copyWith(
        id: updated.id.toString(),
        name: updated.name,
        address: updated.address ?? '',
        phone: updated.phone ?? '',
        isActive: updated.isActive,
        latitude: updated.latitude,
        longitude: updated.longitude,
      );
      if (record.latitude != updated.latitude ||
          record.longitude != updated.longitude) {
        final latitude = record.latitude;
        final longitude = record.longitude;
        if (latitude == null || longitude == null) {
          throw const FormatException(
            'Both location coordinates are required.',
          );
        }
        final location = await _companyRepository.updateClientLocation(
          clientId,
          latitude: latitude,
          longitude: longitude,
        );
        saved = saved.copyWith(
          latitude: location.latitude,
          longitude: location.longitude,
        );
      }
      if (record.isActive != updated.isActive) {
        if (record.isActive) {
          await _companyRepository.activateClient(clientId);
        } else {
          await _companyRepository.deactivateClient(clientId);
        }
        saved = saved.copyWith(isActive: record.isActive);
      }
      _upsertApiRecord(saved);
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deactivateApi(CustomerRecord record) async {
    if (_companyRepository == null) {
      archive(record.id);
      return true;
    }
    try {
      final clientId = int.tryParse(record.id);
      if (clientId == null) {
        throw const FormatException('Client ID is invalid.');
      }
      await _companyRepository.deactivateClient(clientId);
      _upsertApiRecord(record.copyWith(isActive: false, archived: false));
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> activateApi(CustomerRecord record) async {
    final repository = _companyRepository;
    if (repository == null) {
      update(record.copyWith(isActive: true, archived: false));
      return true;
    }
    try {
      final clientId = int.tryParse(record.id);
      if (clientId == null) {
        throw const FormatException('Client ID is invalid.');
      }
      await repository.activateClient(clientId);
      _upsertApiRecord(record.copyWith(isActive: true, archived: false));
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  void _upsertApiRecord(CustomerRecord record) {
    final index = _records.indexWhere((candidate) => candidate.id == record.id);
    if (index < 0) {
      _records.insert(0, record);
    } else {
      _records[index] = record;
    }
    notifyListeners();
  }

  void setQuery(String query) {
    if (_query == query) {
      return;
    }
    _query = query;
    _currentPage = 0;
    notifyListeners();
  }

  void setFilter(DirectoryFilter filter) {
    if (_filter == filter) {
      return;
    }
    _filter = filter;
    _currentPage = 0;
    notifyListeners();
  }

  void goToPage(int page) {
    if (page < 0 || page >= pageCount) {
      throw RangeError.range(page, 0, pageCount - 1, 'page');
    }
    if (_currentPage == page) {
      return;
    }
    _currentPage = page;
    notifyListeners();
  }

  CustomerRecord add(CustomerRecord record) {
    final created = record.copyWith(
      id: 'customer-${_nextId++}',
      archived: false,
    );
    _records.add(created);
    notifyListeners();
    return created;
  }

  void update(CustomerRecord record) {
    final index = _records.indexWhere((candidate) => candidate.id == record.id);
    if (index < 0) {
      throw StateError('Customer ${record.id} was not found.');
    }
    _records[index] = record;
    _currentPage = math.min(_currentPage, pageCount - 1);
    notifyListeners();
  }

  void archive(String id) {
    final index = _records.indexWhere((record) => record.id == id);
    if (index < 0) {
      throw StateError('Customer $id was not found.');
    }
    _records[index] = _records[index].copyWith(archived: true);
    _currentPage = math.min(_currentPage, pageCount - 1);
    notifyListeners();
  }
}
