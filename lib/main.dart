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
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const RemoteTerminalPage()),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.cyan.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cyan.withOpacity(0.45)),
                            ),
                            child: const Text(
                              '>_ TERM',
                              style: TextStyle(fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.w800, color: AppColors.cyan),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.smartphone_rounded, color: AppColors.cyan, size: 20),
                      ],
                    ),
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

          const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSlate),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TUNNEL INGRESS ROUTES', style: TextStyle(fontFamily: 'monospace', fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
              SizedBox(height: 8),
              _SpecBox(label: 'node.itkoplak.my.id  [PRIVATE]', value: '→ http://127.0.0.1:3000', valueColor: AppColors.cyan),
              SizedBox(height: 6),
              _SpecBox(label: 'mail@itkoplak.my.id  [EMAIL]', value: '→ Cloudflare Email Routing', valueColor: AppColors.emerald),
            ],
          ),
        ),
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
                        label: 'WIFI SSID',
                        value: _data?['wifi']?['available'] == true
                            ? '${_data!['wifi']['ssid']} (${_data!['wifi']['rssi']}dBm)'
                            : 'Wi-Fi Connected',
                        valueColor: AppColors.emerald,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SpecBox(
                        label: 'LOCAL IP / GW',
                        value: '${_data?['ip'] ?? '-'} / ${_data?['wifi']?['gateway'] ?? '-'}',
                        valueColor: AppColors.cyan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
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

  Future<void> _showAddDialog() async {
    final nameCtrl = TextEditingController();
    final repoCtrl = TextEditingController();
    final cmdCtrl = TextEditingController(text: 'node index.js');
    final portCtrl = TextEditingController(text: '8080');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('DEPLOY NEW PROJECT', style: TextStyle(fontFamily: 'monospace', fontSize: 15)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Project Name')),
              TextField(controller: repoCtrl, decoration: const InputDecoration(labelText: 'Git Repo URL (opsional)')),
              TextField(controller: cmdCtrl, decoration: const InputDecoration(labelText: 'Start Command')),
              TextField(controller: portCtrl, decoration: const InputDecoration(labelText: 'Port')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ServerApi.addProject(
                  name: nameCtrl.text.trim(),
                  repoUrl: repoCtrl.text.trim(),
                  startCmd: cmdCtrl.text.trim(),
                  port: portCtrl.text.trim(),
                );
                _load();
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
              }
            },
            child: const Text('Deploy'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditEnv(String name) async {
    final res = await ServerApi.getProjectEnv(name);
    if (!mounted) return;
    final envCtrl = TextEditingController(text: (res['content'] ?? '').toString());
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: Text('EDIT: $name', style: const TextStyle(fontFamily: 'monospace', fontSize: 14)),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: envCtrl,
            maxLines: 8,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.emerald),
            decoration: const InputDecoration(labelText: '.env', filled: true, fillColor: AppColors.cardDeep),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final r = await ServerApi.pullProject(name);
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Git Pull: ${r['output']}')));
              _load();
            },
            child: const Text('GIT PULL', style: TextStyle(color: AppColors.emerald, fontFamily: 'monospace')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian),
            onPressed: () async {
              Navigator.pop(ctx);
              await ServerApi.saveProjectEnv(name, envCtrl.text);
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('.env disimpan & PM2 di-restart!')));
              _load();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showLogs(String name) async {
    final res = await ServerApi.getProjectLogs(name);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDeep,
        title: Text('LOGS: $name', style: const TextStyle(fontFamily: 'monospace', fontSize: 14)),
        content: SingleChildScrollView(
          child: Text((res['logs'] ?? 'No logs').toString(), style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('PM2 SERVICES', style: TextStyle(fontSize: 16, fontFamily: 'monospace', fontWeight: FontWeight.w800)),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian, padding: const EdgeInsets.symmetric(horizontal: 12)),
                onPressed: _showAddDialog,
                child: const Text('+ ADD', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w800, fontSize: 11)),
              ),
            ],
          ),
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
                        'PORT:${p['port'] ?? '-'} • ${(p['status'] ?? '').toString().toUpperCase()}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: online ? AppColors.emerald : AppColors.rose,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text('dir: ${p['cwd'] ?? '-'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: AppColors.cyan)),
                  const SizedBox(height: 3),
                  Text(
                    'CPU ${p['cpu']}% • RAM ${p['memMb']} MB • Restarts: ${p['restarts']}',
                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      OutlinedButton(onPressed: () => _showEditEnv(p['name']), child: const Text('Edit', style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: AppColors.amber))),
                      OutlinedButton(onPressed: () => _showLogs(p['name']), child: const Text('Logs', style: TextStyle(fontFamily: 'monospace', fontSize: 11))),
                      OutlinedButton(
                        onPressed: () async {
                          await ServerApi.projectAction(p['name'], online ? 'stop' : 'start');
                          _load();
                        },
                        child: Text(online ? 'Stop' : 'Start', style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian),
                        onPressed: () async {
                          await ServerApi.projectAction(p['name'], 'restart');
                          _load();
                        },
                        child: const Text('Restart', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, fontSize: 11)),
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

  Future<void> _showCreateDb() async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('CREATE DATABASE', style: TextStyle(fontFamily: 'monospace', fontSize: 15)),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Nama Database (huruf/angka/_)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ServerApi.createDatabase(ctrl.text.trim());
                _load();
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSqlDialog(String dbName) async {
    final sqlCtrl = TextEditingController(text: "SELECT tablename FROM pg_tables WHERE schemaname = 'public';");
    String output = '';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AppColors.cardDark,
          title: Text('SQL: $dbName', style: const TextStyle(fontFamily: 'monospace', fontSize: 14)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('postgresql://127.0.0.1:5432/$dbName', style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.cyan)),
                const SizedBox(height: 8),
                TextField(controller: sqlCtrl, maxLines: 3, style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                if (output.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: AppColors.cardDeep,
                    child: Text(output, style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.emerald)),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian),
              onPressed: () async {
                try {
                  final r = await ServerApi.queryDatabase(dbName, sqlCtrl.text);
                  setS(() => output = (r['output'] ?? 'OK').toString());
                } catch (e) {
                  setS(() => output = '$e');
                }
              },
              child: const Text('Run SQL'),
            ),
          ],
        ),
      ),
    );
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((_data?['version'] ?? 'POSTGRESQL').toString().toUpperCase(), style: const TextStyle(fontSize: 15, fontFamily: 'monospace', fontWeight: FontWeight.w800)),
                  Text(
                    running ? 'LISTENING :5432 • ${_data?['pgData'] ?? ''}' : 'OFFLINE',
                    style: TextStyle(fontSize: 10, fontFamily: 'monospace', color: running ? AppColors.emerald : AppColors.rose),
                  ),
                ],
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian, padding: const EdgeInsets.symmetric(horizontal: 10)),
                onPressed: _showCreateDb,
                child: const Text('+ NEW DB', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w800, fontSize: 11)),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(db['name'] ?? '-', style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, fontSize: 15)),
                        Text('${db['sizeMb']} MB • :5432', style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.cyan)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('path: ${_data?['pgData'] ?? '\$PGDATA'}/base', style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: AppColors.textDim)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final res = await ServerApi.backupDatabase(db['name']);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('pg_dump OK: ${res['fileName']}')));
                            },
                            child: const Text('pg_dump', style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.cyan)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showSqlDialog(db['name']),
                            child: const Text('Edit', style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.amber)),
                          ),
                        ),
                        if (db['name'] != 'postgres') ...[
                          const SizedBox(width: 6),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                await ServerApi.dropDatabase(db['name']);
                                _load();
                              },
                              child: const Text('Drop', style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.rose)),
                            ),
                          ),
                        ],
                      ],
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
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSlate),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TUNNEL INGRESS ROUTES', style: TextStyle(fontFamily: 'monospace', fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
              SizedBox(height: 8),
              _SpecBox(label: 'node.itkoplak.my.id  [PRIVATE]', value: '→ http://127.0.0.1:3000', valueColor: AppColors.cyan),
              SizedBox(height: 6),
              _SpecBox(label: 'mail@itkoplak.my.id  [EMAIL]', value: '→ Cloudflare Email Routing', valueColor: AppColors.emerald),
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

// ================= REMOTE TERMINAL PAGE =================
class RemoteTerminalPage extends StatefulWidget {
  const RemoteTerminalPage({super.key});

  @override
  State<RemoteTerminalPage> createState() => _RemoteTerminalPageState();
}

class _RemoteTerminalPageState extends State<RemoteTerminalPage> {
  final _cmdCtrl = TextEditingController();
  final List<Map<String, String>> _history = [
    {'cmd': 'uname -a', 'out': 'Connected to Infinix-Note12-VIP via Cloudflare Tunnel.'}
  ];
  bool _running = false;

  Future<void> _run(String cmd) async {
    final c = cmd.trim();
    if (c.isEmpty) return;
    if (c == 'clear') {
      setState(() => _history.clear());
      return;
    }
    setState(() => _running = true);
    try {
      final res = await ServerApi.execTerminal(c);
      setState(() => _history.add({'cmd': c, 'out': (res['output'] ?? '').toString()}));
    } catch (e) {
      setState(() => _history.add({'cmd': c, 'out': 'Error: $e'}));
    } finally {
      setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cardDark,
        title: const Text('TERMUX REMOTE SHELL', style: TextStyle(fontFamily: 'monospace', fontSize: 14, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(onPressed: () => _run('clear'), child: const Text('CLEAR', style: TextStyle(fontFamily: 'monospace', color: AppColors.cyan))),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: ['pm2 list', 'free -h', 'df -h /data', 'ls -la', 'psql -d postgres -c "\\l"'].map((q) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    backgroundColor: AppColors.cardDark,
                    label: Text(q, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: AppColors.cyan)),
                    onPressed: () => _run(q),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardDeep,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSlate),
              ),
              child: ListView(
                children: _history.map((h) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('u0_a227@infinix:~\$ ${h['cmd']}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.emerald, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(h['out'] ?? '', style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: AppColors.textPrimary)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, MediaQuery.of(context).viewPadding.bottom + 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cmdCtrl,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.cyan),
                    decoration: const InputDecoration(
                      hintText: 'ketik perintah termux...',
                      filled: true,
                      fillColor: AppColors.cardDark,
                    ),
                    onSubmitted: (v) {
                      _run(v);
                      _cmdCtrl.clear();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.cyan, foregroundColor: AppColors.bgObsidian),
                  onPressed: _running
                      ? null
                      : () {
                          _run(_cmdCtrl.text);
                          _cmdCtrl.clear();
                        },
                  child: Text(_running ? '...' : 'RUN', style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
