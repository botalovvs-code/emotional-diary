import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Settings screen with telemetry status and a diagnostic action that sends
/// a non-fatal test error to Crashlytics.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _triggerTestError(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogL10n = AppLocalizations.of(dialogContext);
        return AlertDialog(
          icon: const Icon(Icons.bug_report_outlined),
          title: Text(dialogL10n.testErrorDialogTitle),
          content: Text(dialogL10n.testErrorDialogMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogL10n.cancelButton),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm-test-error-button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogL10n.testErrorButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final crashReporter = ref.read(crashReporterProvider);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await crashReporter.recordError(
        StateError('Test error triggered from Settings'),
        StackTrace.current,
        reason: 'settings_test_error',
        fatal: false,
      );
    } on Object {
      // Recording must never break the settings screen.
    }

    if (!context.mounted) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            crashReporter.isEnabled
                ? l10n.testErrorSentMessage
                : l10n.testErrorNotConfiguredMessage,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final analytics = ref.watch(analyticsServiceProvider);
    final crashReporter = ref.watch(crashReporterProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.telemetryTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.telemetryDescription,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StatusRow(
                          icon: Icons.insights_rounded,
                          label: l10n.analyticsStatusLabel,
                          isConnected: analytics.isEnabled,
                          connectedLabel: l10n.statusConnected,
                          notConfiguredLabel: l10n.statusNotConfigured,
                        ),
                        const SizedBox(height: 10),
                        _StatusRow(
                          icon: Icons.bug_report_outlined,
                          label: l10n.crashlyticsStatusLabel,
                          isConnected: crashReporter.isEnabled,
                          connectedLabel: l10n.statusConnected,
                          notConfiguredLabel: l10n.statusNotConfigured,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    key: const ValueKey<String>('test-error-button'),
                    onPressed: () => _triggerTestError(context, ref),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.errorContainer,
                      foregroundColor: theme.colorScheme.onErrorContainer,
                    ),
                    icon: const Icon(Icons.bug_report_rounded),
                    label: Text(l10n.testErrorButton),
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

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.isConnected,
    required this.connectedLabel,
    required this.notConfiguredLabel,
  });

  final IconData icon;
  final String label;
  final bool isConnected;
  final String connectedLabel;
  final String notConfiguredLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isConnected
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            isConnected ? connectedLabel : notConfiguredLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isConnected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
