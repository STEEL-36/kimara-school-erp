class PrintJob {
  const PrintJob({
    required this.id,
    required this.documentName,
    required this.documentType,
    required this.requestedBy,
    required this.quantity,
    required this.priority,
    required this.status,
    required this.requestDate,
    required this.approvalStatus,
  });

  final String id;
  final String documentName;
  final String documentType;
  final String requestedBy;
  final int quantity;
  final String priority;
  final String status;
  final String requestDate;
  final String approvalStatus;

  PrintJob copyWith({String? status, String? approvalStatus}) => PrintJob(
        id: id,
        documentName: documentName,
        documentType: documentType,
        requestedBy: requestedBy,
        quantity: quantity,
        priority: priority,
        status: status ?? this.status,
        requestDate: requestDate,
        approvalStatus: approvalStatus ?? this.approvalStatus,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'documentName': documentName,
        'documentType': documentType,
        'requestedBy': requestedBy,
        'quantity': quantity,
        'priority': priority,
        'status': status,
        'requestDate': requestDate,
        'approvalStatus': approvalStatus,
      };

  factory PrintJob.fromJson(Map<String, dynamic> json) => PrintJob(
        id: json['id'] as String? ?? '',
        documentName: json['documentName'] as String? ?? '',
        documentType: json['documentType'] as String? ?? '',
        requestedBy: json['requestedBy'] as String? ?? '',
        quantity: json['quantity'] as int? ?? 1,
        priority: json['priority'] as String? ?? 'NORMAL',
        status: json['status'] as String? ?? 'PENDING',
        requestDate: json['requestDate'] as String? ?? '',
        approvalStatus: json['approvalStatus'] as String? ?? 'PENDING',
      );
}

class PrinterResource {
  const PrinterResource({
    required this.id,
    required this.printerName,
    required this.location,
    required this.status,
    required this.tonerLevel,
    required this.paperStock,
  });

  final String id;
  final String printerName;
  final String location;
  final String status;
  final int tonerLevel;
  final int paperStock;

  Map<String, dynamic> toJson() => {
        'id': id,
        'printerName': printerName,
        'location': location,
        'status': status,
        'tonerLevel': tonerLevel,
        'paperStock': paperStock,
      };

  factory PrinterResource.fromJson(Map<String, dynamic> json) => PrinterResource(
        id: json['id'] as String? ?? '',
        printerName: json['printerName'] as String? ?? '',
        location: json['location'] as String? ?? '',
        status: json['status'] as String? ?? 'ONLINE',
        tonerLevel: json['tonerLevel'] as int? ?? 100,
        paperStock: json['paperStock'] as int? ?? 500,
      );
}

class PrintInventoryItem {
  const PrintInventoryItem({
    required this.id,
    required this.itemName,
    required this.itemType,
    required this.quantity,
    required this.reorderLevel,
    required this.unit,
  });

  final String id;
  final String itemName;
  final String itemType;
  final int quantity;
  final int reorderLevel;
  final String unit;

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemName': itemName,
        'itemType': itemType,
        'quantity': quantity,
        'reorderLevel': reorderLevel,
        'unit': unit,
      };

  factory PrintInventoryItem.fromJson(Map<String, dynamic> json) => PrintInventoryItem(
        id: json['id'] as String? ?? '',
        itemName: json['itemName'] as String? ?? '',
        itemType: json['itemType'] as String? ?? '',
        quantity: json['quantity'] as int? ?? 0,
        reorderLevel: json['reorderLevel'] as int? ?? 10,
        unit: json['unit'] as String? ?? 'units',
      );
}

class ScanArchiveRecord {
  const ScanArchiveRecord({
    required this.id,
    required this.documentName,
    required this.documentType,
    required this.scannedBy,
    required this.scanDate,
    required this.archiveLocation,
  });

  final String id;
  final String documentName;
  final String documentType;
  final String scannedBy;
  final String scanDate;
  final String archiveLocation;

  Map<String, dynamic> toJson() => {
        'id': id,
        'documentName': documentName,
        'documentType': documentType,
        'scannedBy': scannedBy,
        'scanDate': scanDate,
        'archiveLocation': archiveLocation,
      };

  factory ScanArchiveRecord.fromJson(Map<String, dynamic> json) => ScanArchiveRecord(
        id: json['id'] as String? ?? '',
        documentName: json['documentName'] as String? ?? '',
        documentType: json['documentType'] as String? ?? '',
        scannedBy: json['scannedBy'] as String? ?? '',
        scanDate: json['scanDate'] as String? ?? '',
        archiveLocation: json['archiveLocation'] as String? ?? '',
      );
}

class PrintLogEntry {
  const PrintLogEntry({
    required this.id,
    required this.documentName,
    required this.requestedBy,
    required this.printedBy,
    required this.quantity,
    required this.printDate,
    required this.documentType,
  });

  final String id;
  final String documentName;
  final String requestedBy;
  final String printedBy;
  final int quantity;
  final String printDate;
  final String documentType;

  Map<String, dynamic> toJson() => {
        'id': id,
        'documentName': documentName,
        'requestedBy': requestedBy,
        'printedBy': printedBy,
        'quantity': quantity,
        'printDate': printDate,
        'documentType': documentType,
      };

  factory PrintLogEntry.fromJson(Map<String, dynamic> json) => PrintLogEntry(
        id: json['id'] as String? ?? '',
        documentName: json['documentName'] as String? ?? '',
        requestedBy: json['requestedBy'] as String? ?? '',
        printedBy: json['printedBy'] as String? ?? '',
        quantity: json['quantity'] as int? ?? 1,
        printDate: json['printDate'] as String? ?? '',
        documentType: json['documentType'] as String? ?? '',
      );
}
