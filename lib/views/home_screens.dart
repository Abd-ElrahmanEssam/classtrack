import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/class_repository.dart';
import '../viewmodels/class_viewmodel.dart';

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

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClassViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Teacher Home')),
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
      appBar: AppBar(title: const Text('Student Home')),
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
                        .map((c) => ListTile(title: Text(c.name)))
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