import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:alfajr/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/custom_prayer_place.dart';
import '../models/prayers.dart';
import '../resources/colors.dart';
import '../services/day_of_year_service.dart';
import '../services/locale_service.dart';
import '../services/prayer_csv_service.dart';
import '../services/prayer_data_service.dart';
import '../services/prayer_methods.dart';

class CustomPlacesPage extends StatefulWidget {
  const CustomPlacesPage({super.key, this.updatePrayers});

  final Function? updatePrayers;

  @override
  State<CustomPlacesPage> createState() => _CustomPlacesPageState();
}

class _CustomPlacesPageState extends State<CustomPlacesPage> {
  static const int _maxFileBytes = 2 * 1024 * 1024;
  bool _isBusy = false;

  Future<void> _downloadTemplate() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isBusy = true);
    try {
      final csv = PrayerCsvService.generateTemplateCsv();
      final bytes = Uint8List.fromList(utf8.encode(csv));
      const fileName = 'mawaqit_prayer_times_template.csv';

      if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        final outputPath = await FilePicker.saveFile(
          dialogTitle: l10n.downloadTemplateButton,
          fileName: fileName,
          type: FileType.custom,
          allowedExtensions: ['csv'],
        );
        if (outputPath != null) {
          final targetPath =
              outputPath.toLowerCase().endsWith('.csv') ? outputPath : '$outputPath.csv';
          await File(targetPath).writeAsBytes(bytes, flush: true);
          if (mounted) {
            printSnackBar(l10n.templateSavedSuccess, context, durationInSeconds: 2);
          }
        }
      } else {
        String? savedPath;
        try {
          savedPath = await FilePicker.saveFile(
            dialogTitle: l10n.downloadTemplateButton,
            fileName: fileName,
            type: FileType.custom,
            allowedExtensions: ['csv'],
            bytes: bytes,
          );
        } catch (_) {
          savedPath = null;
        }
        if (savedPath != null) {
          if (mounted) {
            printSnackBar(l10n.templateSavedSuccess, context, durationInSeconds: 2);
          }
        } else if (!kIsWeb) {
          final tempDir = await getTemporaryDirectory();
          final tempFile = File('${tempDir.path}/$fileName');
          await tempFile.writeAsBytes(bytes, flush: true);
          await Share.shareXFiles([XFile(tempFile.path)], text: fileName);
        }
      }
    } catch (e) {
      if (mounted) {
        printSnackBar(e.toString(), context, durationInSeconds: 3);
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _importCsv() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isBusy = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return;

      final file = picked.files.first;
      Uint8List? bytes = file.bytes;
      if (bytes == null && !kIsWeb && file.path != null) {
        final f = File(file.path!);
        if (await f.length() > _maxFileBytes) {
          if (mounted) _showErrorDialog(l10n.csvErrorFileTooLarge);
          return;
        }
        bytes = await f.readAsBytes();
      }
      if (bytes == null) {
        if (mounted) _showErrorDialog(l10n.csvErrorUnreadable);
        return;
      }
      if (bytes.length > _maxFileBytes) {
        if (mounted) _showErrorDialog(l10n.csvErrorFileTooLarge);
        return;
      }

      late final String content;
      try {
        content = utf8.decode(bytes);
      } catch (_) {
        if (mounted) _showErrorDialog(l10n.csvErrorUnreadable);
        return;
      }

      final result = PrayerCsvService.parseCsv(content);
      if (!result.isSuccess) {
        if (mounted) _showErrorDialog(_formatCsvError(l10n, result.error!));
        return;
      }

      final defaultName = file.name.replaceAll(RegExp(r'\.(csv|txt)$', caseSensitive: false), '');
      if (mounted) {
        await _showImportPreviewSheet(defaultName: defaultName, result: result);
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog(e.toString());
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  String _formatCsvError(AppLocalizations l10n, PrayerCsvError error) {
    final row = error.rowNumber ?? 0;
    final detail = error.detail ?? '';
    switch (error.type) {
      case PrayerCsvErrorType.emptyFile:
        return l10n.csvErrorEmpty;
      case PrayerCsvErrorType.missingColumns:
        return l10n.csvErrorMissingColumns(detail);
      case PrayerCsvErrorType.invalidDate:
        return l10n.csvErrorInvalidDate(row, detail);
      case PrayerCsvErrorType.duplicateDate:
        return l10n.csvErrorDuplicateDate(row, detail);
      case PrayerCsvErrorType.incompleteRow:
        return l10n.csvErrorIncompleteRow(row, detail);
      case PrayerCsvErrorType.invalidTime:
        return l10n.csvErrorInvalidTime(row, detail);
      case PrayerCsvErrorType.invalidOrder:
        return l10n.csvErrorInvalidOrder(row, detail);
      case PrayerCsvErrorType.noValidRows:
        return l10n.csvErrorNoValidRows;
    }
  }

  void _showErrorDialog(String message) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleNotifier>(context, listen: false);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: localeProvider.getTextDirection(localeProvider.locale),
        child: AlertDialog(
          title: Text(l10n.csvImportErrorTitle),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(MaterialLocalizations.of(dialogContext).okButtonLabel),
            ),
          ],
        ),
      ),
    );
  }

  PrayersModel _findPreviewDay(List<Map<String, dynamic>> prayers) {
    final todayIdx = dayOfYear(DateTime.now());
    if (todayIdx >= 0 && todayIdx < prayers.length) {
      final todayModel = PrayersModel.fromJson(prayers[todayIdx]);
      if (todayModel.isNotEmpty) return todayModel;
    }
    for (final entry in prayers) {
      final model = PrayersModel.fromJson(entry);
      if (model.isNotEmpty) return model;
    }
    return PrayersModel.empty();
  }

  Future<void> _showImportPreviewSheet({
    required String defaultName,
    required PrayerCsvParseResult result,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sample = _findPreviewDay(result.prayers);

    final activatedName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: isDark ? appBarColor : color1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ImportPreviewSheet(
        defaultName: defaultName,
        result: result,
        sample: sample,
        updatePrayers: widget.updatePrayers,
      ),
    );
    if (activatedName != null && mounted) {
      printSnackBar(l10n.placeActivatedSuccess(activatedName), context, durationInSeconds: 2);
    }
  }

  Future<void> _showEditPlaceSheet(CustomPrayerPlace place) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: isDark ? appBarColor : color1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _EditPlaceSheet(
        place: place,
        updatePrayers: widget.updatePrayers,
      ),
    );
  }

  Future<void> _confirmDeletePlace(CustomPrayerPlace place) async {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleNotifier>(context, listen: false);
    final prayerData = Provider.of<PrayerDataNotifier>(context, listen: false);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: localeProvider.getTextDirection(localeProvider.locale),
        child: AlertDialog(
          title: Text(l10n.deletePlaceTitle),
          content: Text(l10n.deletePlaceConfirm(place.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(MaterialLocalizations.of(dialogContext).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.deletePlaceTitle),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final wasActive = localeProvider.city == place.id;
      await prayerData.deletePlace(place.id);
      if (wasActive) {
        localeProvider.setCity('alQuds');
        prayerData.syncActiveCity('alQuds');
        widget.updatePrayers?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeProvider = Provider.of<LocaleNotifier>(context);
    final prayerData = Provider.of<PrayerDataNotifier>(context);
    final textDirection = localeProvider.getTextDirection(localeProvider.locale);
    final places = prayerData.places;

    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.customPrayerTimesTitle,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 0,
              color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.downloadTemplateDesc,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : _downloadTemplate,
                      icon: const Icon(Icons.download_outlined),
                      label: Text(l10n.downloadTemplateButton),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: _isBusy ? null : _importCsv,
                      icon: const Icon(Icons.upload_file),
                      label: Text(l10n.importCsvButton),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.savedPlacesSection,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isDark ? darkThemeSwatch : color3,
              ),
            ),
            const SizedBox(height: 8),
            if (places.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    l10n.noCustomPlacesYet,
                    style: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                  ),
                ),
              )
            else
              for (final place in places)
                Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    leading: Icon(
                      localeProvider.city == place.id ? Icons.check_circle : Icons.place_outlined,
                      color: localeProvider.city == place.id
                          ? (isDark ? darkThemeSwatch : color3)
                          : (isDark ? Colors.white54 : Colors.black54),
                    ),
                    title: Text(
                      place.name,
                      style: TextStyle(
                        fontWeight: localeProvider.city == place.id ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    subtitle: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          place.includesDst ? l10n.csvDstIncludesDstShort : l10n.csvDstWinterOnlyShort,
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (place.missingDaysCount > 0)
                          Text(
                            '• ${l10n.missingDaysBadge(place.missingDaysCount)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.amber.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    onTap: () {
                      localeProvider.setCity(place.id);
                      prayerData.syncActiveCity(place.id);
                      widget.updatePrayers?.call();
                      printSnackBar(l10n.placeActivatedSuccess(place.name), context, durationInSeconds: 2);
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showEditPlaceSheet(place),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () => _confirmDeletePlace(place),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _ImportPreviewSheet extends StatefulWidget {
  const _ImportPreviewSheet({
    required this.defaultName,
    required this.result,
    required this.sample,
    this.updatePrayers,
  });

  final String defaultName;
  final PrayerCsvParseResult result;
  final PrayersModel sample;
  final Function? updatePrayers;

  @override
  State<_ImportPreviewSheet> createState() => _ImportPreviewSheetState();
}

class _ImportPreviewSheetState extends State<_ImportPreviewSheet> {
  late final TextEditingController _nameController;
  bool _includesDst = true;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.defaultName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final accentColor = isDark ? darkThemeSwatch : color3;
    final localeProvider = Provider.of<LocaleNotifier>(context, listen: false);
    final prayerData = Provider.of<PrayerDataNotifier>(context, listen: false);
    final textDirection = localeProvider.getTextDirection(localeProvider.locale);

    return Directionality(
      textDirection: textDirection,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.importCsvButton,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 12),
                if (widget.result.missingDaysCount > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade700),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.amber.shade700),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.missingDatesAlertTitle,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.amber.shade200 : Colors.amber.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.missingDatesAlertBody(
                                  widget.result.missingDaysCount,
                                  widget.result.populatedDaysCount,
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.amber.shade100 : Colors.amber.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextField(
                  controller: _nameController,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    labelText: l10n.placeNameLabel,
                    errorText: _nameError,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.csvDstModeTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                RadioGroup<bool>(
                  groupValue: _includesDst,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _includesDst = val);
                    }
                  },
                  child: Column(
                    children: [
                      RadioListTile<bool>(
                        value: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: accentColor,
                        title: Text(l10n.csvDstIncludesDst, style: TextStyle(color: textColor, fontSize: 14)),
                      ),
                      RadioListTile<bool>(
                        value: false,
                        contentPadding: EdgeInsets.zero,
                        activeColor: accentColor,
                        title: Text(l10n.csvDstWinterOnly, style: TextStyle(color: textColor, fontSize: 14)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.previewSampleDate(widget.sample.date),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          _PreviewChip(label: l10n.fajrString, time: widget.sample.fajr, textColor: textColor),
                          _PreviewChip(label: l10n.shuruqString, time: widget.sample.shuruq, textColor: textColor),
                          _PreviewChip(label: l10n.duhrString, time: widget.sample.duhr, textColor: textColor),
                          _PreviewChip(label: l10n.asrString, time: widget.sample.asr, textColor: textColor),
                          _PreviewChip(label: l10n.maghribString, time: widget.sample.maghrib, textColor: textColor),
                          _PreviewChip(label: l10n.ishaString, time: widget.sample.isha, textColor: textColor),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    final trimmedName = _nameController.text.trim();
                    if (trimmedName.isEmpty) {
                      setState(() => _nameError = l10n.placeNameRequired);
                      return;
                    }
                    final place = CustomPrayerPlace(
                      id: '${PrayerDataNotifier.customIdPrefix}${DateTime.now().millisecondsSinceEpoch}',
                      name: trimmedName,
                      includesDst: _includesDst,
                      prayers: widget.result.prayers,
                    );
                    await prayerData.addPlace(place);
                    localeProvider.setCity(place.id);
                    prayerData.syncActiveCity(place.id);
                    widget.updatePrayers?.call();
                    if (context.mounted) Navigator.pop(context, trimmedName);
                  },
                  child: Text(l10n.saveAndActivateButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditPlaceSheet extends StatefulWidget {
  const _EditPlaceSheet({
    required this.place,
    this.updatePrayers,
  });

  final CustomPrayerPlace place;
  final Function? updatePrayers;

  @override
  State<_EditPlaceSheet> createState() => _EditPlaceSheetState();
}

class _EditPlaceSheetState extends State<_EditPlaceSheet> {
  late final TextEditingController _nameController;
  late bool _includesDst;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.place.name);
    _includesDst = widget.place.includesDst;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final accentColor = isDark ? darkThemeSwatch : color3;
    final localeProvider = Provider.of<LocaleNotifier>(context, listen: false);
    final prayerData = Provider.of<PrayerDataNotifier>(context, listen: false);
    final textDirection = localeProvider.getTextDirection(localeProvider.locale);

    return Directionality(
      textDirection: textDirection,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.editPlaceTitle,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textColor),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: l10n.placeNameLabel,
                  errorText: _nameError,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.csvDstModeTitle,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
              ),
              RadioGroup<bool>(
                groupValue: _includesDst,
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _includesDst = val);
                  }
                },
                child: Column(
                  children: [
                    RadioListTile<bool>(
                      value: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: accentColor,
                      title: Text(l10n.csvDstIncludesDst, style: TextStyle(color: textColor, fontSize: 14)),
                    ),
                    RadioListTile<bool>(
                      value: false,
                      contentPadding: EdgeInsets.zero,
                      activeColor: accentColor,
                      title: Text(l10n.csvDstWinterOnly, style: TextStyle(color: textColor, fontSize: 14)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  final trimmed = _nameController.text.trim();
                  if (trimmed.isEmpty) {
                    setState(() => _nameError = l10n.placeNameRequired);
                    return;
                  }
                  await prayerData.updatePlace(
                    widget.place.copyWith(name: trimmed, includesDst: _includesDst),
                  );
                  if (localeProvider.city == widget.place.id) {
                    prayerData.syncActiveCity(widget.place.id);
                    widget.updatePrayers?.call();
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(l10n.saveChangesButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip({
    required this.label,
    required this.time,
    required this.textColor,
  });

  final String label;
  final String time;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $time',
      style: TextStyle(fontSize: 12, color: textColor.withValues(alpha: 0.85)),
    );
  }
}
