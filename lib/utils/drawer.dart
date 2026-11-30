import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/features/company/presentation/provider/company.riverpod.dart';
import 'package:pos/localization/localization.dart';
import 'package:pos/riverpod/login-check.dart';
import 'package:pos/riverpod/user.riverpod.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/drawer-menu-list.dart';
import 'package:pos/utils/font-size.dart';
import 'package:pos/utils/responsive.dart';
import 'package:pos/utils/secure-storage.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:pos/localization/drawer-local.dart';
import 'package:pos/utils/route-constant.dart';

class CustomerDrawer {
  final bool isLoggedIn;
  CustomerDrawer({this.isLoggedIn = false});

  Widget buildDrawer(BuildContext context) {
    // Read theme from a ProviderScope consumer
    Future<void> toggleTheme(WidgetRef ref) async {
      SecureStorage _storage = SecureStorage();
      await _storage.saveTheme(
        ref.read(themeModeProvider) == ThemeMode.dark ? false : true,
      );
      ref.read(themeModeProvider.notifier).toggleTheme();
    }

    //make localization available in the drawer

    Future<void> logout(WidgetRef ref) async {
      final storage = SecureStorage();
      await storage.deleteLoginData();
      await storage.saveAcessAndRefreshToken(accessToken: '', refreshToken: '');
      ref.read(checkLoginProvider.notifier).logout();
      ref.read(companyStateProvider.notifier).clear();
    }

    Future<void> changeLanguage(String langCode) async {
      localization.translate(langCode);
      SecureStorage _storage = SecureStorage();
      await _storage.saveLanguageSetting(langCode);
    }

    List<MenuSection> getMenuList(String role) {
      print(" User role is: $role");
      if (role == "ADMIN") return menuListByAdmin(context);
      if (role == 'MANAGER') return menuListByManager(context);
      return menuListBySale(context);
    }

    return Consumer(
      builder: (context, ref, _) {
        final user = ref.watch(userStateProvider);
        final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
        final bgColor = isDark ? kBgDark : kBgLight;
        final textColor = isDark ? kTextDark : kTextLight;
        final subColor = isDark ? kTextSubDark : kTextSubLight;
        final dividerColor = isDark
            ? Colors.white.withOpacity(0.07)
            : const Color(0xFFE5E7EB);

        final languages = {
          'en': DrawerScreenLocale.drawerEnglish.getString(context),
          'mm': DrawerScreenLocale.drawerMyanmar.getString(context),
        };

        final widthData = Responsive.isDesktop(context)
            ? 450.0
            : Responsive.isTablet(context)
            ? 400.0
            : 300.0;
        return Drawer(
          width: widthData,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          backgroundColor: bgColor,
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: Column(
                children: [
                  // ── Header ────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [kBlue, kBlueSecondary],
                        // colors: [kPrimary, kSecondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            LucideIcons.shoppingCart,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          DrawerScreenLocale.drawerPosSystem.getString(context),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: FontSizeConfig.title(context),
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DrawerScreenLocale.drawerPosManagement.getString(
                            context,
                          ),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: FontSizeConfig.body2(context),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Menu Items ────────────────────────
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                      children: [
                        // Nav items, grouped by section with an
                        // optional header above each group.
                        ...getMenuList(user!.role).expand(
                          (section) => _drawerSection(
                            context,
                            section: section,
                            isDark: isDark,
                            textColor: textColor,
                            subColor: subColor,
                            dividerColor: dividerColor,
                          ),
                        ),

                        const SizedBox(height: 10),
                        Divider(color: dividerColor, height: 1),
                        const SizedBox(height: 10),

                        // ── Theme toggle ────────────────
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            dense: true,
                            tileColor: isDark
                                ? Colors.white.withOpacity(0.04)
                                : Colors.black.withOpacity(0.03),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: kBlue.withOpacity(0.1),
                                // color: kPrimary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                isDark ? LucideIcons.sun : LucideIcons.moon,
                                color: kBlue,
                                // color: kPrimary,
                                size: 16,
                              ),
                            ),
                            title: Text(
                              isDark
                                  ? DrawerScreenLocale.drawerLight.getString(
                                      context,
                                    )
                                  : DrawerScreenLocale.drawerDark.getString(
                                      context,
                                    ),
                              style: TextStyle(
                                fontSize: FontSizeConfig.body(context),
                                color: textColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            onTap: () => toggleTheme(ref),
                          ),
                        ),

                        const SizedBox(height: 4),

                        // ── Language select ─────────────
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withOpacity(0.04)
                                : Colors.black.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: kPrimary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  LucideIcons.globe,
                                  color: kBlue,
                                  // color: kPrimary,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ShadSelect<String>(
                                  decoration: const ShadDecoration(
                                    secondaryBorder: ShadBorder.none,
                                    secondaryFocusedBorder: ShadBorder.none,
                                  ),
                                  placeholder: Text(
                                    DrawerScreenLocale.drawerSelectLanguage
                                        .getString(context),
                                    style: TextStyle(
                                      color: subColor,
                                      fontSize: FontSizeConfig.body2(context),
                                    ),
                                  ),
                                  selectedOptionBuilder: (context, value) =>
                                      Text(
                                        languages[value]!,
                                        style: TextStyle(color: textColor),
                                      ),
                                  onChanged: (value) {
                                    if (value != null) changeLanguage(value);
                                  },
                                  options: languages.entries
                                      .map(
                                        (e) => ShadOption(
                                          value: e.key,
                                          child: Text(e.value),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (isLoggedIn) ...[
                          const SizedBox(height: 10),
                          Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              dense: true,
                              tileColor: isDark
                                  ? Colors.white.withOpacity(0.04)
                                  : Colors.black.withOpacity(0.03),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              leading: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: kRed.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  LucideIcons.logOut,
                                  color: kRed,
                                  size: 16,
                                ),
                              ),
                              title: Text(
                                DrawerScreenLocale.drawerLogout.getString(
                                  context,
                                ),
                                style: TextStyle(
                                  fontSize: FontSizeConfig.body2(context),
                                  color: textColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              onTap: () async {
                                Navigator.pop(context);
                                await logout(ref);
                                if (context.mounted) {
                                  context.go(AppRoute.login);
                                }
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // ── Footer: Login / Profile ───────────
                  Divider(height: 1, color: dividerColor),
                  Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [kBlue, kBlueSecondary],
                        // colors: [kPrimary, kSecondary],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        isLoggedIn ? LucideIcons.circleUser : LucideIcons.logIn,
                        color: Colors.white,
                        size: 20,
                      ),
                      title: Text(
                        isLoggedIn
                            ? DrawerScreenLocale.drawerProfile.getString(
                                context,
                              )
                            : DrawerScreenLocale.drawerLogin.getString(context),
                        style: TextStyle(
                          fontSize: FontSizeConfig.body2(context),
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        if (isLoggedIn) {
                          context.pushNamed(AppRoute.profile);
                        } else {
                          context.pushNamed(AppRoute.login);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Renders one MenuSection: an optional header row, followed by its
  // items. Returns a flat list of widgets so it can be spread directly
  // into the parent ListView's children via .expand().
  List<Widget> _drawerSection(
    BuildContext context, {
    required MenuSection section,
    required bool isDark,
    required Color textColor,
    required Color subColor,
    required Color dividerColor,
  }) {
    return [
      if (section.title != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
          child: Text(
            section.title!.toUpperCase(),
            style: TextStyle(
              fontSize: FontSizeConfig.body2(context),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: subColor,
            ),
          ),
        ),
      ...section.items.map(
        (item) => _drawerItem(
          context,
          item: item,
          isDark: isDark,
          textColor: textColor,
          dividerColor: dividerColor,
        ),
      ),
    ];
  }

  Widget _drawerItem(
    BuildContext context, {
    required MenuItem item,
    required bool isDark,
    required Color textColor,
    required Color dividerColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: kBlue.withOpacity(0.1),
            // color: kPrimary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(item.icon, color: kBlue, size: 16),
          // child: Icon(item.icon, color: kPrimary, size: 16),
        ),
        title: Text(
          item.label,
          style: TextStyle(
            fontSize: FontSizeConfig.body2(context),
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          context.pushNamed(item.route);
        },
        hoverColor: kBlue.withOpacity(0.06),
        // hoverColor: kPrimary.withOpacity(0.06),
      ),
    );
  }
}
