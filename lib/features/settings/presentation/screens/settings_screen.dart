import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/providers.dart';
import '../../../../config/state_notifiers.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../database/database_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeNotifierProvider);
    final appSettings = ref.watch(appSettingsProvider);
    final allFolders = ref.watch(allFoldersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Section
          Text('Theme', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: RadioGroup<String>(
              groupValue: themeMode,
              onChanged: (value) {
                if (value != null) {
                  ref.read(themeNotifierProvider.notifier).setTheme(value);
                }
              },
              child: const Column(
                children: [
                  RadioListTile<String>(
                    title: Text('Light Mode'),
                    value: 'light',
                  ),
                  RadioListTile<String>(
                    title: Text('Dark Mode'),
                    value: 'dark',
                  ),
                  RadioListTile<String>(title: Text('System'), value: 'system'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          
          // Filters Section
          Text('Filters', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          appSettings.when(
            data: (settings) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Song Duration Filter', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      RangeSlider(
                        values: RangeValues(
                          (settings.minSongDurationMs / 60000).clamp(0, 60).toDouble(),
                          (settings.maxSongDurationMs / 60000).clamp(0, 60).toDouble(),
                        ),
                        min: 0,
                        max: 60,
                        divisions: 60,
                        labels: RangeLabels(
                          '${(settings.minSongDurationMs / 60000).round()} min',
                          '${(settings.maxSongDurationMs / 60000).round()} min',
                        ),
                        onChanged: (RangeValues values) async {
                          final minMs = (values.start * 60000).toInt();
                          final maxMs = (values.end * 60000).toInt();
                          await DatabaseService.appSettingsDao.updateDurationFilter(minMs, maxMs);
                          ref.invalidate(appSettingsProvider);
                          ref.invalidate(songsProvider);
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text('Include Folders', style: TextStyle(fontWeight: FontWeight.bold)),
                      allFolders.when(
                        data: (folders) {
                          if (folders.isEmpty) return const Text('No folders found.');
                          return Column(
                            children: folders.map((folder) {
                              final isExcluded = settings.excludedFolders.contains(folder);
                              return CheckboxListTile(
                                title: Text(folder.split('/').last),
                                subtitle: Text(folder, style: const TextStyle(fontSize: 10)),
                                value: !isExcluded, // Tick means included
                                onChanged: (bool? checked) async {
                                  final newExcluded = List<String>.from(settings.excludedFolders);
                                  if (checked == true) {
                                    newExcluded.remove(folder);
                                  } else {
                                    newExcluded.add(folder);
                                  }
                                  await DatabaseService.appSettingsDao.updateExcludedFolders(newExcluded);
                                  ref.invalidate(appSettingsProvider);
                                  ref.invalidate(songsProvider);
                                },
                              );
                            }).toList(),
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (_, __) => const Text('Error loading folders'),
                      ),
                    ],
                  ),
                ),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (err, stack) => Text('Error loading settings: $err'),
          ),

          const SizedBox(height: 32),
          // Library Section
          Text('Library', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Rescan Library'),
              subtitle: const Text('Scan device for music files'),
              onTap: () {
                _showRescanDialog(context, ref);
              },
            ),
          ),
          appSettings.when(
            data: (settings) {
              final lastScannedDate = settings.lastScannedDate;
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Last scanned: ${lastScannedDate != null ? DateTime.fromMillisecondsSinceEpoch(lastScannedDate).toString() : "Never"}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (err, stack) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 32),
          // About Section
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          const Card(
            child: Column(
              children: [
                ListTile(
                  title: Text('App Version'),
                  subtitle: Text(AppConstants.appVersion),
                ),
                Divider(),
                ListTile(
                  title: Text('Developed by'),
                  subtitle: Text('Subham with ❤️'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRescanDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rescan Library'),
        content: const Text(
          'Scan your device for music files? This may take a few moments.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              _performScan(context, ref);
            },
            child: const Text('Scan'),
          ),
        ],
      ),
    );
  }

  Future<void> _performScan(BuildContext context, WidgetRef ref) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Scanning for music files...'),
          ],
        ),
      ),
    );

    try {
      final scanner = ref.read(musicScannerProvider);
      await scanner.scanLocalMusic();
      ref
        ..invalidate(songsProvider)
        ..invalidate(recentlyPlayedProvider)
        ..invalidate(mostPlayedProvider)
        ..invalidate(artistsProvider)
        ..invalidate(albumsProvider)
        ..invalidate(genresProvider)
        ..invalidate(appSettingsProvider)
        ..invalidate(allFoldersProvider);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Scan completed')));
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
