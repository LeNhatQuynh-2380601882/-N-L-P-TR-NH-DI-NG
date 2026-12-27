import 'package:flutter/material.dart';

import '../../core/database/database_helper.dart';
import '../../core/database/seed_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/models/models.dart';
import '../../core/widgets/responsive_layout.dart';
import 'sign_detail_screen.dart';

/// Màn hình Từ điển ký hiệu:
/// - Lọc theo 4 chủ đề, tìm kiếm theo tên/ý nghĩa.
/// - Responsive 1 cột trên điện thoại, lưới 2 cột trên tablet.
/// - Nhấn vào từng ký hiệu để mở [SignDetailScreen].
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  bool _loading = true;
  String? _error;
  List<ChuDe> _topics = const [];
  List<KyHieu> _signs = const [];
  Map<int, List<BuocThucHien>> _stepsBySignId = const {};

  int? _selectedTopicId;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadDictionary();
  }

  Future<void> _loadDictionary() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    List<ChuDe> topics = const [];
    List<KyHieu> signs = const [];
    final stepsMap = <int, List<BuocThucHien>>{};

    try {
      final db = await DatabaseHelper.instance.database;
      final tRows = await db.query(
        TenBang.chuDe,
        orderBy: 'ThuTuHienThi ASC',
      );
      final sRows = await db.query(
        TenBang.kyHieu,
        orderBy: 'MaKyHieu ASC',
      );
      final bRows = await db.query(
        TenBang.buocThucHien,
        orderBy: 'SoThuTuBuoc ASC',
      );
      topics = tRows.map(ChuDe.fromMap).toList();
      signs = sRows.map(KyHieu.fromMap).toList();
      for (final row in bRows) {
        final step = BuocThucHien.fromMap(row);
        stepsMap.putIfAbsent(step.maKyHieu, () => []).add(step);
      }
    } catch (e) {
      debugPrint('Đọc từ điển từ SQLite thất bại, dùng SeedData: $e');
    }

    if (topics.isEmpty) topics = SeedData.chuDe;
    if (signs.isEmpty) signs = SeedData.kyHieu;
    if (stepsMap.isEmpty) {
      for (final step in SeedData.buocThucHien) {
        stepsMap.putIfAbsent(step.maKyHieu, () => []).add(step);
      }
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _topics = topics;
      _signs = signs;
      _stepsBySignId = stepsMap;
    });
  }

  List<KyHieu> get _filteredSigns {
    final q = _query.trim().toLowerCase();
    return _signs.where((s) {
      if (_selectedTopicId != null && s.maChuDe != _selectedTopicId) {
        return false;
      }
      if (q.isEmpty) return true;
      return s.tenKyHieu.toLowerCase().contains(q) ||
          s.yNghiaMacDinh.toLowerCase().contains(q);
    }).toList();
  }

  String _topicName(int id) {
    for (final t in _topics) {
      if (t.maChuDe == id) return t.tenChuDe;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isTablet = isTabletLayout(context);
    final filtered = _filteredSigns;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.dictTitle),
        actions: const [QuickSettingsActions()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: strings.dictSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(strings.dictAllTopics),
                    selected: _selectedTopicId == null,
                    onSelected: (_) => setState(() => _selectedTopicId = null),
                  ),
                ),
                for (final topic in _topics)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(topic.tenChuDe),
                      selected: _selectedTopicId == topic.maChuDe,
                      onSelected: (_) =>
                          setState(() => _selectedTopicId = topic.maChuDe),
                    ),
                  ),
              ],
            ),
          ),
          if (_error != null)
            ErrorRetryBanner(message: _error!, onRetry: _loadDictionary),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(child: Text(strings.dictEmpty))
                    : isTablet
                        ? GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 2.6,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) =>
                                _buildSignCard(context, filtered[index]),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) =>
                                _buildSignCard(context, filtered[index]),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail(
    ThemeData theme,
    KyHieu sign,
    bool isSos,
    bool hasAi,
  ) {
    final fallback = CircleAvatar(
      radius: 26,
      backgroundColor: isSos
          ? const Color(0xFFDC2626)
          : theme.colorScheme.primaryContainer,
      child: Icon(
        isSos
            ? Icons.warning_amber
            : (hasAi ? Icons.pan_tool : Icons.sign_language),
        color: isSos ? Colors.white : theme.colorScheme.onPrimaryContainer,
      ),
    );
    final url = sign.urlHinhMinhHoa;
    if (url == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        url,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }

  Widget _buildSignCard(BuildContext context, KyHieu sign) {
    final theme = Theme.of(context);
    final isSos = sign.mucDoKhanCap;
    final hasAi = sign.maNhanDienAI != null;

    return Card(
      child: ListTile(
        leading: _buildThumbnail(theme, sign, isSos, hasAi),
        title: Row(
          children: [
            Expanded(
              child: Text(
                sign.tenKyHieu,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSos) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppStrings.of(context).dictEmergencyBadge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          sign.yNghiaMacDinh,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SignDetailScreen(
                kyHieu: sign,
                buocThucHien: _stepsBySignId[sign.maKyHieu] ?? const [],
                tenChuDe: _topicName(sign.maChuDe),
              ),
            ),
          );
        },
      ),
    );
  }
}
