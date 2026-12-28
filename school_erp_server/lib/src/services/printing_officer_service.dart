import 'package:school_erp_server/src/models/printing_officer.dart';
import 'package:school_erp_server/src/repositories/printing_officer_repository.dart';

class PrintingOfficerService {
  PrintingOfficerService(this._repo);
  final PrintingOfficerRepository _repo;

  Future<Map<String, dynamic>> dashboardOverview() async {
    final jobs = await _repo.listJobs();
    final printers = await _repo.listPrinters();
    final inventory = await _repo.listInventory();

    final pending = jobs.where((j) => j.status == 'PENDING').length;
    final approved = jobs.where((j) => j.status == 'APPROVED').length;
    final completed = jobs.where((j) => j.status == 'COMPLETED').length;
    final failed = jobs.where((j) => j.status == 'FAILED').length;
    final lowStock = inventory.where((i) => i.quantity <= i.reorderLevel).length;
    final offlinePrinters = printers.where((p) => p.status != 'ONLINE').length;

    final alerts = <Map<String, dynamic>>[];
    if (lowStock > 0) alerts.add({'title': '$lowStock supply item(s) below reorder level', 'type': 'INVENTORY', 'priority': 'HIGH'});
    if (offlinePrinters > 0) alerts.add({'title': '$offlinePrinters printer(s) offline or in maintenance', 'type': 'PRINTER', 'priority': 'HIGH'});
    if (failed > 0) alerts.add({'title': '$failed failed print job(s) need attention', 'type': 'PRINT_JOB', 'priority': 'MEDIUM'});
    if (approved > 0) alerts.add({'title': '$approved approved job(s) ready to print', 'type': 'QUEUE', 'priority': 'MEDIUM'});

    return {
      'printQueue': {'pending': pending, 'approved': approved, 'completed': completed, 'failed': failed},
      'resourceStatus': {
        'printersOnline': printers.where((p) => p.status == 'ONLINE').length,
        'printersTotal': printers.length,
        'lowStockItems': lowStock,
        'avgTonerLevel': printers.isEmpty ? 0 : (printers.map((p) => p.tonerLevel).reduce((a, b) => a + b) / printers.length).round(),
      },
      'alerts': alerts,
      'notifications': alerts,
      'printers': printers.map((p) => p.toJson()).toList(),
    };
  }

  Future<List<PrintJob>> listJobs({String? status}) async {
    final jobs = await _repo.listJobs();
    if (status == null) return jobs;
    return jobs.where((j) => j.status == status).toList();
  }

  Future<PrintJob> completeJob(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listJobs();
    final current = items.firstWhere((j) => j.id == id, orElse: () => throw StateError('Job not found'));
    final updated = current.copyWith(status: body['status'] as String? ?? 'COMPLETED');
    await _repo.saveJob(updated);
    await _repo.saveLog(PrintLogEntry(
      id: 'pl-${DateTime.now().millisecondsSinceEpoch}',
      documentName: updated.documentName,
      requestedBy: updated.requestedBy,
      printedBy: body['printedBy'] as String? ?? 'Printing Officer',
      quantity: updated.quantity,
      printDate: DateTime.now().toIso8601String(),
      documentType: updated.documentType,
    ));
    return updated;
  }

  Future<PrintJob> markJobFailed(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listJobs();
    final current = items.firstWhere((j) => j.id == id, orElse: () => throw StateError('Job not found'));
    return _repo.saveJob(current.copyWith(status: 'FAILED'));
  }

  Future<List<PrinterResource>> listPrinters() => _repo.listPrinters();
  Future<List<PrintInventoryItem>> listInventory() => _repo.listInventory();
  Future<List<ScanArchiveRecord>> listScans() => _repo.listScans();

  Future<ScanArchiveRecord> archiveScan(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveScan(ScanArchiveRecord.fromJson({
      ...body,
      'id': id,
      'scannedBy': body['scannedBy'] ?? 'Printing Officer',
      'scanDate': body['scanDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<PrintLogEntry>> listLogs() => _repo.listLogs();

  Future<Map<String, dynamic>> reports() async {
    final jobs = await _repo.listJobs();
    final logs = await _repo.listLogs();
    final scans = await _repo.listScans();
    return {
      'printJobSummary': {
        'total': jobs.length,
        'examPapers': jobs.where((j) => j.documentType == 'EXAM_PAPER').length,
        'reportCards': jobs.where((j) => j.documentType == 'REPORT_CARD').length,
        'certificates': jobs.where((j) => j.documentType == 'CERTIFICATE').length,
      },
      'printLogs': logs.map((l) => l.toJson()).toList(),
      'scanArchive': scans.map((s) => s.toJson()).toList(),
    };
  }
}
