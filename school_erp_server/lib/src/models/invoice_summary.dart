class InvoiceSummary {
  InvoiceSummary({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.invoiceNo,
    required this.amountDue,
    required this.amountPaid,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String invoiceNo;
  final double amountDue;
  final double amountPaid;
  final String status;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'invoiceNo': invoiceNo,
      'amountDue': amountDue,
      'amountPaid': amountPaid,
      'status': status,
    };
  }
}
