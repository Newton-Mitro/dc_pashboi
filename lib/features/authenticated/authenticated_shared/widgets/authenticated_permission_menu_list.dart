import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:pashboi/features/auth/domain/entities/user_entity.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/utils/authenticated_menu_utils.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/authenticated_menu_icon.dart';
import 'package:pashboi/shared/menu_card.dart';

class AuthenticatedPermissionMenuList extends StatelessWidget {
  const AuthenticatedPermissionMenuList({super.key, required this.authUser});

  final UserEntity authUser;

  @override
  Widget build(BuildContext context) {
    final menus = sortedMenuPermissions(authUser);
    final iconColor = Theme.of(context).colorScheme.onPrimary;

    return SafeArea(
      child: ListView.separated(
        itemCount: menus.length,
        padding: const EdgeInsets.all(12),
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final menu = menus[index];
          final route = routeForMenuPermission(menu);

          return MenuCard(
            icon: AuthenticatedMenuIcon(
              base64Icon: menu.mfsIcon,
              fallbackIcon: menuIconFallback,
              color: iconColor,
              size: 30,
            ),
            menuName: menuPermissionLabel(menu),
            onTap: () {
              if (route != null) {
                Navigator.pushNamed(context, route);
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    Locales.string(
                      context,
                      'authenticated_menu_route_unavailable',
                    ),
                  ),
                ),
              );
            },
            isEnabled: true,
          );
        },
      ),
    );
  }
}
