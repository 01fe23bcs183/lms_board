import 'customer.dart';

/// Allowed board entry in license
class AllowedBoard {
  final String boardId;
  final String? boardName;
  final DateTime? activatedOn;

  AllowedBoard({required this.boardId, this.boardName, this.activatedOn});

  factory AllowedBoard.fromMap(Map<String, dynamic> map) {
    return AllowedBoard(
      boardId: map['board_id'] as String,
      boardName: map['board_name'] as String?,
      activatedOn: map['activated_on'] != null
          ? DateTime.tryParse(map['activated_on'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'board_id': boardId,
      'board_name': boardName,
      'activated_on': activatedOn?.toIso8601String(),
    };
  }
}

/// License model - represents USB license information
class License {
  final String licenseId;
  final Customer customer;
  final List<AllowedBoard> allowedBoards;
  final DateTime issuedOn;
  final DateTime expiresOn;
  final int maxBoards;
  final String? contentKey;

  License({
    required this.licenseId,
    required this.customer,
    required this.allowedBoards,
    required this.issuedOn,
    required this.expiresOn,
    required this.maxBoards,
    this.contentKey,
  });

  factory License.fromMap(Map<String, dynamic> map) {
    final licenseData = map['license'] as Map<String, dynamic>? ?? map;

    return License(
      licenseId: map['license_id'] as String? ?? '',
      customer: Customer.fromMap(
        map['customer'] as Map<String, dynamic>? ?? {},
      ),
      allowedBoards:
          (map['allowed_boards'] as List<dynamic>?)
              ?.map((e) => AllowedBoard.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      issuedOn:
          DateTime.tryParse(licenseData['issued_on'] as String? ?? '') ??
          DateTime.now(),
      expiresOn:
          DateTime.tryParse(licenseData['expires_on'] as String? ?? '') ??
          DateTime.now(),
      maxBoards: licenseData['max_boards'] as int? ?? 1,
      contentKey: map['content_key'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'license_id': licenseId,
      'customer': customer.toMap(),
      'allowed_boards': allowedBoards.map((e) => e.toMap()).toList(),
      'license': {
        'issued_on': issuedOn.toIso8601String(),
        'expires_on': expiresOn.toIso8601String(),
        'max_boards': maxBoards,
      },
      'content_key': contentKey,
    };
  }

  /// Check if license is expired
  bool get isExpired => DateTime.now().isAfter(expiresOn);

  /// Get days remaining until expiry
  int get daysRemaining {
    final difference = expiresOn.difference(DateTime.now());
    return difference.inDays;
  }

  /// Check if license is expiring soon (within 30 days)
  bool get isExpiringSoon => daysRemaining <= 30 && daysRemaining > 0;

  /// Check if a board ID is allowed
  bool isBoardAllowed(String boardId) {
    return allowedBoards.any((board) => board.boardId == boardId);
  }

  @override
  String toString() =>
      'License(id: $licenseId, expires: $expiresOn, boards: ${allowedBoards.length})';
}
