import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';

/// Blocks academic writes when the active/open term is locked or closed.
class AcademicTermGuard {
  const AcademicTermGuard(this._repository);

  final AcademicStructureRepository _repository;

  Future<void> assertTermWritable({String? termName}) async {
    final year = await _repository.getActiveYear();
    if (year == null || year.terms.isEmpty) return;

    final term = termName != null && termName.isNotEmpty
        ? year.terms.where((t) => t.name == termName).firstOrNull
        : year.terms.where((t) => t.status == 'OPEN').firstOrNull ?? year.terms.last;

    if (term == null) return;
    final status = term.status.toUpperCase();
    if (status == 'LOCKED' || status == 'CLOSED') {
      throw StateError('Term "${term.name}" is $status — academic changes are not allowed');
    }
  }
}
