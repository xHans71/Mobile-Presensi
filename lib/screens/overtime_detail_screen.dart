// lib/screens/overtime_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/overtime_model.dart';
import '../providers/overtime_provider.dart';
import '../theme/app_theme.dart';

class OvertimeDetailScreen extends StatefulWidget {
  final String recordId;
  const OvertimeDetailScreen({super.key, required this.recordId});

  @override
  State<OvertimeDetailScreen> createState() => _OvertimeDetailScreenState();
}

class _OvertimeDetailScreenState extends State<OvertimeDetailScreen> {
  bool _isEditingNotes = false;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OvertimeProvider>();
    final record = provider.records.firstWhere((r) => r.id == widget.recordId, orElse: () => _emptyRecord());

    if (record.id == 'empty') {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Data tidak ditemukan')));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Lembur')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context, record, isDark),
            if (record.status != OvertimeStatus.selesai) _buildTimerSection(context, record, provider, isDark),
            _buildTimelineSection(context, record, isDark),
            _buildNotesSection(context, record, provider, isDark),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  OvertimeRecord _emptyRecord() => OvertimeRecord(id: 'empty', title: '', date: DateTime.now());

  Widget _buildHeader(BuildContext context, OvertimeRecord record, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        border: Border(bottom: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder)),
      ),
      child: Column(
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
                      record.title,
                      style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(record.date),
                      style: GoogleFonts.plusJakartaSans(color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                    ),
                  ],
                ),
              ),
              _StatusChipDetail(status: record.status),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _HeaderStat(label: 'Total Durasi', value: _formatDuration(record.totalDuration), icon: Icons.timer_outlined),
              const SizedBox(width: 24),
              _HeaderStat(label: 'Sesi', value: '${record.sessions.length} Segmen', icon: Icons.layers_outlined),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimerSection(BuildContext context, OvertimeRecord record, OvertimeProvider provider, bool isDark) {
    final bool isRunning = record.status == OvertimeStatus.berjalan;
    final String durationStr = _formatDurationLong(record.totalDuration);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Text(
            isRunning ? 'DURASI BERJALAN' : 'DURASI TERAKUMULASI',
            style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: isRunning ? AppTheme.primary : AppTheme.warning),
          ),
          const SizedBox(height: 8),
          Text(
            durationStr,
            style: GoogleFonts.robotoMono(fontSize: 48, fontWeight: FontWeight.w700),
          ).animate(key: ValueKey(durationStr)).shimmer(duration: 500.ms),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!isRunning)
                _TimerButton(
                  icon: Icons.play_arrow_rounded,
                  color: AppTheme.success,
                  label: 'MULAI',
                  onTap: () => provider.startTimer(record.id),
                ),
              if (isRunning)
                _TimerButton(
                  icon: Icons.pause_rounded,
                  color: AppTheme.warning,
                  label: 'JEDA',
                  onTap: () => provider.pauseTimer(record.id),
                ),
              const SizedBox(width: 24),
              _TimerButton(
                icon: Icons.stop_rounded,
                color: AppTheme.danger,
                label: 'AKHIRI',
                onTap: () => _showEndDialog(context, provider, record),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSection(BuildContext context, OvertimeRecord record, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HISORY SESI', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 20),
          if (record.sessions.isEmpty)
             const Text('Belum ada sesi lembur dimulai.')
          else
            ...record.sessions.asMap().entries.map((entry) {
              final index = entry.key;
              final session = entry.value;
              final isLast = index == record.sessions.length - 1;
              final isActive = session.endTime == null;

              return _TimelineItem(
                index: index + 1,
                session: session,
                isLast: isLast,
                isActive: isActive,
              );
            }),
        ],
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context, OvertimeRecord record, OvertimeProvider provider, bool isDark) {
     if (_isEditingNotes) {
      _notesController.text = record.notes ?? '';
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _notesController,
              maxLines: 5,
              maxLength: 1000,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Edit Catatan', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => setState(() => _isEditingNotes = false), child: const Text('Batal')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    provider.updateNotes(record.id, _notesController.text);
                    setState(() => _isEditingNotes = false);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('CATATAN', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
              IconButton(icon: const Icon(Icons.edit_rounded, size: 20), onPressed: () => setState(() => _isEditingNotes = true)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard.withOpacity(0.5) : AppTheme.lightCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            ),
            child: Text(
              record.notes ?? 'Tambahkan catatan lembur...',
              style: GoogleFonts.plusJakartaSans(
                color: record.notes == null ? (isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary) : (isDark ? AppTheme.darkText : AppTheme.lightText),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEndDialog(BuildContext context, OvertimeProvider provider, OvertimeRecord record) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Akhiri Lembur?'),
        content: const Text('Apakah kamu yakin ingin mengakhiri sesi lembur ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              provider.endTimer(record.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Ya, Akhiri'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}j ${m}m';
  }

  String _formatDurationLong(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _HeaderStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
            const SizedBox(width: 4),
            Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary)),
          ],
        ),
        Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _TimerButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _TimerButton({required this.icon, required this.color, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 36),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final int index;
  final OvertimeSession session;
  final bool isLast;
  final bool isActive;

  const _TimelineItem({required this.index, required this.session, required this.isLast, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeFormat = DateFormat('HH:mm');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isActive ? AppTheme.primary : AppTheme.success,
                  shape: BoxShape.circle,
                  boxShadow: isActive ? [BoxShadow(color: AppTheme.primary.withOpacity(0.5), blurRadius: 4)] : null,
                ),
                child: isActive ? Center(child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))) : null,
              ).animate(onPlay: (c) => isActive ? c.repeat(reverse: true) : c.stop()).scaleXY(begin: 1, end: 1.3),
              if (!isLast)
                Expanded(child: Container(width: 2, color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sesi $index', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14)),
                        Text(
                          '${timeFormat.format(session.startTime)} → ${isActive ? 'sedang berjalan...' : timeFormat.format(session.endTime!)}',
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                        ),
                        if (!isActive && session.endTime!.day != session.startTime.day) ...[
                          const SizedBox(height: 2),
                          Text(
                            '(+1 hari)',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.danger,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    _formatDetailedDuration(session.duration),
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDetailedDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '${h}j ${m}m ${s}s';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }
}

class _StatusChipDetail extends StatelessWidget {
  final OvertimeStatus status;
  const _StatusChipDetail({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case OvertimeStatus.berjalan: color = AppTheme.primary; label = 'BERJALAN'; break;
      case OvertimeStatus.dijeda: color = AppTheme.warning; label = 'DIJEDA'; break;
      case OvertimeStatus.selesai: color = AppTheme.success; label = 'SELESAI'; break;
      default: color = Colors.grey; label = 'BARU';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: GoogleFonts.plusJakartaSans(color: color, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
    );
  }
}
