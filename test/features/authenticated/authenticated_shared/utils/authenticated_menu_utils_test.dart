import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashboi/features/auth/data/models/user_model.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/utils/authenticated_menu_utils.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/authenticated_menu_icon.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/authenticated_permission_menu_list.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/base64_image_widget.dart';
import 'package:pashboi/routes/auth_routes_name.dart';
import 'package:pashboi/routes/public_routes_name.dart';
import 'package:pashboi/shared/menu_card.dart';

void main() {
  test('builds bottom and secondary menus from the API hierarchy', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {
          'MenuId': 445,
          'ParentMenuId': 0,
          'MenuName': 'MFS App Menu',
          'ControllerName': '',
          'Sort': 2,
        },
        {
          'MenuId': 20,
          'ParentMenuId': 445,
          'MenuName': 'Custom section',
          'ControllerName': '',
          'Sort': 3,
        },
        {
          'MenuId': 21,
          'ParentMenuId': 20,
          'MenuName': 'New backend menu',
          'ControllerName': 'New Backend Controller',
          'Sort': 1,
        },
        {
          'MenuId': 30,
          'ParentMenuId': 0,
          'MenuName': 'Unrelated root',
          'ControllerName': '',
          'Sort': 1,
        },
        {
          'MenuId': 31,
          'ParentMenuId': 30,
          'MenuName': 'Unrelated menu',
          'ControllerName': 'Unrelated Controller',
          'Sort': 1,
        },
      ],
    });

    final sections = buildAuthenticatedMenuSections(user);

    expect(sections, hasLength(1));
    expect(sections.single.parent.menuName, 'Custom section');
    expect(sections.single.menus.map((menu) => menu.menuName), [
      'New backend menu',
    ]);
  });

  test('returns child permission menus in backend sort order', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {
          'MenuId': 2,
          'ParentMenuId': 20,
          'MenuName': 'Deposit Later',
          'ControllerName': 'Deposit Later',
          'Sort': 2,
        },
        {
          'MenuId': 1,
          'ParentMenuId': 20,
          'MenuName': 'Deposit Now',
          'ControllerName': 'Deposit Now',
          'Sort': 1,
        },
      ],
    });

    final menus = sortedMenuPermissions(user);

    expect(menus.map((menu) => menu.menuName), [
      'Deposit Now',
      'Deposit Later',
    ]);
    expect(menus.map(routeForMenuPermission), [
      AuthRoutesName.depositNowPage,
      AuthRoutesName.depositLaterPage,
    ]);
  });

  test('maps info menus to their existing application routes', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {
          'MenuName': 'Dependents Account',
          'ControllerName': 'Dependents Account',
        },
        {
          'MenuName': 'Family And Relatives',
          'ControllerName': 'Family And Relatives',
        },
        {'MenuName': 'Surety Status', 'ControllerName': 'Surety Status'},
        {'MenuName': 'DC-Calendar', 'ControllerName': 'DC-Calendar'},
      ],
    });

    expect(sortedMenuPermissions(user).map(routeForMenuPermission), [
      AuthRoutesName.dependentsPage,
      AuthRoutesName.familyAndRelativesPage,
      AuthRoutesName.givenSuretiesPage,
      AuthRoutesName.attendancesPage,
    ]);
  });

  test('maps API menu labels to available routes', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {'MenuName': 'My Accounts'},
        {'MenuName': 'Account List'},
        {'MenuName': 'View Account Details'},
        {'MenuName': 'Account Statement'},
        {
          'MenuName': 'Apply Instant Loan',
          'ControllerName': 'Apply Instant Loan',
        },
        {'MenuName': 'Eligilibility Check'},
        {'MenuName': 'Loan List'},
        {'MenuName': 'Apply for Loan', 'ControllerName': 'Apply for Loan'},
        {
          'MenuName': 'Apply Product Loan',
          'ControllerName': 'Apply Product Loan',
        },
        {'MenuName': 'Change Password', 'ControllerName': 'Change Password'},
        {'MenuName': 'Surety Given to'},
        {'MenuName': 'Project', 'ControllerName': 'Project'},
        {'MenuName': 'Notices', 'ControllerName': 'Notices'},
        {'MenuName': 'Location', 'ControllerName': 'Location'},
      ],
    });

    expect(sortedMenuPermissions(user).map(routeForMenuPermission), [
      AuthRoutesName.myAccountsPage,
      AuthRoutesName.myAccountsPage,
      AuthRoutesName.myAccountsPage,
      AuthRoutesName.myAccountsPage,
      AuthRoutesName.instantLoanTermsConditionPage,
      AuthRoutesName.instantLoanApplicationPage,
      AuthRoutesName.myLoansPage,
      AuthRoutesName.myLoansPage,
      AuthRoutesName.productLoanTermsConditionPage,
      AuthRoutesName.changePasswordPage,
      AuthRoutesName.givenSuretiesPage,
      PublicRoutesName.projectsPage,
      PublicRoutesName.noticesPage,
      PublicRoutesName.serviceCentersPage,
    ]);
  });

  test('maps AGM counter menu names to the counter info page', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {'MenuName': 'Counter', 'ControllerName': 'Counter'},
        {'MenuName': 'AGM Counter Info', 'ControllerName': 'AGM Counter Info'},
        {'MenuName': 'AGM Counter Info'},
      ],
    });

    expect(sortedMenuPermissions(user).map(routeForMenuPermission), [
      AuthRoutesName.agmCounterInfoPage,
      AuthRoutesName.agmCounterInfoPage,
      AuthRoutesName.agmCounterInfoPage,
    ]);
  });

  test('labels the Counter menu as AGM Counter', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {'MenuName': 'Counter', 'ControllerName': 'Counter'},
      ],
    });

    expect(
      menuPermissionLabel(sortedMenuPermissions(user).single),
      'AGM Counter',
    );
  });

  test('maps family, beneficiary, and dependent action menus', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {'MenuName': 'Add Family And Relatives'},
        {'MenuName': 'Add Beneficiary'},
        {
          'MenuName': 'Dependents Account',
          'ControllerName': 'Dependents Account',
        },
        {'MenuName': 'Add Dependent', 'ControllerName': 'Add Dependent'},
      ],
    });

    expect(sortedMenuPermissions(user).map(routeForMenuPermission), [
      AuthRoutesName.addFamilyMemberPage,
      AuthRoutesName.addBeneficiaryPage,
      AuthRoutesName.dependentsPage,
      AuthRoutesName.addOperatingAccountPage,
    ]);
  });

  test('does not invent a route for an unknown dynamic menu', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {
          'MenuName': 'New backend menu',
          'ControllerName': 'New Backend Controller',
        },
      ],
    });

    expect(routeForMenuPermission(sortedMenuPermissions(user).single), isNull);
  });

  testWidgets('keeps API menus enabled even when they have no local route', (
    tester,
  ) async {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {
          'MenuName': 'New backend menu',
          'ControllerName': 'New Backend Controller',
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AuthenticatedPermissionMenuList(authUser: user)),
      ),
    );

    final menuCard = tester.widget<MenuCard>(find.byType(MenuCard));
    expect(menuCard.menuName, 'New backend menu');
    expect(menuCard.isEnabled, isTrue);
    expect(menuCard.onTap, isNotNull);
  });

  testWidgets('renders the API MfsIcon as a base64 menu image', (tester) async {
    const mfsIcon = 'aWNvbg==';
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {
          'MenuName': 'Base64 menu',
          'ControllerName': 'Unknown Controller',
          'MfsIcon': mfsIcon,
        },
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AuthenticatedPermissionMenuList(authUser: user)),
      ),
    );

    final menuIcon = tester.widget<AuthenticatedMenuIcon>(
      find.byType(AuthenticatedMenuIcon),
    );
    expect(menuIcon.base64Icon, mfsIcon);
    expect(find.byType(Base64ImageWidget), findsOneWidget);
  });

  test('uses the dynamic menu name to distinguish shared controllers', () {
    final user = UserModel.fromJson({
      'RolePermissionModelList': [
        {
          'MenuName': 'Apply for Product Loan',
          'ControllerName': 'Apply for Loan',
        },
        {
          'MenuName': 'Apply for Instant Loan',
          'ControllerName': 'Apply for Loan',
        },
      ],
    });

    final menus = sortedMenuPermissions(user);

    expect(menus.map(routeForMenuPermission), [
      AuthRoutesName.productLoanTermsConditionPage,
      AuthRoutesName.instantLoanTermsConditionPage,
    ]);
  });
}
