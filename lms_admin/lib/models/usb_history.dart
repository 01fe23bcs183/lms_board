/// USB write history model
class UsbHistory {
  final int? id;
  final int? customerId;
  final String? usbSerial;
  final String licenseId;
  final DateTime expiresOn;
  final DateTime writtenAt;

  UsbHistory({
    this.id,
    this.customerId,
    this.usbSerial,
    required this.licenseId,
    required this.expiresOn,
    required this.writtenAt,
  });

  factory UsbHistory.fromMap(Map<String, dynamic> map) {
    return UsbHistory(
      id: map['id'] as int?,
      customerId: map['customer_id'] as int?,
      usbSerial: map['usb_serial'] as String?,
      licenseId: map['license_id'] as String,
      expiresOn: DateTime.parse(map['expires_on'] as String),
      writtenAt: DateTime.parse(map['written_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'customer_id': customerId,
      'usb_serial': usbSerial,
      'license_id': licenseId,
      'expires_on': expiresOn.toIso8601String(),
      'written_at': writtenAt.toIso8601String(),
    };
  }
}
