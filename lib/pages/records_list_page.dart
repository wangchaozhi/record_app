import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/record.dart';
import '../services/api_service.dart';

class RecordsListPage extends StatefulWidget {
  const RecordsListPage({super.key});

  @override
  State<RecordsListPage> createState() => _RecordsListPageState();
}

class _RecordsListPageState extends State<RecordsListPage> {
  late Future<List<Record>> _future;
  int _countYear = 0;
  int _countMonth = 0;
  int _countWeek = 0;

  @override
  void initState() {
    super.initState();
    _future = ApiService.listRecords();
    _loadStats();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = ApiService.listRecords();
    });
    await _loadStats();
  }

  DateTime _startOfYear(DateTime d) => DateTime(d.year, 1, 1, 0, 0, 0);
  DateTime _endOfYear(DateTime d) => DateTime(d.year, 12, 31, 23, 59, 59, 999);

  DateTime _startOfMonth(DateTime d) => DateTime(d.year, d.month, 1, 0, 0, 0);
  DateTime _endOfMonth(DateTime d) {
    final firstNextMonth = (d.month == 12)
        ? DateTime(d.year + 1, 1, 1)
        : DateTime(d.year, d.month + 1, 1);
    final lastDay = firstNextMonth.subtract(const Duration(milliseconds: 1));
    return lastDay;
  }

  // ISO 周：周一为一周开始
  DateTime _startOfWeek(DateTime d) {
    final weekday = d.weekday; // Mon=1 ... Sun=7
    final diffToMon = weekday - DateTime.monday;
    final start = DateTime(d.year, d.month, d.day).subtract(Duration(days: diffToMon));
    return DateTime(start.year, start.month, start.day, 0, 0, 0);
    }
  DateTime _endOfWeek(DateTime d) {
    final start = _startOfWeek(d);
    final end = start.add(const Duration(days: 7)).subtract(const Duration(milliseconds: 1));
    return end;
  }

  Future<void> _loadStats() async {
    try {
      final now = DateTime.now();
      final cy = await ApiService.countRecordsBetween(_startOfYear(now), _endOfYear(now));
      final cm = await ApiService.countRecordsBetween(_startOfMonth(now), _endOfMonth(now));
      final cw = await ApiService.countRecordsBetween(_startOfWeek(now), _endOfWeek(now));
      setState(() {
        _countYear = cy;
        _countMonth = cm;
        _countWeek = cw;
      });
    } catch (e) {
      // 统计失败不影响主界面，静默处理
      debugPrint('Failed to load stats: $e');
    }
  }

  Future<void> _quickAdd() async {
    await _showAddDialog();
  }

  Future<void> _deleteRecord(int id) async {
    try {
      await ApiService.deleteRecord(id);
      await _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('删除成功')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('健康记录'),
      ),
      body: FutureBuilder<List<Record>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            String errorMessage = '未知错误';
            try {
              final error = snapshot.error;
              if (error != null) {
                errorMessage = error.toString();
              }
            } catch (e) {
              errorMessage = '加载数据时发生错误';
            }
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      '加载失败',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      errorMessage,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('重试'),
                    ),
                  ],
                ),
              ),
            );
          }
          final items = snapshot.data ?? const <Record>[];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StatsBar(year: _countYear, month: _countMonth, week: _countWeek),
                    const SizedBox(height: 16),
                    const Text('还没有记录'),
                  ],
                ),
              ),
            );
          }
          final listView = ListView(
            children: [
              _StatsBar(year: _countYear, month: _countMonth, week: _countWeek),
              const Divider(height: 1),
              ...List.generate(items.length, (index) {
                final r = items[index];
                // Web 平台不支持滑动删除，使用普通 ListTile
                if (kIsWeb) {
                  return ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(_formatDate(r.occurredAt)),
                    subtitle: Text('持续 ${r.durationMinutes} 分钟${r.note.isEmpty ? '' : ' · ${r.note}'}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_formatTime(r.occurredAt)),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteRecord(r.id),
                          tooltip: '删除',
                        ),
                      ],
                    ),
                  );
                }
                return _SwipeReveal(
                  key: ValueKey('record-${r.id}'),
                  actionWidth: 88,
                  action: (context) => SizedBox(
                    width: 88,
                    height: double.infinity,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(),
                      ),
                      onPressed: () => _deleteRecord(r.id),
                      icon: const Icon(Icons.delete),
                      label: const Text('删除'),
                    ),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(_formatDate(r.occurredAt)),
                    subtitle: Text('持续 ${r.durationMinutes} 分钟${r.note.isEmpty ? '' : ' · ${r.note}'}'),
                    trailing: Text(_formatTime(r.occurredAt)),
                  ),
                );
              }),
            ],
          );
          
          // Web 平台不支持下拉刷新，直接返回 ListView
          if (kIsWeb) {
            return listView;
          }
          
          return RefreshIndicator(
            onRefresh: _refresh,
            child: listView,
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: 200,
            height: 48,
            child: Center(
              child: ElevatedButton(
                onPressed: _quickAdd,
                child: const Text('健康记录'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _two(int n) => n.toString().padLeft(2, '0');
  String _formatDate(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
  String _formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  Future<void> _showAddDialog() async {
    DateTime selected = DateTime.now();
    final noteController = TextEditingController();
    final durationController = TextEditingController(text: '1');

    String weekdayLabel(DateTime d) {
      const names = ['一', '二', '三', '四', '五', '六', '日'];
      return '周${names[d.weekday - 1]}';
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('新增运动记录'),
          content: StatefulBuilder(
            builder: (context, setModalState) {
              Future<void> pickDateTime() async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selected,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date == null) return;
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(selected),
                );
                if (time == null) return;
                setModalState(() {
                  selected = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  );
                });
              }

              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: pickDateTime,
                            child: Text(
                              '${_formatDate(selected)} ${_formatTime(selected)}',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(weekdayLabel(selected)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '持续时间（分钟）',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: '备注',
                        border: OutlineInputBorder(),
                      ),
                      minLines: 1,
                      maxLines: 3,
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final minutes =
                      int.tryParse(durationController.text.trim());
                  final duration = (minutes == null || minutes <= 0)
                      ? 1
                      : minutes;
                  await ApiService.createRecord(
                    occurredAt: selected,
                    durationMinutes: duration,
                    note: noteController.text.trim(),
                  );
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  await _refresh();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('添加成功')),
                    );
                  }
                } catch (e) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(content: Text('添加失败: $e')),
                    );
                  }
                }
              },
              child: const Text('确认新增'),
            ),
          ],
        );
      },
    );
  }
}

class _SwipeReveal extends StatefulWidget {
  final Widget child;
  final double actionWidth;
  final WidgetBuilder action;
  const _SwipeReveal({
    super.key,
    required this.child,
    required this.actionWidth,
    required this.action,
  });

  @override
  State<_SwipeReveal> createState() => _SwipeRevealState();
}

class _SwipeRevealState extends State<_SwipeReveal> {
  double _offset = 0; // 0..actionWidth

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _offset = (_offset - details.delta.dx).clamp(0, widget.actionWidth);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    // 不自动复原：保持当前位置；可按需加阈值逻辑
    setState(() {
      if (_offset < 0) _offset = 0;
      if (_offset > widget.actionWidth) _offset = widget.actionWidth;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: Stack(
        children: [
          // 操作区域（固定在右侧，固定宽度）
          Positioned.fill(
            child: Row(
              children: [
                Expanded(child: Container()),
                // 右侧删除按钮，跟随手势被“拉”出来
                IgnorePointer(
                  ignoring: _offset == 0,
                  child: ClipRect(
                    child: Transform.translate(
                      offset: Offset(
                        (widget.actionWidth - _offset).clamp(0, widget.actionWidth),
                        0,
                      ),
                      child: SizedBox(
                        width: widget.actionWidth,
                        height: double.infinity,
                        child: widget.action(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 内容区域，随偏移左移，露出右侧按钮
          Transform.translate(
            offset: Offset(-_offset, 0),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  final int year;
  final int month;
  final int week;
  const _StatsBar({required this.year, required this.month, required this.week});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatTile(label: '今年', value: year),
          _StatTile(label: '本月', value: month),
          _StatTile(label: '本周', value: week),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final int value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text('$value', style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}


