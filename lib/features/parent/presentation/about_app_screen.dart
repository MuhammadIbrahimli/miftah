import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../theme/parent_ui.dart';

/// Информация о приложении для родительского кабинета.
class AboutAppScreen extends ConsumerWidget {
  /// Создаёт экран «О приложении».
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(appPackageInfoProvider);

    return Scaffold(
      backgroundColor: ParentColors.background,
      body: Column(
        children: [
          const ParentTopBar(
            title: 'О приложении',
            subtitle: 'Miftah — ключ к книге знаний',
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: parentScrollPadding(context),
              children: [
                ParentCard(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Miftah',
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: ParentColors.accent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Спокойное приложение, где дети 6–9 лет знакомятся '
                        'с основами ислама через книгу, истории и короткие уроки.',
                        style: parentTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: ParentColors.muted,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ParentSectionCard(
                  children: [
                    ParentSettingRow(
                      icon: Icons.language_rounded,
                      label: 'Язык приложения',
                      value: 'Русский',
                    ),
                    const ParentSettingDivider(),
                    info.when(
                      loading: () => const ParentSettingRow(
                        icon: Icons.info_outline_rounded,
                        label: 'Версия',
                        value: '…',
                      ),
                      error: (_, _) => const ParentSettingRow(
                        icon: Icons.info_outline_rounded,
                        label: 'Версия',
                        value: '1.0.0',
                      ),
                      data: (package) => ParentSettingRow(
                        icon: Icons.info_outline_rounded,
                        label: 'Версия',
                        value: '${package.version} (${package.buildNumber})',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Провайдер сведений о пакете приложения.
final appPackageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);
