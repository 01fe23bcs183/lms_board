import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Provider for customer management
class CustomerProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;

  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  List<BoardAuth> _boardAuths = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Customer> get customers => _customers;
  Customer? get selectedCustomer => _selectedCustomer;
  List<BoardAuth> get boardAuths => _boardAuths;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all customers
  Future<void> loadCustomers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _customers = await _dbService.getCustomers();
    } catch (e) {
      _error = 'Failed to load customers: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Select a customer and load their board authorizations
  Future<void> selectCustomer(Customer? customer) async {
    _selectedCustomer = customer;
    _boardAuths = [];
    notifyListeners();

    if (customer?.id != null) {
      _boardAuths = await _dbService.getBoardAuths(customer!.id!);
      notifyListeners();
    }
  }

  /// Add a new customer
  Future<bool> addCustomer(Customer customer) async {
    try {
      final id = await _dbService.insertCustomer(customer);
      final newCustomer = customer.copyWith(id: id);
      _customers.add(newCustomer);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add customer: $e';
      notifyListeners();
      return false;
    }
  }

  /// Update a customer
  Future<bool> updateCustomer(Customer customer) async {
    try {
      await _dbService.updateCustomer(customer);
      final index = _customers.indexWhere((c) => c.id == customer.id);
      if (index >= 0) {
        _customers[index] = customer;
      }
      if (_selectedCustomer?.id == customer.id) {
        _selectedCustomer = customer;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update customer: $e';
      notifyListeners();
      return false;
    }
  }

  /// Delete a customer
  Future<bool> deleteCustomer(int id) async {
    try {
      await _dbService.deleteCustomer(id);
      _customers.removeWhere((c) => c.id == id);
      if (_selectedCustomer?.id == id) {
        _selectedCustomer = null;
        _boardAuths = [];
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete customer: $e';
      notifyListeners();
      return false;
    }
  }

  /// Add board authorization
  Future<bool> addBoardAuth(BoardAuth auth) async {
    if (_selectedCustomer?.id == null) {
      _error = 'Please select a customer first';
      notifyListeners();
      return false;
    }

    try {
      final authWithCustomer = BoardAuth(
        customerId: _selectedCustomer!.id,
        boardId: auth.boardId,
        boardName: auth.boardName,
        authorizedAt: DateTime.now(),
      );
      final id = await _dbService.insertBoardAuth(authWithCustomer);
      // Add with the ID from database
      final newAuth = BoardAuth(
        id: id,
        customerId: _selectedCustomer!.id,
        boardId: auth.boardId,
        boardName: auth.boardName,
        authorizedAt: DateTime.now(),
      );
      _boardAuths.add(newAuth);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add board: $e';
      notifyListeners();
      return false;
    }
  }

  /// Remove board authorization
  Future<bool> removeBoardAuth(String boardId) async {
    if (_selectedCustomer?.id == null) return false;

    try {
      await _dbService.deleteBoardAuthByBoardId(
        _selectedCustomer!.id!,
        boardId,
      );
      _boardAuths.removeWhere((b) => b.boardId == boardId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to remove board: $e';
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
