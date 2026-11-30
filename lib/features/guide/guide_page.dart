import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/strings.dart';

/// The guide tab: about the journeyman exam, study plan, and sources.
class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  /// Both pages opened and verified 2026-11-28.
  static const _sources = [
    (
      'NFPA 70 (NEC) - official code page, current edition status',
      'https://www.nfpa.org/codes-and-standards/nfpa-70-standard-development/70',
    ),
    (
      'Ampacity chart mirroring NEC Table 310.16 (Cerrowire)',
      'https://www.cerrowire.com/ampacity-charts/',
    ),
    (
      'Conduit fill values restating NEC Ch.9 Tables 4/5 (Ampsizer)',
      'https://ampsizer.app/tables/conduit-fill/',
    ),
    (
      'Conduit fill chart restating NEC Ch.9 (Tradesman Math)',
      'https://tradesmanmath.com/tables/conduit-fill-chart',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget section(String title, List<Widget> children) => Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );

    Widget body(String key) => Text(
      context.tr(key),
      style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
    );

    Widget faq(int n) => Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(context.tr('faq${n}q'), style: theme.textTheme.bodyMedium),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              context.tr('faq${n}a'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('guideTitle'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                context.tr('guideIntro'),
                style: theme.textTheme.bodyMedium,
              ),
            ),
            section(context.tr('guideExam'), [body('guideExamBody')]),
            const SizedBox(height: 8),
            section(context.tr('guideTopics'), [body('guideTopicsBody')]),
            const SizedBox(height: 8),
            section(context.tr('guidePlan'), [body('guidePlanBody')]),
            const SizedBox(height: 8),
            section(context.tr('basicsTitle'), [body('basicsBody')]),
            const SizedBox(height: 8),
            section(context.tr('guideEdition'), [body('guideEditionBody')]),
            const SizedBox(height: 8),
            section(context.tr('guideFaq'), [
              for (var i = 1; i <= 6; i++) faq(i),
            ]),
            const SizedBox(height: 8),
            section(context.tr('guideDisclaimer'), [
              Text(
                context.tr('guideDisclaimerBody'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  height: 1.5,
                ),
              ),
            ]),
            const SizedBox(height: 8),
            section(context.tr('guideSources'), [
              for (final (label, url) in _sources)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.open_in_new_rounded, size: 18),
                  title: Text(label, style: theme.textTheme.bodyMedium),
                  onTap: () => launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}
