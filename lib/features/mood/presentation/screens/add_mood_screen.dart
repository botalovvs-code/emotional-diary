import 'dart:async';

import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/presentation/l10n/emotion_localization.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:emotional_diary/features/mood/presentation/widgets/emotion_avatar.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Add-entry tab: a 2×4 emotion grid, intensity slider (1–10), optional note
/// (up to 200 characters) and a save button that stays disabled until an
/// emotion is picked.
class AddMoodScreen extends ConsumerStatefulWidget {
  const AddMoodScreen({super.key, this.onSaved});

  /// Called after the entry has been persisted. [HomeScreen] uses it to switch
  /// to the journal and show the confirmation SnackBar.
  final VoidCallback? onSaved;

  @override
  ConsumerState<AddMoodScreen> createState() => _AddMoodScreenState();
}

class _AddMoodScreenState extends ConsumerState<AddMoodScreen> {
  static const double _defaultIntensity = 5;

  final TextEditingController _noteController = TextEditingController();
  Emotion? _selectedEmotion;
  double _intensity = _defaultIntensity;
  bool _isSaving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final emotion = _selectedEmotion;
    if (emotion == null || _isSaving) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(repositoryProvider);
    final analytics = ref.read(analyticsServiceProvider);
    final crashReporter = ref.read(crashReporterProvider);
    final intensity = _intensity.round();
    setState(() => _isSaving = true);

    try {
      await repository.addEntry(
        MoodEntry(
          emotion: emotion,
          intensity: intensity,
          note: _noteController.text.trim(),
          timestamp: DateTime.now(),
        ),
      );
      unawaited(analytics.logMoodAdded(emotion: emotion, intensity: intensity));
      if (!mounted) {
        return;
      }
      FocusScope.of(context).unfocus();
      _noteController.clear();
      setState(() {
        _selectedEmotion = null;
        _intensity = _defaultIntensity;
        _isSaving = false;
      });
      widget.onSaved?.call();
    } on Object catch (error, stackTrace) {
      unawaited(
        crashReporter.recordError(
          error,
          stackTrace,
          reason: 'add_mood_failed',
          fatal: false,
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.saveEntryError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canSave = _selectedEmotion != null && !_isSaving;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.addEntryPrompt,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: Emotion.values.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 74,
                ),
                itemBuilder: (context, index) {
                  return _EmotionTile(
                    emotion: Emotion.values[index],
                    selected: _selectedEmotion == Emotion.values[index],
                    enabled: !_isSaving,
                    onTap: () {
                      setState(() => _selectedEmotion = Emotion.values[index]);
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.intensityLabel,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_intensity.round()} / ${MoodEntry.maxIntensity}',
                              key: const ValueKey<String>('intensity-value'),
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Slider(
                        key: const ValueKey<String>('intensity-slider'),
                        value: _intensity,
                        min: MoodEntry.minIntensity.toDouble(),
                        max: MoodEntry.maxIntensity.toDouble(),
                        divisions:
                            MoodEntry.maxIntensity - MoodEntry.minIntensity,
                        label: '${_intensity.round()}',
                        onChanged: _isSaving
                            ? null
                            : (value) => setState(() => _intensity = value),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey<String>('note-field'),
                controller: _noteController,
                enabled: !_isSaving,
                maxLength: 200,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.noteLabel,
                  hintText: l10n.noteHint,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const ValueKey<String>('save-entry-button'),
                  onPressed: canSave ? _save : null,
                  icon: _isSaving
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(_isSaving ? l10n.savingButton : l10n.saveButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmotionTile extends StatelessWidget {
  const _EmotionTile({
    required this.emotion,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final Emotion emotion;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final label = emotion.label(l10n);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: Card(
        key: ValueKey<String>('emotion-${emotion.name}'),
        elevation: 0,
        margin: EdgeInsets.zero,
        color: selected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.6),
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                EmotionAvatar(emotion: emotion, size: 34),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurface,
                      height: 1.15,
                    ),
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
