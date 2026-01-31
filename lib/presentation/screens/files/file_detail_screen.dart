import 'dart:async';
import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/database/database.dart';
import '../../providers/file_providers.dart';
import '../../providers/task_providers.dart';
import '../../widgets/task_card.dart';

class FileDetailScreen extends ConsumerStatefulWidget {
  final int fileId;

  const FileDetailScreen({super.key, required this.fileId});

  @override
  ConsumerState<FileDetailScreen> createState() => _FileDetailScreenState();
}

class _FileDetailScreenState extends ConsumerState<FileDetailScreen> {
  final _db = AppDatabase.instance;
  List<Note> _notes = [];
  List<AudioNote> _audioNotes = [];
  bool _isLoadingNotes = true;
  
  // Audio recording
  final _audioRecorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  String? _recordingPath;
  int _recordingDuration = 0;
  Timer? _recordingTimer;
  
  // Audio playback
  int? _playingAudioId;
  Duration _playbackPosition = Duration.zero;
  Duration _playbackDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _loadNotes();
    _setupAudioPlayer();
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

  void _setupAudioPlayer() {
    _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) setState(() => _playbackPosition = position);
    });
    _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _playbackDuration = duration);
    });
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingAudioId = null);
    });
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoadingNotes = true);
    try {
      final notes = await _db.getNotesForFile(widget.fileId);
      final audioNotes = await _db.getAudioNotesForFile(widget.fileId);
      if (mounted) {
        setState(() {
          _notes = notes;
          _audioNotes = audioNotes;
          _isLoadingNotes = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingNotes = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fileAsync = ref.watch(fileStreamProvider(widget.fileId));
    final tasksAsync = ref.watch(fileTasksProviderProvider(widget.fileId));
    final taskCountAsync = ref.watch(fileActiveTaskCountProvider(widget.fileId));

    return fileAsync.when(
      data: (file) {
        if (file == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Dosya bulunamadı')),
          );
        }
        return _buildContent(context, ref, file, tasksAsync, taskCountAsync);
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Hata: $error')),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    File file,
    AsyncValue<List<Task>> tasksAsync,
    AsyncValue<int> taskCountAsync,
  ) {
    final colorTag = file.colorTag != null
        ? Color(int.parse(file.colorTag!.replaceFirst('#', '0xFF')))
        : AppColors.accent;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with color
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: colorTag,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                file.fileNumber,
                style: AppTypography.heading3.copyWith(color: Colors.white),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colorTag.withValues(alpha: 0.8), colorTag],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => context.push('${AppRoutes.fileForm}?id=${widget.fileId}'),
              ),
              PopupMenuButton<String>(
                onSelected: (value) => _handleMenuAction(context, ref, value, file),
                itemBuilder: (context) => [
                  if (file.status == FileStatus.active)
                    const PopupMenuItem(value: 'close', child: ListTile(
                      leading: Icon(Icons.check_circle_outline),
                      title: Text('Dosyayı Kapat'),
                      contentPadding: EdgeInsets.zero,
                    )),
                  if (file.status == FileStatus.closed)
                    const PopupMenuItem(value: 'reactivate', child: ListTile(
                      leading: Icon(Icons.refresh),
                      title: Text('Tekrar Aktif Yap'),
                      contentPadding: EdgeInsets.zero,
                    )),
                  const PopupMenuItem(value: 'archive', child: ListTile(
                    leading: Icon(Icons.archive_outlined),
                    title: Text('Arşivle'),
                    contentPadding: EdgeInsets.zero,
                  )),
                  const PopupMenuItem(value: 'delete', child: ListTile(
                    leading: Icon(Icons.delete_outline, color: AppColors.danger),
                    title: Text('Sil', style: TextStyle(color: AppColors.danger)),
                    contentPadding: EdgeInsets.zero,
                  )),
                ],
              ),
            ],
          ),

          // File Info Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildInfoCard(context, file),
            ),
          ),

          // Status Badge
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildStatusBadge(file),
            ),
          ),

          // Quick Actions (Not Ekle, Sesli Not)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.note_add_rounded,
                      label: 'Not Ekle',
                      color: AppColors.accent,
                      onTap: () => _showAddNoteDialog(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionButton(
                      icon: _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                      label: _isRecording ? 'Durdur (${_recordingDuration}s)' : 'Sesli Not',
                      color: _isRecording ? AppColors.danger : AppColors.success,
                      onTap: _isRecording ? _stopRecording : _startRecording,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Notes Section
          if (_notes.isNotEmpty || _audioNotes.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'Notlar',
                      style: AppTypography.heading3.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_notes.length + _audioNotes.length}',
                        style: AppTypography.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Audio Notes
            ..._audioNotes.map((audioNote) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: _buildAudioNoteCard(context, audioNote),
              ),
            )),
            // Text Notes
            ..._notes.map((note) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: _buildNoteCard(context, note),
              ),
            )),
          ],

          // Tasks Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Görevler',
                        style: AppTypography.heading3.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      taskCountAsync.when(
                        data: (count) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: count > 0 ? AppColors.accent : AppColors.success,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            count.toString(),
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('${AppRoutes.taskForm}?fileId=${widget.fileId}'),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Görev Ekle'),
                  ),
                ],
              ),
            ),
          ),

          // Tasks List
          tasksAsync.when(
            data: (tasks) {
              if (tasks.isEmpty) {
                return SliverToBoxAdapter(child: _buildEmptyTasksState(context));
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: TaskCard(
                      task: tasks[index],
                      onTap: () => _showTaskDetail(context, ref, tasks[index]),
                      onComplete: () => _completeTask(ref, tasks[index].id),
                    ),
                  ),
                  childCount: tasks.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => SliverToBoxAdapter(
              child: Center(child: Text('Hata: $error')),
            ),
          ),

          // Documents Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Belgeler',
                    style: AppTypography.heading3.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('/scan/${widget.fileId}?name=${Uri.encodeComponent(file.fileNumber)}'),
                    icon: const Icon(Icons.document_scanner, size: 18),
                    label: const Text('Tara'),
                  ),
                ],
              ),
            ),
          ),

          // Documents Placeholder
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.document_scanner,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Henüz belge eklenmedi',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('${AppRoutes.taskForm}?fileId=${widget.fileId}'),
        backgroundColor: colorTag,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ============ NOTE METHODS ============

  Future<void> _showAddNoteDialog(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.fromLTRB(
          20, 20, 20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Yeni Not', style: AppTypography.heading3),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 5,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Notunuzu yazın...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  if (controller.text.trim().isNotEmpty) {
                    Navigator.pop(context, controller.text.trim());
                  }
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('Notu Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );

    if (result != null && result.isNotEmpty) {
      await _db.createNote(NotesCompanion.insert(
        fileId: widget.fileId,
        content: result,
      ));
      _loadNotes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not eklendi')),
        );
      }
    }
  }

  Widget _buildNoteCard(BuildContext context, Note note) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onLongPress: () => _showNoteOptions(context, note),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.sticky_note_2_rounded, size: 18, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(note.createdAt),
                    style: AppTypography.caption.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  if (note.isPinned)
                    Icon(Icons.push_pin_rounded, size: 16, color: AppColors.warning),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                note.content,
                style: AppTypography.bodyMedium,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNoteOptions(BuildContext context, Note note) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(note.isPinned ? Icons.push_pin_outlined : Icons.push_pin),
              title: Text(note.isPinned ? 'Sabitlemeyi Kaldır' : 'Sabitle'),
              onTap: () async {
                Navigator.pop(context);
                await _db.updateNote(note.copyWith(isPinned: !note.isPinned));
                _loadNotes();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.danger),
              title: const Text('Sil', style: TextStyle(color: AppColors.danger)),
              onTap: () async {
                Navigator.pop(context);
                await _db.deleteNote(note.id);
                _loadNotes();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Not silindi')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============ AUDIO NOTE METHODS ============

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final path = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );
        
        setState(() {
          _isRecording = true;
          _recordingPath = path;
          _recordingDuration = 0;
        });
        
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (mounted) setState(() => _recordingDuration++);
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mikrofon izni gerekli')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kayıt başlatılamadı: $e')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();
    final path = await _audioRecorder.stop();
    
    if (path != null && _recordingDuration > 0) {
      // Show title dialog
      final title = await _showAudioTitleDialog();
      if (title != null && title.isNotEmpty) {
        await _db.createAudioNote(AudioNotesCompanion.insert(
          fileId: widget.fileId,
          title: title,
          filePath: path,
          durationSeconds: _recordingDuration,
        ));
        _loadNotes();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sesli not kaydedildi')),
          );
        }
      }
    }
    
    setState(() {
      _isRecording = false;
      _recordingPath = null;
      _recordingDuration = 0;
    });
  }

  Future<String?> _showAudioTitleDialog() async {
    final controller = TextEditingController(text: 'Sesli Not ${_audioNotes.length + 1}');
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sesli Not Başlığı'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Başlık girin',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioNoteCard(BuildContext context, AudioNote audioNote) {
    final isPlaying = _playingAudioId == audioNote.id;
    
    return Card(
      elevation: 0,
      color: AppColors.success.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onLongPress: () => _showAudioNoteOptions(context, audioNote),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: IconButton(
                      icon: Icon(
                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => _toggleAudioPlayback(audioNote),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          audioNote.title,
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_formatDuration(audioNote.durationSeconds)} • ${_formatDate(audioNote.createdAt)}',
                          style: AppTypography.caption.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.mic_rounded, size: 18, color: AppColors.success),
                ],
              ),
              if (isPlaying) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: _playbackDuration.inSeconds > 0
                      ? _playbackPosition.inSeconds / _playbackDuration.inSeconds
                      : 0,
                  backgroundColor: AppColors.success.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(AppColors.success),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleAudioPlayback(AudioNote audioNote) async {
    if (_playingAudioId == audioNote.id) {
      await _audioPlayer.pause();
      setState(() => _playingAudioId = null);
    } else {
      await _audioPlayer.stop();
      await _audioPlayer.play(DeviceFileSource(audioNote.filePath));
      setState(() => _playingAudioId = audioNote.id);
    }
  }

  void _showAudioNoteOptions(BuildContext context, AudioNote audioNote) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.danger),
              title: const Text('Sil', style: TextStyle(color: AppColors.danger)),
              onTap: () async {
                Navigator.pop(context);
                // Delete audio file
                try {
                  final file = io.File(audioNote.filePath);
                  if (await file.exists()) await file.delete();
                } catch (_) {}
                await _db.deleteAudioNote(audioNote.id);
                _loadNotes();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sesli not silindi')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============ HELPER METHODS ============

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Bugün ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}:${secs.toString().padLeft(2, '0')}';
  }

  Widget _buildInfoCard(BuildContext context, File file) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(context, Icons.person_rounded, 'Müvekkil', file.clientName),
            if (file.opposingParty != null && file.opposingParty!.isNotEmpty) ...[
              const Divider(height: 24),
              _buildInfoRow(context, Icons.person_outline_rounded, 'Karşı Taraf', file.opposingParty!),
            ],
            if (file.courtName != null && file.courtName!.isNotEmpty) ...[
              const Divider(height: 24),
              _buildInfoRow(context, Icons.account_balance_rounded, 'Mahkeme', file.courtName!),
            ],
            if (file.description != null && file.description!.isNotEmpty) ...[
              const Divider(height: 24),
              _buildInfoRow(context, Icons.notes_rounded, 'Açıklama', file.description!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              )),
              const SizedBox(height: 2),
              Text(value, style: AppTypography.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(File file) {
    Color color;
    String label;
    IconData icon;

    switch (file.status) {
      case FileStatus.active:
        color = AppColors.success;
        label = 'Aktif Dosya';
        icon = Icons.folder_open_rounded;
      case FileStatus.closed:
        color = AppColors.warning;
        label = 'Kapatılmış Dosya';
        icon = Icons.check_circle_rounded;
      case FileStatus.archived:
        color = AppColors.textSecondary;
        label = 'Arşivlenmiş';
        icon = Icons.archive_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(label, style: AppTypography.labelMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          )),
        ],
      ),
    );
  }

  Widget _buildEmptyTasksState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 48,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'Bu dosyaya ait görev bulunmuyor',
            style: AppTypography.bodyMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(BuildContext context, WidgetRef ref, String action, File file) async {
    switch (action) {
      case 'close':
        final confirmed = await _showConfirmDialog(context, 'Dosyayı Kapat', 'Bu dosyayı kapatmak istediğinize emin misiniz?');
        if (confirmed == true) {
          await ref.read(closeFileProvider(widget.fileId).future);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dosya kapatıldı')));
          }
        }
        break;
      case 'reactivate':
        await ref.read(reactivateFileProvider(widget.fileId).future);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dosya tekrar aktif edildi')));
        }
        break;
      case 'archive':
        final confirmed = await _showConfirmDialog(context, 'Dosyayı Arşivle', 'Bu dosyayı arşivlemek istediğinize emin misiniz?');
        if (confirmed == true) {
          await ref.read(archiveFileProvider(widget.fileId).future);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dosya arşivlendi')));
          }
        }
        break;
      case 'delete':
        final confirmed = await _showConfirmDialog(context, 'Dosyayı Sil', 'Bu dosyayı silmek istediğinize emin misiniz? Bu işlem geri alınamaz.', isDanger: true);
        if (confirmed == true) {
          try {
            await ref.read(deleteFileProvider(widget.fileId).future);
            if (context.mounted) {
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dosya silindi')));
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
            }
          }
        }
        break;
    }
  }

  Future<bool?> _showConfirmDialog(BuildContext context, String title, String message, {bool isDanger = false}) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: isDanger ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
  }

  void _showTaskDetail(BuildContext context, WidgetRef ref, Task task) {}

  Future<void> _completeTask(WidgetRef ref, int taskId) async {
    await ref.read(completeTaskProvider(taskId).future);
  }
}

// Quick Action Button Widget
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
