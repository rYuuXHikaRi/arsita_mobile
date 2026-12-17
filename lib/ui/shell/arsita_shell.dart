import 'dart:async';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../routing/routes.dart';
import '../../utils/wib_time.dart';
import '../core/themes/app_colors.dart';
import '../core/themes/app_motion.dart';
import '../core/themes/app_radii.dart';
import '../core/themes/app_sizes.dart';
import '../core/themes/app_spacing.dart';
import '../core/themes/app_text.dart';
import '../core/themes/app_theme.dart';
import 'shell_strings.dart';

/// Shared application shell wrapping [child] with the ARSITA header and 5-item bottom navigation.
class ArsitaShell extends StatelessWidget {
  const ArsitaShell({
    super.key,
    required this.child,
    this.userName = ShellStrings.fallbackUserName,
  });

  final Widget child;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _ShellHeader(userName: userName),
          Expanded(child: child),
          const _ShellBottomNav(),
        ],
      ),
    );
  }
}

class _ShellHeader extends StatefulWidget {
  const _ShellHeader({required this.userName});

  final String userName;

  @override
  State<_ShellHeader> createState() => _ShellHeaderState();
}

class _ShellHeaderState extends State<_ShellHeader> {
  static final RegExp _leadingPersonEmoji = RegExp(
    r'^\s*\u{1F464}(?:\uFE0F)?\s*',
    unicode: true,
  );

  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _sanitizeUserName(String raw) {
    // web scan.html:14529-14541 `rapikanHeaderUser()`
    final cleaned = raw.replaceFirst(_leadingPersonEmoji, '').trim();
    return cleaned.isEmpty ? ShellStrings.fallbackUserName : cleaned;
  }

  @override
  Widget build(BuildContext context) {
    final serverClock = context.watch<ServerClock>();
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    final formattedClock = WibTime.formatHeaderDateTime(serverClock.now());
    final displayName = _sanitizeUserName(widget.userName);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.headerNavBase,
        image: const DecorationImage(
          image: AssetImage('assets/images/bg-arsita.jpg'),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          colorFilter: ColorFilter.mode(
            AppColors.headerNavBase,
            BlendMode.multiply,
          ),
        ),
        // TODO(kit-request CR-T5-1): switch to ArsitaTheme.headerShadow.
        boxShadow: ext.cardShadow,
      ),
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.headerHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s10,
              vertical: AppSpacing.s6,
            ),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints.tightFor(
                    width: AppSizes.avatar,
                    height: AppSizes.avatar,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.surfaceCream,
                        width: 2,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        // TODO(kit-request CR-T5-1): switch to AppColors.headerAvatarBg.
                        color: AppColors.onDarkFill,
                        border: Border.all(
                          color: AppColors.avatarBorder,
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        // TODO(kit-request CR-T5-1): switch to AppSizes.headerAvatarIcon.
                        child: FaIcon(
                          FontAwesomeIcons.user,
                          color: AppColors.white,
                          size: AppSizes.navIcon,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.heading.copyWith(
                          color: AppColors.white,
                          letterSpacing: 0.05,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      // web scan.html:8147-8151 `.header-meta-line` includes WIB badge inside pill.
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s6,
                          vertical: AppSpacing.s2,
                        ),
                        decoration: BoxDecoration(
                          // TODO(kit-request CR-T5-1): switch to AppColors.headerMetaBg.
                          color: AppColors.loginKeyText.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(color: AppColors.onDarkBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FaIcon(
                              FontAwesomeIcons.clock,
                              color: AppColors.white.withValues(alpha: 0.86),
                              size: AppText.captionSize,
                            ),
                            const SizedBox(width: AppSpacing.s4),
                            Flexible(
                              child: Text(
                                formattedClock,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption.copyWith(
                                  color: AppColors.white.withValues(
                                    alpha: 0.94,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s4,
                                vertical: AppSpacing.s2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.onDarkFill,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                              ),
                              child: Text(
                                ShellStrings.wibBadge,
                                style: AppText.caption.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                  letterSpacing: 0.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemSpec {
  const _NavItemSpec({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}

const List<_NavItemSpec> _navItems = [
  _NavItemSpec(
    label: ShellStrings.navRiwayat,
    icon: FontAwesomeIcons.calendarDays,
    route: Routes.riwayat,
  ),
  _NavItemSpec(
    label: ShellStrings.navJadwal,
    icon: FontAwesomeIcons.calendarCheck,
    route: Routes.jadwal,
  ),
  _NavItemSpec(
    label: ShellStrings.navAkun,
    icon: FontAwesomeIcons.circleUser,
    route: Routes.akun,
  ),
  _NavItemSpec(
    label: ShellStrings.navPengajuan,
    icon: FontAwesomeIcons.filePen,
    route: Routes.pengajuan,
  ),
  _NavItemSpec(
    label: ShellStrings.navSlipGaji,
    icon: FontAwesomeIcons.fileInvoiceDollar,
    route: Routes.slipGaji,
  ),
];

class _ShellBottomNav extends StatelessWidget {
  const _ShellBottomNav();

  @override
  Widget build(BuildContext context) {
    final ext =
        Theme.of(context).extension<ArsitaTheme>() ?? ArsitaTheme.standard;
    final currentLocation = GoRouter.maybeOf(context)?.state.matchedLocation;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.headerNavBase,
        image: const DecorationImage(
          image: AssetImage('assets/images/bg-arsita.jpg'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            AppColors.headerNavBase,
            BlendMode.multiply,
          ),
        ),
        border: const Border(
          top: BorderSide(color: AppColors.navDivider, width: 1),
        ),
        // TODO(kit-request CR-T5-1): switch to ArsitaTheme.bottomNavShadow.
        boxShadow: ext.cardShadow,
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.bottomNavHeight,
          ),
          child: Row(
            children: _navItems
                .map(
                  (item) => Expanded(
                    child: _NavButton(
                      item: item,
                      isActive: currentLocation == item.route,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatefulWidget {
  const _NavButton({required this.item, required this.isActive});

  final _NavItemSpec item;
  final bool isActive;

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.isActive,
      label: widget.item.label,
      onTap: () => context.go(widget.item.route),
      child: ExcludeSemantics(
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: () => context.go(widget.item.route),
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: _pressed ? 0.95 : 1.0,
            duration: AppMotion.of(context, AppMotion.quick),
            curve: AppMotion.curve,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.bottomNavHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s2,
                  vertical: AppSpacing.s6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FaIcon(
                      widget.item.icon,
                      color: AppColors.white,
                      size: AppSizes.navIcon,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      widget.item.label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(
                        color: AppColors.white,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
