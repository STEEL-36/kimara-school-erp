class Invoice {
  const Invoice({
    required this.id,
    this.studentId = '',
    required this.studentName,
    required this.invoiceNo,
    required this.amountDue,
    required this.amountPaid,
    required this.status,
    this.bankControlNumber,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String invoiceNo;
  final double amountDue;
  final double amountPaid;
  final String status;
  final String? bankControlNumber;
}
