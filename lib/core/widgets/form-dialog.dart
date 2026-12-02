import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:pos/utils/app-theme.dart';

Future<T?> showAppFormDialog<T>({
  required BuildContext context,
  required String title,
  required String description,
  required Widget child,
  String eyebrow = 'A LITTLE MORE ORGANIZED',
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: Colors.black.withOpacity(.18),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: SafeArea(
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(dialogContext).bottom,
            ),
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Material(
                    color: isDark ? kSurfaceDark : const Color(0xFFFFFEFA),
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      eyebrow,
                                      style: TextStyle(
                                        color: isDark
                                            ? kTextSubDark
                                            : const Color(0xFFA4B096),
                                        fontSize: 8,
                                        letterSpacing: 1.8,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      title,
                                      style: TextStyle(
                                        color: isDark ? kTextDark : kHomeInk,
                                        fontSize: 26,
                                        height: 1.1,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -.7,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      description,
                                      style: TextStyle(
                                        color: isDark
                                            ? kTextSubDark
                                            : const Color(0xFFA0AC9A),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(),
                                icon: Icon(
                                  Icons.close,
                                  color: isDark
                                      ? kTextSubDark
                                      : const Color(0xFF8B9A82),
                                  size: 23,
                                ),
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          child,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: .96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}
