import 'package:uuid/uuid.dart';
import 'customer.dart';
import 'board_auth.dart';

/// License model for generating and managing licenses
class License {
  final String licenseId;
  final DateTime createdOn;
  final DateTime expiresOn;
  final List<BoardAuth> allowedBoards;
  final Customer customer;
  final String? contentKey;

  License({
    required this.licenseId,
    required this.createdOn,
    required this.expiresOn,
    required this.allowedBoards,
    required this.customer,
    this.contentKey,
  });

  /// Create a new license
  factory License.create({
    required Customer customer,
    required List<BoardAuth> boards,
    required int durationMonths,
    String? contentKey,
  }) {
    final now = DateTime.now();
    return License(
      licenseId: const Uuid().v4(),
      createdOn: now,
      expiresOn: now.add(Duration(days: durationMonths * 30)),
      allowedBoards: boards,
      customer: customer,
      contentKey: contentKey,
    );
  }

  /// Convert to JSON map for writing to USB
  Map<String, dynamic> toJson() {
    return {
      'license_id': licenseId,
      'created_on': createdOn.toIso8601String(),
      'expires_on': expiresOn.toIso8601String(),
      'allowed_boards': allowedBoards.map((b) => b.toLicenseMap()).toList(),
      'customer': customer.toLicenseCustomerMap(),
      if (contentKey != null) 'content_key': contentKey,
    };
  }

  /// Parse from JSON (for reading from USB)
  factory License.fromJson(Map<String, dynamic> json) {
    return License(
      licenseId: json['license_id'] as String,
      createdOn: DateTime.parse(json['created_on'] as String),
      expiresOn: DateTime.parse(json['expires_on'] as String),
      allowedBoards: (json['allowed_boards'] as List<dynamic>)
          .map(
            (b) => BoardAuth(
              boardId: b['board_id'] as String,
              boardName: b['name'] as String?,
              authorizedAt: b['added_on'] != null
                  ? DateTime.parse(b['added_on'] as String)
                  : null,
            ),
          )
          .toList(),
      customer: Customer(
        name: json['customer']['name'] as String,
        schoolName: json['customer']['school_name'] as String?,
        logoPath: json['customer']['logo_path'] as String?,
        address: json['customer']['address'] as String?,
        contact: json['customer']['contact'] as String?,
        email: json['customer']['email'] as String?,
      ),
      contentKey: json['content_key'] as String?,
    );
  }

  /// Check if license is expired
  bool get isExpired => DateTime.now().isAfter(expiresOn);

  /// Days remaining until expiry
  int get daysRemaining {
    final remaining = expiresOn.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }

  /// Check if expiring soon (within 30 days)
  bool get isExpiringSoon => daysRemaining <= 30 && !isExpired;

  /// Create a renewed license with extended expiry
  License renew(int additionalMonths) {
    return License(
      licenseId: licenseId,
      createdOn: createdOn,
      expiresOn: expiresOn.add(Duration(days: additionalMonths * 30)),
      allowedBoards: allowedBoards,
      customer: customer,
      contentKey: contentKey,
    );
  }

  /// Add a board to allowed list
  License addBoard(BoardAuth board) {
    return License(
      licenseId: licenseId,
      createdOn: createdOn,
      expiresOn: expiresOn,
      allowedBoards: [...allowedBoards, board],
      customer: customer,
      contentKey: contentKey,
    );
  }

  /// Remove a board from allowed list
  License removeBoard(String boardId) {
    return License(
      licenseId: licenseId,
      createdOn: createdOn,
      expiresOn: expiresOn,
      allowedBoards: allowedBoards.where((b) => b.boardId != boardId).toList(),
      customer: customer,
      contentKey: contentKey,
    );
  }
}
