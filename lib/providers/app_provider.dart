import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

/// App state for LMS navigation and data
enum AppState { initializing, noUsb, validating, error, ready }

/// Main app provider for state management
class AppProvider extends ChangeNotifier {
  // Services
  final LicenseService _licenseService = LicenseService.instance;
  final DatabaseService _databaseService = DatabaseService.instance;
  final ContentService _contentService = ContentService.instance;

  // App state
  AppState _state = AppState.initializing;
  String? _errorMessage;
  LicenseValidationResult? _validationResult;

  // Navigation state
  Board? _selectedBoard;
  Medium? _selectedMedium;
  ClassModel? _selectedClass;
  Subject? _selectedSubject;
  Chapter? _selectedChapter;

  // Data
  List<Board> _boards = [];
  List<Medium> _mediums = [];
  List<ClassModel> _classes = [];
  List<Subject> _subjects = [];
  List<Chapter> _chapters = [];
  List<Content> _contents = [];

  // Getters - State
  AppState get state => _state;
  String? get errorMessage => _errorMessage;
  LicenseValidationResult? get validationResult => _validationResult;
  bool get isReady => _state == AppState.ready;
  bool get hasError => _state == AppState.error;

  // Getters - License
  License? get license => _licenseService.currentLicense;
  Customer? get customer => license?.customer;
  int get daysRemaining => license?.daysRemaining ?? 0;
  bool get isExpiringSoon => license?.isExpiringSoon ?? false;

  // Getters - Navigation
  Board? get selectedBoard => _selectedBoard;
  Medium? get selectedMedium => _selectedMedium;
  ClassModel? get selectedClass => _selectedClass;
  Subject? get selectedSubject => _selectedSubject;
  Chapter? get selectedChapter => _selectedChapter;

  // Getters - Data
  List<Board> get boards => _boards;
  List<Medium> get mediums => _mediums;
  List<ClassModel> get classes => _classes;
  List<Subject> get subjects => _subjects;
  List<Chapter> get chapters => _chapters;
  List<Content> get contents => _contents;

  /// Get current navigation breadcrumb
  String get breadcrumb {
    final parts = <String>[];
    if (_selectedBoard != null) parts.add(_selectedBoard!.name);
    if (_selectedMedium != null) parts.add(_selectedMedium!.name);
    if (_selectedClass != null) parts.add(_selectedClass!.name);
    if (_selectedSubject != null) parts.add(_selectedSubject!.name);
    if (_selectedChapter != null) parts.add(_selectedChapter!.name);
    return parts.join(' > ');
  }

  /// Initialize app - detect USB, validate license, load data
  Future<void> initialize() async {
    _state = AppState.initializing;
    _errorMessage = null;
    notifyListeners();

    try {
      // Initialize content service
      await _contentService.initialize();

      // Validate license
      _state = AppState.validating;
      notifyListeners();

      _validationResult = await _licenseService.validateLicense();

      if (_validationResult != LicenseValidationResult.valid) {
        _state = _validationResult == LicenseValidationResult.noUsb
            ? AppState.noUsb
            : AppState.error;
        _errorMessage = _licenseService.getErrorMessage(_validationResult!);
        notifyListeners();
        return;
      }

      // Open database
      final dbOpened = await _databaseService.openDatabase();
      if (!dbOpened) {
        _state = AppState.error;
        _errorMessage = 'Failed to load content database.';
        notifyListeners();
        return;
      }

      // Load boards
      _boards = await _databaseService.getBoards();

      _state = AppState.ready;
      notifyListeners();

      debugPrint('AppProvider: Initialized with ${_boards.length} boards');
    } catch (e) {
      _state = AppState.error;
      _errorMessage = 'Initialization failed: $e';
      notifyListeners();
    }
  }

  /// Retry initialization (after USB insert)
  Future<void> retry() async {
    await initialize();
  }

  /// Select a board and load mediums
  Future<void> selectBoard(Board board) async {
    _selectedBoard = board;
    _selectedMedium = null;
    _selectedClass = null;
    _selectedSubject = null;
    _selectedChapter = null;
    _mediums = [];
    _classes = [];
    _subjects = [];
    _chapters = [];
    _contents = [];
    notifyListeners();

    _mediums = await _databaseService.getMediums(board.id);
    notifyListeners();
  }

  /// Select a medium and load classes
  Future<void> selectMedium(Medium medium) async {
    _selectedMedium = medium;
    _selectedClass = null;
    _selectedSubject = null;
    _selectedChapter = null;
    _classes = [];
    _subjects = [];
    _chapters = [];
    _contents = [];
    notifyListeners();

    _classes = await _databaseService.getClasses(medium.id);
    notifyListeners();
  }

  /// Select a class and load subjects
  Future<void> selectClass(ClassModel classModel) async {
    _selectedClass = classModel;
    _selectedSubject = null;
    _selectedChapter = null;
    _subjects = [];
    _chapters = [];
    _contents = [];
    notifyListeners();

    _subjects = await _databaseService.getSubjects(classModel.id);
    notifyListeners();
  }

  /// Select a subject and load chapters
  Future<void> selectSubject(Subject subject) async {
    _selectedSubject = subject;
    _selectedChapter = null;
    _chapters = [];
    _contents = [];
    notifyListeners();

    _chapters = await _databaseService.getChapters(subject.id);
    notifyListeners();
  }

  /// Select a chapter and load contents
  Future<void> selectChapter(Chapter chapter) async {
    _selectedChapter = chapter;
    _contents = [];
    notifyListeners();

    _contents = await _databaseService.getContents(chapter.id);
    notifyListeners();
  }

  /// Go back one level in navigation
  void goBack() {
    if (_selectedChapter != null) {
      _selectedChapter = null;
      _contents = [];
    } else if (_selectedSubject != null) {
      _selectedSubject = null;
      _chapters = [];
    } else if (_selectedClass != null) {
      _selectedClass = null;
      _subjects = [];
    } else if (_selectedMedium != null) {
      _selectedMedium = null;
      _classes = [];
    } else if (_selectedBoard != null) {
      _selectedBoard = null;
      _mediums = [];
    }
    notifyListeners();
  }

  /// Reset navigation to home
  void goHome() {
    _selectedBoard = null;
    _selectedMedium = null;
    _selectedClass = null;
    _selectedSubject = null;
    _selectedChapter = null;
    _mediums = [];
    _classes = [];
    _subjects = [];
    _chapters = [];
    _contents = [];
    notifyListeners();
  }

  /// Get decrypted content file for viewing
  Future<String?> getContentFile(Content content) async {
    return await _contentService.getContentFile(content);
  }

  /// Clean up resources
  @override
  Future<void> dispose() async {
    await _databaseService.closeDatabase();
    await _contentService.dispose();
    super.dispose();
  }
}
