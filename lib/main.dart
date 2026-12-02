import 'package:flutter/material.dart';
import 'theme.dart';
import 'services/server_api.dart';

void main() {
  runApp(const ServerMonitorApp());
}

class ServerMonitorApp extends StatelessWidget {
  const ServerMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Infinix Server Monitor',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _pages = const [
    DashboardTab(),
    TasksTab(),
    ProjectsTab(),
    DatabasesTab(),
    SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_index]),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
          14,
          6,
          14,
          MediaQuery.of(context).viewPadding.bottom + 16,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderSlate),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.grid_view_rounded,
                label: 'Node',
                active: _index == 0,
                onTap: () => setState(() => _index = 0),
              ),
              _NavItem(
                icon: Icons.show_chart_rounded,
                label: 'Tasks',
                active: _index == 1,
                onTap: () => setState(() => _index = 1),
              ),
              _NavItem(
                icon: Icons.code_rounded,
                label: 'Services',
                active: _index == 2,
                onTap: () => setState(() => _index = 2),
              ),
              _NavItem(
                icon: Icons.storage_rounded,
                label: 'PGSQL',
                active: _index == 3,
                onTap: () => setState(() => _index = 3),
              ),
              _NavItem(
                icon: Icons.shield_outlined,
                label: 'Tunnel',
                active: _index == 4,
                onTap: () => setState(() => _index = 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.cyan.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: active ? Border.all(color: AppColors.cyan.withOpacity(0.35)) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: active ? AppColors.cyan : AppColors.textDim),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontFamily: 'monospace',
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppColors.cyan : AppColors.textDim,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= TAB 1: NODE DASHBOARD =================
class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;
  bool _testingSpeed = false;
  double? _downMbps;
  int? _pingMs;

  Future<void> _runSpeedtest() async {
    setState(() => _testingSpeed = true);
    try {
      final res = await ServerApi.runSpeedtest();
      if (!mounted) return;
      setState(() {
        _downMbps = (res['downMbps'] as num?)?.toDouble();
        _pingMs = (res['pingMs'] as num?)?.toInt();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _testingSpeed = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ServerApi.getHealth();
      setState(() => _data = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  String _formatUptime(int s) {
    final d = s ~/ 86400;
    final h = (s % 86400) ~/ 3600;
    final m = (s % 3600) ~/ 60;
    return d > 0 ? '${d}d ${h}h' : '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final connected = _data != null && _error == null;
    final cpu = _data?['cpu'] ?? {};
    final mem = _data?['memory'] ?? {};
    final storage = _data?['storage'] ?? {};
    final battery = _data?['battery'] ?? {};

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.cyan,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          // Hero Smartphone Server Flex Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F1E36), Color(0xFF0B1426), AppColors.bgObsidian],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.cyan.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: (connected ? AppColors.emerald : AppColors.rose).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (connected ? AppColors.emerald : AppColors.rose).withOpacity(0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 7, color: connected ? AppColors.emerald : AppColors.rose),
                          const SizedBox(width: 6),
                          Text(
                            connected ? 'PHONE SERVER • ONLINE' : 'OFFLINE',
                            style: TextStyle(
                              fontSize: 10,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700,
                              color: connected ? AppColors.emerald : AppColors.rose,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.smartphone_rounded, color: AppColors.cyan, size: 20),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _data?['serverName'] ?? 'Infinix Note 12 VIP',
                  style: const TextStyle(
                    fontSize: 19,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Model X670 • Powered by Smartphone',
                  style: TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.cyan),
                ),
                const SizedBox(height: 12),
                const Divider(color: AppColors.borderSlate, height: 1),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 2.7,
                  children: [
                    const _SpecBox(label: 'SOC / ARCH', value: 'Helio G96 (8-Core)'),
                    const _SpecBox(label: 'MEMORY / DISK', value: '8GB RAM • 256GB'),
                    const _SpecBox(label: 'OS / RUNTIME', value: 'Android 13 • Termux'),
                    _SpecBox(
                      label: 'UPTIME / IP',
                      value: connected
                          ? '${_formatUptime(_data?['uptimeSeconds'] ?? 0)} • ${_data?['ip']}'
                          : 'Not connected',
                      valueColor: AppColors.emerald,
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.rose.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.rose.withOpacity(0.3)),
              ),
              child: Text(_error!, style: const TextStyle(color: AppColors.rose, fontSize: 11, fontFamily: 'monospace')),
            ),
          ],

          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'LIVE TELEMETRY',
                style: TextStyle(fontSize: 12, fontFamily: 'monospace', fontWeight: FontWeight.w700, color: AppColors.textMuted),
              ),
              IconButton(
                onPressed: _loading ? null : _load,
                icon: _loading
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.refresh_rounded, color: AppColors.cyan, size: 20),
              ),
            ],
          ),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.15,
            children: [
              _MetricCard(
                label: 'CPU LOAD',
                icon: Icons.memory_rounded,
                accent: AppColors.cyan,
                value: '${cpu['percent'] ?? 0}%',
                progress: ((cpu['percent'] ?? 0) as num).toDouble() / 100,
                sub: (cpu['loadAvg'] as List?)?.join(' / ') ?? '-',
              ),
              _MetricCard(
                label: 'MEMORY',
                icon: Icons.developer_board_rounded,
                accent: AppColors.emerald,
                value: '${((mem['usedMb'] ?? 0) / 1024).toStringAsFixed(1)} / ${((mem['totalMb'] ?? 0) / 1024).toStringAsFixed(1)}G',
                progress: ((mem['percent'] ?? 0) as num).toDouble() / 100,
                sub: '${mem['percent'] ?? 0}% allocated',
              ),
              _MetricCard(
                label: 'STORAGE',
                icon: Icons.sd_storage_rounded,
                accent: AppColors.violet,
                value: '${storage['percent'] ?? 0}%',
                progress: ((storage['percent'] ?? 0) as num).toDouble() / 100,
                sub: '${storage['usedGb'] ?? 0}G / ${storage['totalGb'] ?? 0}G',
              ),
              _MetricCard(
                label: 'BATTERY & TEMP',
                icon: Icons.battery_charging_full_rounded,
                accent: AppColors.amber,
                value: battery['available'] == true
                    ? '${battery['percentage']}% • ${battery['temperature']}°C'
                    : _formatUptime(_data?['uptimeSeconds'] ?? 0),
                progress: battery['available'] == true
                    ? ((battery['percentage'] ?? 0) as num).toDouble() / 100
                    : 0.8,
                sub: battery['available'] == true ? '${battery['status']}' : 'Uptime',
              ),
            ],
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSlate),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.speed_rounded, color: AppColors.cyan, size: 18),
                        SizedBox(width: 8),
                        Text('NETWORK SPEEDTEST', style: TextStyle(fontSize: 12, fontFamily: 'monospace', fontWeight: FontWeight.w700)),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: _testingSpeed ? null : _runSpeedtest,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.cyan.withOpacity(0.5)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      child: Text(
                        _testingSpeed ? 'TESTING...' : 'RUN TEST',
                        style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.cyan, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SpecBox(
                        label: 'DOWNLOAD',
                        value: _testingSpeed ? '...' : (_downMbps != null ? '$_downMbps Mbps' : '- Mbps'),
                        valueColor: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SpecBox(
                        label: 'PING',
                        value: _testingSpeed ? '...' : (_pingMs != null ? '$_pingMs ms' : '- ms'),
                        valueColor: AppColors.amber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SpecBox({required this.label, required this.value, this.valueColor = AppColors.textPrimary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bgObsidian.withOpacity(0.75),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSlate),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, fontFamily: 'monospace', color: AppColors.textDim)),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.w700, color: valueColor),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final String value;
  final double progress;
  final String sub;

  const _MetricCard({
    required this.label,
    required this.icon,
    required this.accent,
    required this.value,
    required this.progress,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSlate),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: AppColors.textMuted)),
              Icon(icon, color: accent, size: 17),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, fontFamily: 'monospace', fontWeight: FontWeight.w800, color: Colors.white),
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: AppColors.borderSlate,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: AppColors.textDim),
          ),
        ],
      ),
    );
  }
}

// ================= TAB 2: PROCESS MONITOR =================
class TasksTab extends StatefulWidget {
  const TasksTab({super.key});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  List<dynamic> _tasks = [];
  String _sort = 'cpu';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ServerApi.getTasks(sort: _sort);
      setState(() => _tasks = (res['tasks'] as List?) ?? []);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('PROCESS MONITOR', style: TextStyle(fontSize: 16, fontFamily: 'monospace', fontWeight: FontWeight.w800)),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'cpu', label: Text('CPU', style: TextStyle(fontSize: 11, fontFamily: 'monospace'))),
                  ButtonSegment(value: 'mem', label: Text('MEM', style: TextStyle(fontSize: 11, fontFamily: 'monospace'))),
                ],
                selected: {_sort},
                onSelectionChanged: (v) {
                  setState(() => _sort = v.first);
                  _load();
                },
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_error!, style: const TextStyle(color: AppColors.rose, fontFamily: 'monospace', fontSize: 12)),
          ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    itemCount: _tasks.length,
                    itemBuilder: (_, i) {
                      final t = _tasks[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.cardDark,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderSlate),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '#${t['pid']}  ${t['name'] ?? '-'}',
                                    style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'CPU ${t['cpuPercent']}% • RAM ${t['memMb']} MB',
                                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.cyan),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                await ServerApi.killTask(t['pid'] as int);
                                _load();
                              },
                              child: const Text('SIGTERM', style: TextStyle(color: AppColors.rose, fontFamily: 'monospace', fontSize: 11)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

// ================= TAB 3: PM2 SERVICES =================
class ProjectsTab extends StatefulWidget {
  const ProjectsTab({super.key});

  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {
  List<dynamic> _projects = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ServerApi.getProjects();
      setState(() => _projects = (res['projects'] as List?) ?? []);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          const Text('PM2 SERVICES', style: TextStyle(fontSize: 16, fontFamily: 'monospace', fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.rose, fontFamily: 'monospace', fontSize: 12)),
          if (_loading) const Center(child: CircularProgressIndicator()),
          ..._projects.map((p) {
            final online = p['status'] == 'online';
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderSlate),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p['name'] ?? '-', style: const TextStyle(fontFamily: 'monospace', fontSize: 15, fontWeight: FontWeight.w700)),
                      Text(
                        (p['status'] ?? 'unknown').toString().toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: online ? AppColors.emerald : AppColors.rose,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'CPU ${p['cpu']}% • RAM ${p['memMb']} MB • Restarts: ${p['restarts']}',
                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () async {
                          await ServerApi.projectAction(p['name'], online ? 'stop' : 'start');
                          _load();
                        },
                        child: Text(online ? 'Stop' : 'Start', style: const TextStyle(fontFamily: 'monospace')),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian),
                        onPressed: () async {
                          await ServerApi.projectAction(p['name'], 'restart');
                          _load();
                        },
                        child: const Text('Restart', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ================= TAB 4: POSTGRESQL =================
class DatabasesTab extends StatefulWidget {
  const DatabasesTab({super.key});

  @override
  State<DatabasesTab> createState() => _DatabasesTabState();
}

class _DatabasesTabState extends State<DatabasesTab> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ServerApi.getDatabases();
      setState(() => _data = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final running = _data?['running'] == true;
    final dbs = (_data?['databases'] as List?) ?? [];

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('POSTGRESQL', style: TextStyle(fontSize: 16, fontFamily: 'monospace', fontWeight: FontWeight.w800)),
              Text(
                running ? 'LISTENING :5432' : 'OFFLINE',
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  color: running ? AppColors.emerald : AppColors.rose,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.rose, fontFamily: 'monospace', fontSize: 12)),
          if (_loading) const Center(child: CircularProgressIndicator()),
          ...dbs.map((db) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSlate),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(db['name'] ?? '-', style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700)),
                        Text('${db['sizeMb']} MB • :5432', style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.cyan)),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        final res = await ServerApi.backupDatabase(db['name']);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('pg_dump OK: ${res['fileName']}')),
                        );
                      },
                      child: const Text('pg_dump', style: TextStyle(fontFamily: 'monospace', fontSize: 11)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ================= TAB 5: TUNNEL SETTINGS =================
class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final _urlCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();
  final _cfIdCtrl = TextEditingController();
  final _cfSecretCtrl = TextEditingController();
  bool _sshRunning = false;
  bool _sshLoading = false;

  @override
  void initState() {
    super.initState();
    ServerApi.loadConfig().then((cfg) {
      _urlCtrl.text = cfg.baseUrl.isEmpty ? 'https://node.itkoplak.my.id' : cfg.baseUrl;
      _tokenCtrl.text = cfg.apiToken;
      _cfIdCtrl.text = cfg.cfClientId;
      _cfSecretCtrl.text = cfg.cfClientSecret;
      if (cfg.isConfigured) _loadSsh();
    });
  }

  Future<void> _loadSsh() async {
    try {
      final res = await ServerApi.getSshStatus();
      if (mounted) setState(() => _sshRunning = res['running'] == true);
    } catch (_) {}
  }

  Future<void> _toggleSsh() async {
    setState(() => _sshLoading = true);
    try {
      final res = await ServerApi.toggleSsh();
      if (!mounted) return;
      setState(() => _sshRunning = res['running'] == true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'SSH updated')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _sshLoading = false);
    }
  }

  Future<void> _save() async {
    await ServerApi.saveConfig(ServerConfig(
      baseUrl: _urlCtrl.text,
      apiToken: _tokenCtrl.text,
      cfClientId: _cfIdCtrl.text,
      cfClientSecret: _cfSecretCtrl.text,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Konfigurasi private tunnel tersimpan!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      children: [
        const Text('ZERO-TRUST TUNNEL', style: TextStyle(fontSize: 16, fontFamily: 'monospace', fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Tersimpan terenkripsi di perangkat ini.', style: TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.textMuted)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _sshRunning ? AppColors.emerald.withOpacity(0.5) : AppColors.borderSlate),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('REMOTE SSH (PuTTY)', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, fontSize: 13)),
                  Text(
                    _sshRunning ? 'ONLINE • Port 8022 aktif' : 'OFFLINE • Aman & terkunci',
                    style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: _sshRunning ? AppColors.emerald : AppColors.textMuted),
                  ),
                ],
              ),
              Switch(
                value: _sshRunning,
                activeColor: AppColors.emerald,
                onChanged: _sshLoading ? null : (_) => _toggleSsh(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _urlCtrl,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: AppColors.cyan),
          decoration: const InputDecoration(labelText: 'CLOUDFLARE_TUNNEL_URL', filled: true, fillColor: AppColors.cardDark),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _tokenCtrl,
          obscureText: true,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          decoration: const InputDecoration(labelText: 'BEARER_API_TOKEN', filled: true, fillColor: AppColors.cardDark),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _cfIdCtrl,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          decoration: const InputDecoration(labelText: 'CF_ACCESS_CLIENT_ID (Opsional)', filled: true, fillColor: AppColors.cardDark),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _cfSecretCtrl,
          obscureText: true,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          decoration: const InputDecoration(labelText: 'CF_ACCESS_CLIENT_SECRET (Opsional)', filled: true, fillColor: AppColors.cardDark),
        ),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.cyan,
            foregroundColor: AppColors.bgObsidian,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: _save,
          child: const Text('SAVE & VERIFY TUNNEL', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
