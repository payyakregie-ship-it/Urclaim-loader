import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'services/yourclaim_package.dart';

void main() => runApp(const UrclaimLoaderApp());

const red = Color(0xFFE50914);
const background = Color(0xFF090909);
const panel = Color(0xFF171717);

class UrclaimLoaderApp extends StatelessWidget {
  const UrclaimLoaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'URCLAIM Loader',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: red,
          brightness: Brightness.dark,
          surface: panel,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: panel,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        useMaterial3: true,
      ),
      home: const LoaderHome(),
    );
  }
}

class LoaderHome extends StatefulWidget {
  const LoaderHome({super.key});

  @override
  State<LoaderHome> createState() => _LoaderHomeState();
}

class _LoaderHomeState extends State<LoaderHome> {
  YourclaimPackage? package;
  String? fileName;
  String? error;
  bool busy = false;
  int tab = 0;

  Future<void> importPackage() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['yourclaim'],
        withData: true,
      );
      if (result == null) return;
      final selected = result.files.single;
      final bytes = selected.bytes ??
          (selected.path == null ? null : await File(selected.path!).readAsBytes());
      if (bytes == null) throw const FormatException('Could not read the selected file.');
      final inspected = YourclaimPackage.inspect(bytes);
      if (!mounted) return;
      setState(() {
        package = inspected;
        fileName = selected.name;
        error = null;
        tab = 1;
      });
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (e) {
      if (mounted) setState(() => error = 'Import failed: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> openExecuteFlow() async {
    if (package == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import a .yourclaim mod first.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('SELECT A MOD'),
        content: ListTile(
          leading: const Icon(Icons.extension, color: red),
          title: Text(package!.name),
          subtitle: Text('v${package!.version} • ${package!.id}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('EXECUTE'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mod selected. The Geometry Dash runtime is not connected yet, so it was not executed.'),
          duration: Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: red,
              child: Text('U', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
            SizedBox(width: 10),
            Text('URCLAIM LOADER', style: TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: tab,
          children: [
            dashboard(),
            installed(),
            settings(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: red.withValues(alpha: 0.22),
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'My Mods'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget dashboard() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [red.withValues(alpha: 0.30), panel],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: red.withValues(alpha: 0.45)),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOUR MODS. YOUR CONTROL.', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            SizedBox(height: 8),
            Text('Import and inspect your .yourclaim packages.'),
          ],
        ),
      ),
      const SizedBox(height: 18),
      FilledButton.icon(
        onPressed: busy ? null : importPackage,
        icon: busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.add),
        label: Text(busy ? 'Checking package...' : 'Import .yourclaim'),
        style: FilledButton.styleFrom(
          backgroundColor: red,
          minimumSize: const Size.fromHeight(54),
        ),
      ),
      if (error != null) ...[
        const SizedBox(height: 12),
        Card(child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(error!, style: const TextStyle(color: Colors.orangeAccent)),
        )),
      ],
      const SizedBox(height: 18),
      OutlinedButton.icon(
        onPressed: openExecuteFlow,
        icon: const Icon(Icons.play_arrow),
        label: const Text('EXECUTE A MOD'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: red),
          minimumSize: const Size.fromHeight(54),
        ),
      ),
      const SizedBox(height: 18),
      const Text('LOADER STATUS', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
      const SizedBox(height: 8),
      const InfoTile(icon: Icons.folder_open, title: 'Package manager', subtitle: 'Import and inspect .yourclaim files', status: 'Ready'),
      const InfoTile(icon: Icons.extension, title: 'In-game runtime', subtitle: 'Native Geometry Dash integration is not implemented yet', status: 'Not available'),
      const SizedBox(height: 10),
      const Text('This first version does not execute mods or inject code into Geometry Dash.', style: TextStyle(color: Colors.white54, fontSize: 12)),
    ],
  );

  Widget installed() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const Text('MY MODS', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      if (package == null)
        const Card(child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(children: [
            Icon(Icons.inventory_2_outlined, size: 42, color: Colors.white54),
            SizedBox(height: 10),
            Text('No packages imported yet'),
            Text('Import a .yourclaim file from Home.', style: TextStyle(color: Colors.white54)),
          ]),
        ))
      else ...[
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(package!.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('v${package!.version} • ${package!.id}', style: const TextStyle(color: Colors.white60)),
            const Divider(height: 24),
            Text(fileName ?? 'Imported package'),
            const SizedBox(height: 8),
            Text('${package!.files.length} files found', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            ...package!.files.take(12).map((name) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                const Icon(Icons.insert_drive_file_outlined, size: 16, color: Colors.white54),
                const SizedBox(width: 8),
                Expanded(child: Text(name, overflow: TextOverflow.ellipsis)),
              ]),
            )),
            if (package!.files.length > 12)
              Text('And ${package!.files.length - 12} more...', style: const TextStyle(color: Colors.white54)),
          ]),
        )),
      ],
    ],
  );

  Widget settings() => ListView(
    padding: const EdgeInsets.all(18),
    children: const [
      Text('SETTINGS', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      SizedBox(height: 12),
      InfoTile(icon: Icons.info_outline, title: 'URCLAIM Loader', subtitle: 'Version 1.0.0 • Android', status: 'Preview'),
      InfoTile(icon: Icons.memory, title: 'Architecture', subtitle: 'APK build targets ARM32 and ARM64', status: 'Configured'),
      InfoTile(icon: Icons.shield_outlined, title: 'Package safety', subtitle: 'Archive paths are checked; imported code is never executed', status: 'Enabled'),
    ],
  );
}

class InfoTile extends StatelessWidget {
  const InfoTile({super.key, required this.icon, required this.title, required this.subtitle, required this.status});
  final IconData icon;
  final String title;
  final String subtitle;
  final String status;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon, color: red),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: Text(status, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      isThreeLine: true,
    ),
  );
}
