import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slackwatch/app_states.dart';
import 'package:window_manager/window_manager.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import 'audio_service.dart';
import 'widgets/url_list_item.dart';
import 'widgets/pulse_indicator.dart';
import 'widgets/toast_notification.dart';
import 'widgets/bounce_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin, WindowListener {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  final _urlController = TextEditingController();
  final _listKey = GlobalKey<AnimatedListState>();

  static const _bg = Color(0xFF1C1C1E);
  static const _card = Color(0xFF2C2C2E);
  static const _accent = Color(0xFF30D158);
  static const _divider = Color(0xFF3A3A3C);

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutBack),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    _fadeController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  void onWindowBlur() {
    // Optional: Hide window on blur if you want a true menu-bar app feel
    // windowManager.hide();
  }

  void _addUrl(AppState appState) {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    if (!url.startsWith('http')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid URL')),
      );
      return;
    }
    appState.addYoutubeUrl(url);
    _listKey.currentState?.insertItem(
      appState.youtubeUrls.length - 1,
      duration: const Duration(milliseconds: 300),
    );
    _urlController.clear();
  }

  void _removeUrl(AppState appState, int index) {
    final url = appState.youtubeUrls[index];
    _listKey.currentState?.removeItem(
      index,
      (ctx, animation) => UrlListItem(
        url: url,
        animation: animation,
        onDelete: () {},
      ),
      duration: const Duration(milliseconds: 250),
    );
    appState.removeYoutubeUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: _buildWindow(),
          ),
        ),
      ),
    );
  }

  Widget _buildWindow() {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 480,
              height: 580,
              decoration: BoxDecoration(
                color: _bg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _divider, width: 0.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.6),
                    blurRadius: 48,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    _buildTitleBar(appState),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            _buildStatusSection(appState),
                            const SizedBox(height: 20),
                            _buildDivider(),
                            const SizedBox(height: 20),
                            _buildIdleTimerSection(appState),
                            const SizedBox(height: 20),
                            _buildDivider(),
                            const SizedBox(height: 20),
                            _buildUrlSection(appState),
                            const SizedBox(height: 20),
                            _buildDivider(),
                            const SizedBox(height: 20),
                            _buildSoundSection(appState),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Toast overlay
            if (appState.lastToastMessage != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: ToastNotification(
                  message: appState.lastToastMessage!,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildTitleBar(AppState appState) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: _card,
        border: Border(bottom: BorderSide(color: _divider, width: 0.5)),
      ),
      child: DragToMoveArea(
        child: Center(
          child: Text(
            '👀  SlackWatch',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.9),
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusSection(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _divider, width: 0.5),
      ),
      child: Row(
        children: [
          PulseIndicator(status: appState.idleStatus),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _statusTitle(appState.idleStatus),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _statusSubtitle(appState),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusTitle(IdleStatus s) => switch (s) {
        IdleStatus.watching => 'Watching you work...',
        IdleStatus.idleDetected => 'Idle detected',
        IdleStatus.triggered => 'Caught slacking!',
      };

  String _statusSubtitle(AppState a) {
    return 'Trigger after ${a.idleDurationMinutes} min of inactivity';
  }

  Widget _buildIdleTimerSection(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Idle Timer'),
        const SizedBox(height: 10),
        _SegmentedControl(
          options: const [1, 5, 10, 30],
          selected: appState.idleDurationMinutes,
          onChanged: appState.setIdleDuration,
        ),
      ],
    );
  }

  Widget _buildUrlSection(AppState appState) {
    final urls = appState.youtubeUrls;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('YouTube Videos'),
        const SizedBox(height: 10),
        // Input row
        Row(
          children: [
            Expanded(
              child: Container(
                height: 36,
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _divider),
                ),
                child: TextField(
                  controller: _urlController,
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'https://youtube.com/watch?v=...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.3),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _addUrl(appState),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _addUrl(appState),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // URL list
        if (urls.isEmpty)
          _EmptyUrlState()
        else
          Container(
            height: (urls.length > 4 ? 4 : urls.length) * 48.0,
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _divider, width: 0.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AnimatedList(
                key: _listKey,
                initialItemCount: urls.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (ctx, index, animation) {
                  if (index >= urls.length) return const SizedBox.shrink();
                  return UrlListItem(
                    url: urls[index],
                    animation: animation,
                    onDelete: () => _removeUrl(appState, index),
                    showDivider: index < urls.length - 1,
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSoundSection(AppState appState) {
    final fileName = appState.customSoundPath != null
        ? p.basename(appState.customSoundPath!)
        : 'alert.mp3';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Sound Fallback'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _divider, width: 0.5),
          ),
          child: Row(
            children: [
              BounceButton(
                onTap: () async {
                  try {
                    FilePickerResult? result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'ogg'],
                    );
                    if (!mounted) return;

                    if (result != null && result.files.isNotEmpty && result.files.first.path != null) {
                      final path = result.files.first.path!;
                      appState.setCustomSoundPath(path);
                      appState.showToast('Custom sound updated!');
                      AudioService.testSound(customPath: path);
                    } else if (result != null) {
                      // Only show error if result is not null but picking failed
                      appState.showToast('Could not access selected file');
                    }
                  } catch (e) {
                    if (!mounted) return;
                    appState.showToast('Error picking file: $e');
                  }
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text('🔊', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (appState.customSoundPath != null)
                          GestureDetector(
                            onTap: () => appState.setCustomSoundPath(null),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white.withOpacity(0.4),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      appState.customSoundPath != null
                          ? 'Custom sound active'
                          : 'Click icon to pick custom sound',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              BounceButton(
                onTap: () => AudioService.testSound(
                  customPath: appState.customSoundPath,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _divider,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Test',
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Colors.white.withOpacity(0.4),
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(color: _divider, height: 1, thickness: 0.5);
  }
}

// ── Segmented Control ─────────────────────────────────────────────────────────

class _SegmentedControl extends StatelessWidget {
  final List<int> options;
  final int selected;
  final ValueChanged<int> onChanged;

  const _SegmentedControl({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF30D158)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    '${opt}m',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? Colors.black : Colors.white60,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyUrlState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF3A3A3C), width: 0.5),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '🙄',
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 6),
            Text(
              'No videos yet. Add some or I\'ll judge\nyou in silence.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.4),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}