import 'package:school_erp_server/src/models/printing_officer.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/printing_officer_repository.dart';

class CatalogPrintingOfficerRepository implements PrintingOfficerRepository {
  CatalogPrintingOfficerRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemoryPrintingOfficerRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<List<PrintJob>> listJobs() => catalogList(
        store: _r('print-jobs'),
        schoolId: schoolId,
        fallback: _mem.listJobs,
        fromJson: PrintJob.fromJson,
      );

  @override
  Future<PrintJob> saveJob(PrintJob record) => catalogSave(
        store: _r('print-jobs'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<PrinterResource>> listPrinters() => catalogList(
        store: _r('print-printers'),
        schoolId: schoolId,
        fallback: _mem.listPrinters,
        fromJson: PrinterResource.fromJson,
      );

  @override
  Future<List<PrintInventoryItem>> listInventory() => catalogList(
        store: _r('print-inventory'),
        schoolId: schoolId,
        fallback: _mem.listInventory,
        fromJson: PrintInventoryItem.fromJson,
      );

  @override
  Future<List<ScanArchiveRecord>> listScans() => catalogList(
        store: _r('print-scans'),
        schoolId: schoolId,
        fallback: _mem.listScans,
        fromJson: ScanArchiveRecord.fromJson,
      );

  @override
  Future<ScanArchiveRecord> saveScan(ScanArchiveRecord record) => catalogSave(
        store: _r('print-scans'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<PrintLogEntry>> listLogs() => catalogList(
        store: _r('print-logs'),
        schoolId: schoolId,
        fallback: _mem.listLogs,
        fromJson: PrintLogEntry.fromJson,
      );

  @override
  Future<PrintLogEntry> saveLog(PrintLogEntry record) => catalogSave(
        store: _r('print-logs'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );
}
