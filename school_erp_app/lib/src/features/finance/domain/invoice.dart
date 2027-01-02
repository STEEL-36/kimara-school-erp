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

  double get balance => (amountDue - amountPaid).clamp(0.0, double.infinity);
}
