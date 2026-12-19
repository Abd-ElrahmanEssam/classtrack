import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/class_repository.dart';
import '../repositories/location_repository.dart';
import '../repositories/session_repository.dart';
import '../viewmodels/class_viewmodel.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../viewmodels/punch_in_viewmodel.dart';
import '../viewmodels/session_viewmodel.dart';
import 'join_qr.dart';
import 'profile_screen.dart';
import 'punch_in_screen.dart';
import 'scan_screen.dart';
import 'teacher_dashboard.dart';

class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key});

  Future<void> _addClass(BuildContext context) async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New class'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(labelText: 'Class name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Create')),
        ],
      ),
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    await context.read<ClassViewModel>().createClass(name);
  }

  Future<void> _startSession(BuildContext context, String classId) async {
    final c = TextEditingController(text: '25');
    int mode = 1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Start 2-minute session'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: c,
                keyboardType: TextInputType.number,
                decoration:
                const InputDecoration(labelText: 'Allowed radius (meters)'),
              ),
              DropdownButton<int>(
                value: mode,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Mode 1: Punch-In')),
                  DropdownMenuItem(value: 2, child: Text('Mode 2: Quiz')),
                ],
                onChanged: (v) => setS(() => mode = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Start')),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final radius = double.tryParse(c.text) ?? 25;
    final vm = context.read<TeacherSessionViewModel>();
    await vm.start(classId, radius, mode);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(vm.error ?? vm.message ?? '')));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClassViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => openProfile(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addClass(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          if (vm.message != null)
            Padding(
                padding: const EdgeInsets.all(8),
                child: Text(vm.message!,
                    style: const TextStyle(color: Colors.green))),
          if (vm.error != null)
            Padding(
                padding: const EdgeInsets.all(8),
                child: Text(vm.error!,
                    style: const TextStyle(color: Colors.red))),
          Expanded(
            child: StreamBuilder<List<ClassItem>>(
              stream: vm.teacherClasses,
              builder: (context, snap) {
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const Center(child: Text('No classes yet. Tap +'));
                }
                return ListView(
                  children: items
                      .map((c) => ListTile(
                    title: Text(c.name),
                    subtitle: Text('Join code: ${c.joinCode}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.qr_code),
                          onPressed: () =>
                              showJoinQr(context, c.name, c.joinCode),
                        ),
                        IconButton(
                          icon: const Icon(Icons.list_alt),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChangeNotifierProvider(
                                create: (ctx) => DashboardViewModel(
                                    ctx.read<SessionRepository>()),
                                child: TeacherDashboard(
                                    classId: c.id, className: c.name),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.play_arrow),
                          onPressed: () =>
                              _startSession(context, c.id),
                        ),
                      ],
                    ),
                  ))
                      .toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});
  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClassViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => openProfile(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Class join code'),
            ),
            const SizedBox(height: 8),
            vm.isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                onPressed: () => vm.joinClass(_code.text),
                child: const Text('Join class')),
            OutlinedButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan QR'),
              onPressed: () async {
                final code = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(builder: (_) => const ScanScreen()),
                );
                if (code != null && mounted) {
                  _code.text = code;
                  vm.joinClass(code);
                }
              },
            ),
            if (vm.message != null)
              Text(vm.message!, style: const TextStyle(color: Colors.green)),
            if (vm.error != null)
              Text(vm.error!, style: const TextStyle(color: Colors.red)),
            const Divider(),
            const Text('My classes'),
            Expanded(
              child: StreamBuilder<List<ClassItem>>(
                stream: vm.studentClasses,
                builder: (context, snap) {
                  final items = snap.data ?? [];
                  return ListView(
                    children: items
                        .map((c) => ListTile(
                      title: Text(c.name),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider(
                            create: (ctx) => PunchInViewModel(
                                ctx.read<SessionRepository>(),
                                ctx.read<LocationRepository>()),
                            child: PunchInScreen(
                                classId: c.id, className: c.name),
                          ),
                        ),
                      ),
                    ))
                        .toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}