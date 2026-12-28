import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/shared/presentation/fedena_submodule_hub_page.dart';

class FinanceHubPage extends StatelessWidget {
  const FinanceHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FedenaSubmoduleHubPage(area: FedenaSubmoduleAreas.finance);
  }
}
