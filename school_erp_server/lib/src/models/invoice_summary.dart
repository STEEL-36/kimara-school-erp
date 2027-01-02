class InvoiceSummary {
  InvoiceSummary({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.invoiceNo,
    required this.amountDue,
    required this.amountPaid,
    required this.status,
    this.bankControlNumber,
    this.dueDate,
    this.admissionNo,
    this.studentType,
    this.feeCategory,
    this.installmentLabel,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String invoiceNo;
  final double amountDue;
  final double amountPaid;
  final String status;
  final String? bankControlNumber;
  final String? dueDate;
  final String? admissionNo;
  final String? studentType;
  final String? feeCategory;
  final String? installmentLabel;

  InvoiceSummary copyWith({
    double? amountDue,
    double? amountPaid,
    String? status,
    String? bankControlNumber,
    String? dueDate,
    String? admissionNo,
    String? studentType,
    String? feeCategory,
    String? installmentLabel,
  }) {
    return InvoiceSummary(
      id: id,
      studentId: studentId,
      studentName: studentName,
      invoiceNo: invoiceNo,
      amountDue: amountDue ?? this.amountDue,
      amountPaid: amountPaid ?? this.amountPaid,
      status: status ?? this.status,
      bankControlNumber: bankControlNumber ?? this.bankControlNumber,
      dueDate: dueDate ?? this.dueDate,
      admissionNo: admissionNo ?? this.admissionNo,
      studentType: studentType ?? this.studentType,
      feeCategory: feeCategory ?? this.feeCategory,
      installmentLabel: installmentLabel ?? this.installmentLabel,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'invoiceNo': invoiceNo,
      'amountDue': amountDue,
      'amountPaid': amountPaid,
      'status': status,
      if (bankControlNumber != null && bankControlNumber!.isNotEmpty)
        'bankControlNumber': bankControlNumber,
      if (dueDate != null && dueDate!.isNotEmpty) 'dueDate': dueDate,
      if (admissionNo != null && admissionNo!.isNotEmpty) 'admissionNo': admissionNo,
      if (studentType != null && studentType!.isNotEmpty) 'studentType': studentType,
      if (feeCategory != null && feeCategory!.isNotEmpty) 'feeCategory': feeCategory,
      if (installmentLabel != null && installmentLabel!.isNotEmpty)
        'installmentLabel': installmentLabel,
    };
  }
}
