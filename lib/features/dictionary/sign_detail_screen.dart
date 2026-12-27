import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/models.dart';
import '../../core/session/session.dart';
import '../../core/widgets/responsive_layout.dart';
import '../hand_tracking/data/default_gesture_templates.dart';
import '../hand_tracking/models/gesture_template.dart';
import '../hand_tracking/widgets/template_guide_painter.dart';
import '../tts_emergency/tts_service.dart';

/// Màn hình thứ 6: Chi tiết ký hiệu trong Từ điển.
class SignDetailScreen extends StatefulWidget {
  const SignDetailScreen({
    super.key,
    required this.kyHieu,
    required this.buocThucHien,
    required this.tenChuDe,
  });

  final KyHieu kyHieu;
  final List<BuocThucHien> buocThucHien;
  final String tenChuDe;

  @override
  State<SignDetailScreen> createState() => _SignDetailScreenState();
}

class _SignDetailScreenState extends State<SignDetailScreen> {
  bool _speaking = false;

  Future<void> _speakSample() async {
    setState(() => _speaking = true);
    try {
      await TtsService.instance.speak(
        widget.kyHieu.yNghiaMacDinh,
        speechRate: Session.instance.currentUser?.tocDoDocTTS ?? 0.5,
      );
    } catch (e) {
      debugPrint('Phát âm mẫu thất bại: $e');
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final isTablet = isTabletLayout(context);
    final template = widget.kyHieu.maNhanDienAI != null
        ? DefaultGestureTemplates.byId[widget.kyHieu.maNhanDienAI!]
        : null;

    final visual = Container(
      height: isTablet ? 280 : 210,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      // Ưu tiên ảnh minh họa trong assets/images/; nếu thiếu ảnh thì dùng
      // khung hướng dẫn vẽ tay (nếu có mẫu AI), cuối cùng là icon mặc định.
      child: widget.kyHieu.urlHinhMinhHoa != null
          ? Image.asset(
              widget.kyHieu.urlHinhMinhHoa!,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _fallbackVisual(theme, template),
            )
          : _fallbackVisual(theme, template),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text(widget.tenChuDe)),
            if (widget.kyHieu.mucDoKhanCap)
              Chip(
                avatar: const Icon(
                  Icons.warning_amber,
                  size: 18,
                  color: Colors.white,
                ),
                label: Text(
                  strings.dictEmergencyBadge,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: const Color(0xFFDC2626),
              ),
            if (widget.kyHieu.maNhanDienAI != null)
              Chip(
                avatar: const Icon(Icons.videocam, size: 18),
                label: Text('AI: ${widget.kyHieu.maNhanDienAI}'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          widget.kyHieu.yNghiaMacDinh,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _speaking ? null : _speakSample,
            icon: _speaking
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.volume_up),
            label: Text(strings.dictSpeakSample),
          ),
        ),
        if (widget.kyHieu.giaiThichTamLy != null &&
            widget.kyHieu.giaiThichTamLy!.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            strings.dictPsychologyTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.kyHieu.giaiThichTamLy!,
            style: theme.textTheme.bodyLarge,
          ),
        ],
        if (widget.buocThucHien.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            strings.dictStepsTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          for (final step in widget.buocThucHien)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 14,
                    child: Text('${step.soThuTuBuoc}'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      step.noiDungHuongDan,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kyHieu.tenKyHieu),
        actions: const [QuickSettingsActions()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: isTablet
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: visual),
                  const SizedBox(width: 24),
                  Expanded(flex: 3, child: details),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  visual,
                  const SizedBox(height: 16),
                  details,
                ],
              ),
      ),
    );
  }

  Widget _fallbackVisual(ThemeData theme, GestureTemplate? template) {
    if (template != null) {
      return CustomPaint(painter: TemplateGuidePainter(template: template));
    }
    return _placeholderIcon(theme);
  }

  Widget _placeholderIcon(ThemeData theme) {
    return Center(
      child: Icon(
        Icons.sign_language,
        size: 64,
        color: theme.colorScheme.primaryContainer,
      ),
    );
  }
}
