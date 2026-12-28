import 'package:school_erp_server/src/models/printing_officer.dart';

abstract class PrintingOfficerRepository {
  Future<List<PrintJob>> listJobs();
  Future<PrintJob> saveJob(PrintJob record);
  Future<List<PrinterResource>> listPrinters();
  Future<List<PrintInventoryItem>> listInventory();
  Future<List<ScanArchiveRecord>> listScans();
  Future<ScanArchiveRecord> saveScan(ScanArchiveRecord record);
  Future<List<PrintLogEntry>> listLogs();
  Future<PrintLogEntry> saveLog(PrintLogEntry record);
}

class InMemoryPrintingOfficerRepository implements PrintingOfficerRepository {
  static final shared = InMemoryPrintingOfficerRepository();

  static final _jobs = <PrintJob>[];

  static final _printers = <PrinterResource>[];

  static final _inventory = <PrintInventoryItem>[];

  static final _scans = <ScanArchiveRecord>[];

  static final _logs = <PrintLogEntry>[];

  @override
  Future<List<PrintJob>> listJobs() async => List.from(_jobs);
  @override
  Future<PrintJob> saveJob(PrintJob record) async {
    final i = _jobs.indexWhere((j) => j.id == record.id);
    if (i >= 0) _jobs[i] = record; else _jobs.add(record);
    return record;
  }
  @override
  Future<List<PrinterResource>> listPrinters() async => List.from(_printers);
  @override
  Future<List<PrintInventoryItem>> listInventory() async => List.from(_inventory);
  @override
  Future<List<ScanArchiveRecord>> listScans() async => List.from(_scans);
  @override
  Future<ScanArchiveRecord> saveScan(ScanArchiveRecord record) async { _scans.add(record); return record; }
  @override
  Future<List<PrintLogEntry>> listLogs() async => List.from(_logs);
  @override
  Future<PrintLogEntry> saveLog(PrintLogEntry record) async { _logs.add(record); return record; }
}
