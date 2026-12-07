import 'package:flutter/material.dart';
import 'package:pashboi/features/auth/domain/entities/role_permission_entity.dart';
import 'package:pashboi/features/auth/domain/entities/user_entity.dart';
import 'package:pashboi/routes/auth_routes_name.dart';
import 'package:pashboi/routes/public_routes_name.dart';

const int mfsAppMenuId = 445;

class AuthenticatedMenuSection {
  const AuthenticatedMenuSection({required this.parent, required this.menus});

  final RolePermissionEntity parent;
  final List<RolePermissionEntity> menus;
}

List<AuthenticatedMenuSection> buildAuthenticatedMenuSections(UserEntity user) {
  final childrenByParentId = <int, List<RolePermissionEntity>>{};
  for (final permission in user.rolePermissions) {
    childrenByParentId
        .putIfAbsent(permission.parentMenuId, () => [])
        .add(permission);
  }
  for (final entry in childrenByParentId.entries.toList()) {
    childrenByParentId[entry.key] = _sortBySort(entry.value);
  }

  final roots = _sortBySort(
    user.rolePermissions.where(
      (permission) => permission.parentMenuId == mfsAppMenuId,
    ),
  );
  return roots
      .map(
        (root) => AuthenticatedMenuSection(
          parent: root,
          menus: childrenByParentId[root.menuId] ?? [root],
        ),
      )
      .toList();
}

List<RolePermissionEntity> sortedMenuPermissions(UserEntity user) {
  return _sortBySort(user.rolePermissions);
}

String menuPermissionLabel(RolePermissionEntity permission) {
  if (permission.menuName.trim().isNotEmpty) return permission.menuName;
  if (permission.controllerName.trim().isNotEmpty) {
    return permission.controllerName;
  }
  return 'Menu ${permission.menuId}';
}

const IconData menuIconFallback = Icons.grid_view_rounded;

String? routeForMenuPermission(RolePermissionEntity permission) {
  final controllerName = _normalize(permission.controllerName);
  final menuName = _normalize(permission.menuName);
  final routeKey = controllerName.isEmpty ? menuName : controllerName;

  return switch (routeKey) {
    'me' =>
      menuName.contains('surety') || menuName.contains('sureties')
          ? AuthRoutesName.givenSuretiesPage
          : AuthRoutesName.profilePage,
    'cards' => AuthRoutesName.cardPage,
    'counter' ||
    'agmcounter' ||
    'agmcounterinfo' ||
    'agmcounterinformation' => AuthRoutesName.agmCounterInfoPage,
    'accounts' ||
    'myaccounts' ||
    'accountlist' ||
    'viewaccountdetails' ||
    'accountstatement' => AuthRoutesName.myAccountsPage,
    'openanaccount' => AuthRoutesName.openableAccountsPage,
    'loans' || 'myloans' || 'loanlist' => AuthRoutesName.myLoansPage,
    'applyforloan' when menuName.contains('product') =>
      AuthRoutesName.productLoanTermsConditionPage,
    'applyforloan' when menuName.contains('instant') =>
      AuthRoutesName.instantLoanTermsConditionPage,
    'applyforloan' => AuthRoutesName.myLoansPage,
    'applyproductloan' => AuthRoutesName.productLoanTermsConditionPage,
    'applyinstantloan' => AuthRoutesName.instantLoanTermsConditionPage,
    'eligibilitycheck' ||
    'eligilibilitycheck' => AuthRoutesName.instantLoanApplicationPage,
    'depositnow' => AuthRoutesName.depositNowPage,
    'depositfrombkash' => AuthRoutesName.depositFromBkashPage,
    'depositlater' => AuthRoutesName.depositLaterPage,
    'depositrequeststatus' => AuthRoutesName.depositRequestStatusPage,
    'transferwithindhakacredit' => AuthRoutesName.internalTransferPage,
    'transfertobkash' => AuthRoutesName.transferToBkashPage,
    'banktodhakacredit' => AuthRoutesName.bankToDcTransferPage,
    'transferrequeststatus' => AuthRoutesName.bankToDcTransferStatusPage,
    'throughatm' => AuthRoutesName.withdrawlQrPage,
    'payment' => AuthRoutesName.paymentPage,
    'listfamilyandrelatives' => AuthRoutesName.familyAndRelativesPage,
    'addfamilyandrelatives' => AuthRoutesName.addFamilyMemberPage,
    'beneficiaries' => AuthRoutesName.beneficiariesPage,
    'addbeneficiary' => AuthRoutesName.addBeneficiaryPage,
    'dependents' => AuthRoutesName.dependentsPage,
    'adddependent' => AuthRoutesName.addOperatingAccountPage,
    'myinfo' => AuthRoutesName.employeeProfile,
    'leaveapplication' => AuthRoutesName.leaveInformation,
    'fallbackacceptance' => AuthRoutesName.fallbackAcceptancePage,
    'leaveapproval' => AuthRoutesName.leaveApprovalPage,
    'leavehistory' => AuthRoutesName.leaveHistoryPage,
    'attendances' => AuthRoutesName.attendancesPage,
    'dependentsaccount' => AuthRoutesName.dependentsPage,
    'familyandrelatives' => AuthRoutesName.familyAndRelativesPage,
    'surety' || 'suretystatus' => AuthRoutesName.givenSuretiesPage,
    'suretygivento' => AuthRoutesName.givenSuretiesPage,
    'dccalendar' => AuthRoutesName.attendancesPage,
    'changepassword' => AuthRoutesName.changePasswordPage,
    'project' => PublicRoutesName.projectsPage,
    'notices' => PublicRoutesName.noticesPage,
    'location' => PublicRoutesName.serviceCentersPage,
    'workingoutofofficeapplication' =>
      AuthRoutesName.workingOutOfOfficeApplication,
    'workingoutofofficeapproval' => AuthRoutesName.workingOutOfOfficeApproval,
    'workingoutofofficehistory' => AuthRoutesName.workingOutOfOfficeHistory,
    'todayspunch' => AuthRoutesName.todaysPunch,
    _ => null,
  };
}

String _normalize(String value) =>
    value.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

List<RolePermissionEntity> _sortBySort(
  Iterable<RolePermissionEntity> permissions,
) {
  final indexedPermissions =
      permissions.toList().asMap().entries.toList()..sort((first, second) {
        final sortOrder = first.value.sort.compareTo(second.value.sort);
        return sortOrder != 0 ? sortOrder : first.key.compareTo(second.key);
      });

  return indexedPermissions.map((entry) => entry.value).toList();
}
