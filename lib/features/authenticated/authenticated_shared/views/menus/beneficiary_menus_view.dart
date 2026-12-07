import 'package:flutter/material.dart';
import 'package:pashboi/features/auth/domain/entities/user_entity.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/authenticated_permission_menu_list.dart';

class BeneficiaryMenusView extends StatelessWidget {
  const BeneficiaryMenusView({super.key, required this.authUser});

  final UserEntity authUser;

  @override
  Widget build(BuildContext context) =>
      AuthenticatedPermissionMenuList(authUser: authUser);
}
