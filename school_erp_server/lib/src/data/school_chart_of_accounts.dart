/// Standard school chart of accounts seeded per school.
class SchoolChartOfAccounts {
  SchoolChartOfAccounts._();

  static const seed = <Map<String, dynamic>>[
    {'code': '1000', 'name': 'Cash on hand', 'type': 'ASSET', 'normalBalance': 'DEBIT'},
    {'code': '1100', 'name': 'Bank account', 'type': 'ASSET', 'normalBalance': 'DEBIT'},
    {'code': '1110', 'name': 'M-Pesa float', 'type': 'ASSET', 'normalBalance': 'DEBIT'},
    {'code': '1200', 'name': 'Accounts receivable — fees', 'type': 'ASSET', 'normalBalance': 'DEBIT'},
    {'code': '2100', 'name': 'Accounts payable', 'type': 'LIABILITY', 'normalBalance': 'CREDIT'},
    {'code': '2200', 'name': 'Statutory payables', 'type': 'LIABILITY', 'normalBalance': 'CREDIT'},
    {'code': '3100', 'name': 'Retained earnings', 'type': 'EQUITY', 'normalBalance': 'CREDIT'},
    {'code': '4100', 'name': 'Tuition & fee income', 'type': 'INCOME', 'normalBalance': 'CREDIT'},
    {'code': '4200', 'name': 'Other income', 'type': 'INCOME', 'normalBalance': 'CREDIT'},
    {'code': '5100', 'name': 'Operating expenses', 'type': 'EXPENSE', 'normalBalance': 'DEBIT'},
    {'code': '5200', 'name': 'Transport expenses', 'type': 'EXPENSE', 'normalBalance': 'DEBIT'},
    {'code': '5300', 'name': 'Boarding expenses', 'type': 'EXPENSE', 'normalBalance': 'DEBIT'},
    {'code': '6100', 'name': 'Salary expense', 'type': 'EXPENSE', 'normalBalance': 'DEBIT'},
  ];

  /// Cash/bank account for payment method.
  static String cashAccountForMethod(String method) {
    switch (method.toUpperCase()) {
      case 'CASH':
        return '1000';
      case 'MPESA':
      case 'M-PESA':
        return '1110';
      case 'BANK':
      case 'TRANSFER':
      case 'CHEQUE':
        return '1100';
      default:
        return '1100';
    }
  }

  static const feeIncomeAccount = '4100';
  static const salaryExpenseAccount = '6100';
  static const statutoryPayableAccount = '2200';
  static const bankAccount = '1100';
}
