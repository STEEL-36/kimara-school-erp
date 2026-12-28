import 'package:flutter/material.dart';
import 'package:school_erp_app/src/design_system/premium_data_table.dart';

/// Enterprise data table with search, pagination, and responsive cards.
class ErpDataTable extends StatelessWidget {
  const ErpDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.emptyMessage = 'No records found',
    this.searchHint = 'Search records…',
    this.onRowTap,
    this.statusColumnIndex,
  });

  final List<String> columns;
  final List<List<String>> rows;
  final String emptyMessage;
  final String searchHint;
  final void Function(int index)? onRowTap;
  final int? statusColumnIndex;

  @override
  Widget build(BuildContext context) {
    return PremiumDataTable(
      columns: columns,
      rows: rows,
      emptyMessage: emptyMessage,
      searchHint: searchHint,
      onRowTap: onRowTap,
      statusColumnIndex: statusColumnIndex,
    );
  }
}
