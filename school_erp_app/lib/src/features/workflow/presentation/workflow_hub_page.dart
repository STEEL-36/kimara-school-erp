import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/shared/presentation/fedena_submodule_hub_page.dart';

class WorkflowHubPage extends StatelessWidget {
  const WorkflowHubPage({super.key});

  @override
  Widget build(BuildContext context) => const FedenaSubmoduleHubPage(area: FedenaSubmoduleAreas.workflow);
}
