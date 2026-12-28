/// Tanzania-oriented payroll calculation (PAYE, NSSF, HESLB, SDL, WCF).
class HrPayrollEngine {
  PayslipCalculation calculate({
    required String employeeId,
    required String employeeName,
    required String employeeNumber,
    required double basicSalary,
    double housingAllowance = 0,
    double transportAllowance = 0,
    double responsibilityAllowance = 0,
    double overtime = 0,
    double bonus = 0,
    List<StaffLoanDeduction> activeLoans = const [],
    double otherDeductions = 0,
    bool hasHeslbLoan = false,
  }) {
    final earnings = <String, double>{
      'basicSalary': basicSalary,
      if (housingAllowance > 0) 'housingAllowance': housingAllowance,
      if (transportAllowance > 0) 'transportAllowance': transportAllowance,
      if (responsibilityAllowance > 0) 'responsibilityAllowance': responsibilityAllowance,
      if (overtime > 0) 'overtime': overtime,
      if (bonus > 0) 'bonus': bonus,
    };

    final gross = earnings.values.fold<double>(0, (s, v) => s + v);

    final paye = _calculatePaye(gross);
    final nssf = gross * 0.10;
    final pension = gross * 0.05;
    final heslb = hasHeslbLoan ? basicSalary * 0.15 : 0.0;
    final sdl = gross * 0.035;
    final wcf = gross * 0.005;
    final nssfEmployer = gross * 0.10;
    var loanTotal = 0.0;
    final loanLines = <String, double>{};
    for (final loan in activeLoans) {
      final d = loan.monthlyDeduction.clamp(0, loan.balance).toDouble();
      loanLines['loan_${loan.loanId}'] = d;
      loanTotal += d;
    }

    final deductions = <String, double>{
      'paye': paye,
      'nssf': nssf,
      'pension': pension,
      if (heslb > 0) 'heslb': heslb,
      if (loanTotal > 0) 'loanRepayments': loanTotal,
      if (otherDeductions > 0) 'otherDeductions': otherDeductions,
      ...loanLines,
    };

    final employerContributions = <String, double>{
      'sdl': sdl,
      'wcf': wcf,
      'nssfEmployer': nssfEmployer,
    };

    final totalDeductions = deductions.values.fold<double>(0, (s, v) => s + v);
    final net = gross - totalDeductions;

    return PayslipCalculation(
      employeeId: employeeId,
      employeeName: employeeName,
      employeeNumber: employeeNumber,
      earnings: earnings,
      deductions: deductions,
      employerContributions: employerContributions,
      grossSalary: gross,
      netSalary: net,
    );
  }

  double _calculatePaye(double gross) {
    if (gross <= 270000) return 0;
    if (gross <= 520000) return (gross - 270000) * 0.08;
    if (gross <= 760000) return 20000 + (gross - 520000) * 0.20;
    if (gross <= 1000000) return 68000 + (gross - 760000) * 0.25;
    return 128000 + (gross - 1000000) * 0.30;
  }
}

class StaffLoanDeduction {
  const StaffLoanDeduction({required this.loanId, required this.balance, required this.monthlyDeduction});
  final String loanId;
  final double balance;
  final double monthlyDeduction;
}

class PayslipCalculation {
  const PayslipCalculation({
    required this.employeeId,
    required this.employeeName,
    required this.employeeNumber,
    required this.earnings,
    required this.deductions,
    this.employerContributions = const {},
    required this.grossSalary,
    required this.netSalary,
  });

  final String employeeId;
  final String employeeName;
  final String employeeNumber;
  final Map<String, double> earnings;
  final Map<String, double> deductions;
  final Map<String, double> employerContributions;
  final double grossSalary;
  final double netSalary;
}
