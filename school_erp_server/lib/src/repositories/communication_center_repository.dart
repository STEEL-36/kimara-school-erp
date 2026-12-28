import 'package:school_erp_server/src/models/communication_item.dart';

abstract class CommunicationCenterRepository {
  Future<List<CommunicationItem>> listStored({String? schoolId, String? category});
  Future<CommunicationItem> save(CommunicationItem item);
  Future<CommunicationItem?> getById(String id);
  Future<void> markRead(String userId, String itemId);
  Future<bool> isRead(String userId, String itemId);
  Future<void> acknowledge(String userId, String itemId);
  Future<bool> isAcknowledged(String userId, String itemId);
  Future<void> recordAudit({
    required String schoolId,
    required String actorUserId,
    required String actorRole,
    required String action,
    required String detail,
    Map<String, dynamic>? metadata,
  });
  Future<List<Map<String, dynamic>>> listAudit({String? schoolId, int limit = 100});
}

class InMemoryCommunicationCenterRepository implements CommunicationCenterRepository {
  static final shared = InMemoryCommunicationCenterRepository._();
  InMemoryCommunicationCenterRepository._();
  factory InMemoryCommunicationCenterRepository.test() => InMemoryCommunicationCenterRepository._();

  final _items = <String, CommunicationItem>{};
  final _readByUser = <String, Set<String>>{};
  final _ackByUser = <String, Set<String>>{};
  final _audit = <Map<String, dynamic>>[];

  @override
  Future<List<CommunicationItem>> listStored({String? schoolId, String? category}) async {
    return _items.values.where((i) {
      if (schoolId != null && i.schoolId != schoolId) return false;
      if (category != null && i.category != category) return false;
      return true;
    }).toList()
      ..sort((a, b) => (b.createdAt ?? '').compareTo(a.createdAt ?? ''));
  }

  @override
  Future<CommunicationItem> save(CommunicationItem item) async {
    _items[item.id] = item;
    return item;
  }

  @override
  Future<CommunicationItem?> getById(String id) async => _items[id];

  @override
  Future<void> markRead(String userId, String itemId) async {
    _readByUser.putIfAbsent(userId, () => {}).add(itemId);
  }

  @override
  Future<bool> isRead(String userId, String itemId) async =>
      _readByUser[userId]?.contains(itemId) ?? false;

  @override
  Future<void> acknowledge(String userId, String itemId) async {
    _ackByUser.putIfAbsent(userId, () => {}).add(itemId);
    await markRead(userId, itemId);
  }

  @override
  Future<bool> isAcknowledged(String userId, String itemId) async =>
      _ackByUser[userId]?.contains(itemId) ?? false;

  @override
  Future<void> recordAudit({
    required String schoolId,
    required String actorUserId,
    required String actorRole,
    required String action,
    required String detail,
    Map<String, dynamic>? metadata,
  }) async {
    _audit.insert(0, {
      'id': 'cc-aud-${_audit.length + 1}',
      'schoolId': schoolId,
      'actorUserId': actorUserId,
      'actorRole': actorRole,
      'action': action,
      'detail': detail,
      'metadata': metadata ?? {},
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<List<Map<String, dynamic>>> listAudit({String? schoolId, int limit = 100}) async {
    var items = _audit;
    if (schoolId != null) items = items.where((e) => e['schoolId'] == schoolId).toList();
    return items.take(limit).toList();
  }
}
