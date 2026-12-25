import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/adaptive_ui/adaptive_ui.dart';

/// Maps declarative module icon names (from metadata / store JSON) to native
/// Material 3 or Cupertino icons without coupling modules to Flutter widgets.
IconData resolveModuleIcon(BuildContext context, String iconName) {
  final cupertino = isCupertino(context);
  return switch (iconName) {
    'monetization_on' =>
      cupertino ? CupertinoIcons.money_euro_circle : Icons.monetization_on_outlined,
    'account_balance' =>
      cupertino ? CupertinoIcons.building_2_fill : Icons.account_balance_outlined,
    'public' => cupertino ? CupertinoIcons.globe : Icons.public_outlined,
    'payments' => cupertino ? CupertinoIcons.creditcard : Icons.payments_outlined,
    'local_post_office' =>
      cupertino ? CupertinoIcons.mail : Icons.local_post_office_outlined,
    _ => cupertino ? CupertinoIcons.square_grid_2x2 : Icons.extension_outlined,
  };
}
