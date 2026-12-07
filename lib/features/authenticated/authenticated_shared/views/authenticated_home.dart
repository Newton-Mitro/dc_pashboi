import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:pashboi/core/extensions/app_context.dart';
import 'package:pashboi/core/injection.dart';
import 'package:pashboi/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/utils/authenticated_menu_utils.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/bloc/authenticated_home_bloc.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/authenticated_bottom_sheet.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/authenticated_menu_icon.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/authenticated_permission_menu_list.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/base64_image_widget.dart';
import 'package:pashboi/features/authenticated/cards/presentation/pages/bloc/debit_card_bloc.dart';
import 'package:pashboi/routes/auth_routes_name.dart';
import 'package:pashboi/routes/public_routes_name.dart';
import 'package:pashboi/shared/widgets/page_container.dart';
import 'package:pashboi/shared/widgets/app_network_image.dart';
import 'package:pashboi/shared/widgets/app_dialog.dart';
import 'package:pashboi/shared/widgets/language_switch/language_switch.dart';
import 'package:pashboi/shared/widgets/theme_selector/bloc/theme_selector_bloc.dart';
import 'package:pashboi/shared/widgets/theme_selector/theme_selector.dart';
import 'package:r_nav_n_sheet/r_nav_n_sheet.dart';

class AuthenticatedHome extends StatefulWidget {
  const AuthenticatedHome({super.key});

  @override
  State<AuthenticatedHome> createState() => _AuthenticatedHomeState();
}

class _AuthenticatedHomeState extends State<AuthenticatedHome> {
  int _previousPage = 0;

  @override
  void initState() {
    super.initState();
    context.read<DebitCardBloc>().add(DebitCardLoad());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<AuthenticatedHomeBloc>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState is UnAuthenticated) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              PublicRoutesName.landingPage,
              (_) => false,
            );
          }
        },
        child: BlocBuilder<AuthenticatedHomeBloc, AuthenticatedHomeState>(
          builder: (context, authHomeState) {
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (bool didPop, Object? result) async {
                if (!didPop) {
                  await showDialog(
                    context: context,
                    builder:
                        (_) => AppDialog(
                          title: Locales.string(context, 'logout_page_title'),
                          content: Locales.string(
                            context,
                            'logout_page_message',
                          ),
                          icon: const Icon(Icons.logout, size: 40),
                          onPositiveButtonTap: () {
                            Navigator.of(context).pop();
                            context.read<AuthBloc>().add(LogoutRequested());
                          },
                          negativeButtonLabel: Locales.string(
                            context,
                            'logout_page_no_button',
                          ),
                          positiveButtonLabel: Locales.string(
                            context,
                            'logout_page_yes_button',
                          ),
                        ),
                  );
                }
              },
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, authState) {
                  if (authState is! Authenticated) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final user = authState.authUser.user;
                  final sections = buildAuthenticatedMenuSections(user);
                  final List<Map<String, dynamic>> menuItems = List.generate(
                    sections.length,
                    (index) {
                      final menu = sections[index].parent;
                      return {
                        'iconData': menuIconFallback,
                        'mfsIcon': menu.mfsIcon,
                        'label': menuPermissionLabel(menu),
                        'index': index,
                      };
                    },
                  );
                  final menuViews =
                      sections
                          .map(
                            (section) => AuthenticatedPermissionMenuList(
                              authUser: user.copyWith(
                                rolePermissions: section.menus,
                              ),
                            ),
                          )
                          .toList();
                  final requestedPage =
                      authHomeState is PageChangedState
                          ? authHomeState.selectedPage
                          : (authHomeState is AuthenticatedHomeInitial
                              ? authHomeState.selectedPage
                              : 0);
                  final selectedPage =
                      requestedPage < menuItems.length ? requestedPage : 0;
                  final isForward = selectedPage >= _previousPage;
                  _previousPage = selectedPage;

                  return Scaffold(
                    appBar: AppBar(
                      title: Text(
                        menuItems.isEmpty
                            ? ''
                            : menuItems[selectedPage]['label'],
                      ),
                      automaticallyImplyLeading: false,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      elevation: 4,
                      actions: [
                        const ThemeSelector(),
                        const LanguageSwitch(),
                        const SizedBox(width: 10),
                        BlocBuilder<ThemeSelectorBloc, ThemeSelectorState>(
                          builder: (context, state) {
                            return PopupMenuButton<int>(
                              offset: const Offset(0, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onSelected: (value) async {
                                if (value == 0) {
                                  unawaited(
                                    Navigator.pushNamed(
                                      context,
                                      AuthRoutesName.profilePage,
                                    ),
                                  );
                                } else if (value == 1) {
                                  unawaited(
                                    Navigator.pushNamed(
                                      context,
                                      AuthRoutesName.changePasswordPage,
                                    ),
                                  );
                                } else if (value == 2) {
                                  await showDialog(
                                    context: context,
                                    builder:
                                        (_) => AppDialog(
                                          title: Locales.string(
                                            context,
                                            'logout_page_title',
                                          ),
                                          content: Locales.string(
                                            context,
                                            'logout_page_message',
                                          ),
                                          icon: const Icon(
                                            Icons.logout,
                                            size: 40,
                                          ),
                                          onPositiveButtonTap:
                                              () => context
                                                  .read<AuthBloc>()
                                                  .add(LogoutRequested()),
                                          positiveButtonLabel: Locales.string(
                                            context,
                                            'logout_page_yes_button',
                                          ),
                                          negativeButtonLabel: Locales.string(
                                            context,
                                            'logout_page_no_button',
                                          ),
                                        ),
                                  );
                                }
                              },
                              itemBuilder:
                                  (context) => [
                                    PopupMenuItem(
                                      value: 0,
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.person,
                                            size: 20,
                                            color:
                                                context
                                                    .theme
                                                    .colorScheme
                                                    .onSurface,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            Locales.string(
                                              context,
                                              'tool_profile_menu',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 1,
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.lock_open_rounded,
                                            size: 20,
                                            color:
                                                context
                                                    .theme
                                                    .colorScheme
                                                    .onSurface,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            Locales.string(
                                              context,
                                              'tool_change_password_menu',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      enabled: false,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: Divider(
                                        color:
                                            context
                                                .theme
                                                .colorScheme
                                                .outlineVariant,
                                        thickness: 1.2,
                                        height: 8,
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 2,
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.logout,
                                            size: 20,
                                            color:
                                                context
                                                    .theme
                                                    .colorScheme
                                                    .onSurface,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            Locales.string(
                                              context,
                                              'tool_logout_menu',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          context.theme.colorScheme.onPrimary,
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child:
                                        user.userPicture != null &&
                                                user.userPicture!.isNotEmpty
                                            ? Base64ImageWidget(
                                              base64String: user.userPicture!,
                                              cacheSize: 80,
                                              placeholder: Icon(
                                                Icons.person,
                                                color:
                                                    context
                                                        .theme
                                                        .colorScheme
                                                        .onPrimary,
                                              ),
                                            )
                                            : AppNetworkImage(
                                              url:
                                                  'https://img.freepik.com/free-vector/illustration-businessman_53876-5856.jpg',
                                              fit: BoxFit.cover,
                                              cacheWidth:
                                                  (40 *
                                                          MediaQuery.devicePixelRatioOf(
                                                            context,
                                                          ))
                                                      .round(),
                                              cacheHeight:
                                                  (40 *
                                                          MediaQuery.devicePixelRatioOf(
                                                            context,
                                                          ))
                                                      .round(),
                                              errorWidget: Icon(
                                                Icons.person,
                                                color:
                                                    context
                                                        .theme
                                                        .colorScheme
                                                        .onPrimary,
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    body: Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewPadding.bottom,
                      ),
                      child:
                          menuViews.isEmpty
                              ? const SizedBox.shrink()
                              : AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (child, animation) {
                                  final offsetTween = Tween<Offset>(
                                    begin:
                                        isForward
                                            ? const Offset(1, 0)
                                            : const Offset(-1, 0),
                                    end: Offset.zero,
                                  );
                                  return SlideTransition(
                                    position: offsetTween.animate(animation),
                                    child: child,
                                  );
                                },
                                child: KeyedSubtree(
                                  key: ValueKey<int>(selectedPage),
                                  child: PageContainer(
                                    child: menuViews[selectedPage],
                                  ),
                                ),
                              ),
                    ),
                    bottomNavigationBar:
                        menuItems.isEmpty
                            ? null
                            : SafeArea(
                              top: false,
                              bottom: true,
                              child:
                                  menuItems.length == 1
                                      ? Container(
                                        height: 56,
                                        color:
                                            context.theme.colorScheme.primary,
                                        child: InkWell(
                                          onTap: () {
                                            context
                                                .read<AuthenticatedHomeBloc>()
                                                .add(const ChangePageEvent(0));
                                          },
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              AuthenticatedMenuIcon(
                                                base64Icon:
                                                    menuItems.single['mfsIcon']
                                                        as String?,
                                                fallbackIcon:
                                                    menuItems.single['iconData']
                                                        as IconData,
                                                color:
                                                    context
                                                        .theme
                                                        .colorScheme
                                                        .onPrimary,
                                                size: 24,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                menuItems.single['label']
                                                    as String,
                                                style: context
                                                    .theme
                                                    .textTheme
                                                    .labelMedium
                                                    ?.copyWith(
                                                      color:
                                                          context
                                                              .theme
                                                              .colorScheme
                                                              .onPrimary,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                      : RNavNSheet(
                                        onTap: (index) {
                                          if (index < menuItems.length) {
                                            context
                                                .read<AuthenticatedHomeBloc>()
                                                .add(ChangePageEvent(index));
                                          }
                                        },
                                        initialSelectedIndex: 0,
                                        backgroundColor:
                                            context.theme.colorScheme.primary,
                                        borderColors: [
                                          context.theme.colorScheme.primary,
                                          context.theme.colorScheme.secondary,
                                          context.theme.colorScheme.primary,
                                        ],
                                        sheetOpenIcon: FontAwesomeIcons.listUl,
                                        sheetCloseIcon: FontAwesomeIcons.cross,
                                        sheetOpenIconColor:
                                            context.theme.colorScheme.primary,
                                        sheetOpenIconBoxColor:
                                            context.theme.colorScheme.onPrimary,
                                        unselectedItemColor: context
                                            .theme
                                            .colorScheme
                                            .onPrimary
                                            .withAlpha(120),
                                        selectedItemColor:
                                            context.theme.colorScheme.onPrimary,
                                        sheet: AuthenticatedBottomSheet(
                                          menuItems: menuItems,
                                        ),
                                        items:
                                            menuItems
                                                .take(4)
                                                .map(
                                                  (item) => RNavItem(
                                                    icon:
                                                        item['iconData']
                                                            as IconData,
                                                    label: item['label'],
                                                  ),
                                                )
                                                .toList(),
                                      ),
                            ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
