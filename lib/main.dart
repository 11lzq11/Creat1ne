import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'agreement/usage_agreement.dart';
import 'exploits/device_profile.dart';
import 'exploits/exploit_router.dart';

void main() {
  runApp(const Creat1neApp());
}

class Creat1neApp extends StatelessWidget {
  const Creat1neApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF39D353);

    return MaterialApp(
      title: 'Creat1ne',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
          surface: const Color(0xFF101412),
        ),
        scaffoldBackgroundColor: const Color(0xFF080B0A),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Color(0xFF080B0A),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: const CardTheme(
          color: Color(0xFF121714),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
      ),
      home: const DeviceOverviewPage(),
    );
  }
}

class DeviceOverviewPage extends StatefulWidget {
  const DeviceOverviewPage({super.key});

  @override
  State<DeviceOverviewPage> createState() => _DeviceOverviewPageState();
}

class _DeviceOverviewPageState extends State<DeviceOverviewPage> {
  static const _platform = MethodChannel('app.creat1ne/device');

  Map<String, Object?>? _deviceInfo;
  Object? _error;
  bool _agreementAccepted = false;

  @override
  void initState() {
    super.initState();
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    try {
      final result = await _platform.invokeMapMethod<String, Object?>(
        'getDeviceInfo',
      );
      if (!mounted) return;
      setState(() {
        _deviceInfo = result;
        _error = null;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message ?? error.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Creat1ne'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Chip(
              avatar: Icon(Icons.phone_iphone, size: 17),
              label: Text('仅 iOS'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDeviceInfo,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const _HeaderCard(),
              const SizedBox(height: 20),
              _Section(
                title: '设备概览',
                child: _buildDeviceInfo(),
              ),
              const SizedBox(height: 20),
              _Section(
                title: '授权与使用协议',
                child: _AgreementPanel(
                  accepted: _agreementAccepted,
                  onChanged: (value) {
                    setState(() => _agreementAccepted = value);
                  },
                ),
              ),
              const SizedBox(height: 20),
              _Section(
                title: '兼容性路由',
                child: _buildExploitRoutes(),
              ),
              const SizedBox(height: 20),
              const _Section(
                title: '工具模块',
                child: Column(
                  children: [
                    _ModuleRow(
                      icon: Icons.memory,
                      title: '系统识别',
                      detail: '设备、系统与架构信息',
                      status: '可用',
                      enabled: true,
                    ),
                    Divider(height: 1),
                    _ModuleRow(
                      icon: Icons.shield_outlined,
                      title: '环境检测',
                      detail: '只读检测越狱与权限状态',
                      status: '待接入',
                    ),
                    Divider(height: 1),
                    _ModuleRow(
                      icon: Icons.bug_report_outlined,
                      title: '公开漏洞适配',
                      detail: '按设备与系统版本精确匹配',
                      status: '规划中',
                    ),
                    Divider(height: 1),
                    _ModuleRow(
                      icon: Icons.article_outlined,
                      title: '诊断日志',
                      detail: '采集并整理设备诊断信息',
                      status: '待接入',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExploitRoutes() {
    final values = _deviceInfo;
    if (values == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final profile = DeviceProfile.fromPlatform(values);
    final routes = routeExploits(profile);

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.memory),
          title: Text('${profile.chip ?? '芯片未知'} · ${profile.machine}'),
          subtitle: Text(
            'iOS ${profile.systemVersion} · 构建 ${profile.systemBuild}',
          ),
        ),
        const Divider(height: 1),
        for (var index = 0; index < routes.length; index++) ...[
          _ExploitRouteTile(
            route: routes[index],
            agreementAccepted: _agreementAccepted,
          ),
          if (index != routes.length - 1) const Divider(height: 1),
        ],
      ],
    );
  }

  Widget _buildDeviceInfo() {
    if (_error != null) {
      return ListTile(
        leading: const Icon(Icons.error_outline, color: Colors.redAccent),
        title: const Text('设备信息读取失败'),
        subtitle: Text('$_error'),
        trailing: IconButton(
          tooltip: '重试',
          onPressed: _loadDeviceInfo,
          icon: const Icon(Icons.refresh),
        ),
      );
    }

    final info = _deviceInfo;
    if (info == null) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      children: [
        _InfoRow(label: '设备型号', value: '${info['machine'] ?? '未知'}'),
        const Divider(height: 1),
        _InfoRow(label: '系统版本', value: '${info['systemVersion'] ?? '未知'}'),
        const Divider(height: 1),
        _InfoRow(label: '设备名称', value: '${info['name'] ?? '未知'}'),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.primary.withOpacity(0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.build_circle_outlined, size: 38, color: colors.primary),
            const SizedBox(height: 20),
            Text(
              'Creat1ne',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'iOS 设备诊断、兼容性与实用工具',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 18),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: Icon(Icons.visibility_outlined, size: 17),
                  label: Text('默认只读'),
                ),
                Chip(label: Text('iOS 12.0–16.7+')),
                Chip(label: Text('Material 3')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 190),
        child: Text(
          value,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style:
              TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _AgreementPanel extends StatelessWidget {
  const _AgreementPanel({required this.accepted, required this.onChanged});

  final bool accepted;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '协议版本 $usageAgreementVersion',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          for (final item in usageAgreementItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(Icons.check_circle_outline, size: 16),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
          const Divider(),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: accepted,
            onChanged: (value) => onChanged(value ?? false),
            title: const Text('我已阅读并同意以上条款'),
            subtitle: const Text('同意协议不会解锁尚未核验或不可在应用内执行的利用。'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
    );
  }
}

class _ExploitRouteTile extends StatelessWidget {
  const _ExploitRouteTile({
    required this.route,
    required this.agreementAccepted,
  });

  final ExploitRoute route;
  final bool agreementAccepted;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (route.state) {
      RouteState.compatibleExternal => (Icons.usb, '外部流程'),
      RouteState.compatibleEmbeddedGated => (Icons.memory, '可能适用'),
      RouteState.needsVerification => (Icons.fact_check_outlined, '待核验'),
      RouteState.unsupported => (Icons.block, '不匹配'),
      RouteState.blocked => (Icons.lock_outline, '已阻止'),
    };

    return ListTile(
      leading: Icon(icon),
      title: Text(route.exploit.name),
      subtitle: Text(route.reason),
      trailing: Chip(
        label: Text(
          agreementAccepted ||
                  (route.state != RouteState.compatibleExternal &&
                      route.state != RouteState.compatibleEmbeddedGated)
              ? label
              : '先同意协议',
        ),
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.status,
    this.enabled = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String status;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(detail),
      trailing: Text(
        status,
        style: TextStyle(
          color: enabled ? colors.primary : colors.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
