import 'package:school_erp_server/src/services/hr_payroll_engine.dart';
import 'package:test/test.dart';

void main() {
  test('calculates gross and net with statutory deductions', () {
    final engine = HrPayrollEngine();
    final result = engine.calculate(
      employeeId: 'emp-1',
      employeeName: 'Test User',
      employeeNumber: 'EMP-001',
      basicSalary: 1200000,
      housingAllowance: 200000,
      transportAllowance: 150000,
    );
    expect(result.grossSalary, 1550000);
    expect(result.deductions.containsKey('paye'), isTrue);
    expect(result.deductions.containsKey('nssf'), isTrue);
    expect(result.netSalary, lessThan(result.grossSalary));
  });
}
