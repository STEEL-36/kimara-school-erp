import 'package:flutter/material.dart';
import 'package:school_erp_app/src/config/modules/module_configs.dart';
import 'package:school_erp_app/src/shared/presentation/module_feature_page.dart';

class HealthPage extends StatelessWidget {
  const HealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFeaturePage(config: ModuleConfigs.health);
  }
}
