import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';

class DraftsManagerScreen extends StatefulWidget {
  const DraftsManagerScreen({super.key});

  @override
  State<DraftsManagerScreen> createState() => _DraftsManagerScreenState();
}

class _DraftsManagerScreenState extends State<DraftsManagerScreen> {
  List<FileSystemEntity> _draftFiles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  Future<void> _loadDrafts() async {
    setState(() {
      _loading = true;
    });

    final dir = await getApplicationDocumentsDirectory();
    final files = dir
        .listSync()
        .where((file) => file.path.endsWith('.txt'))
        .toList();

    files.sort(
          (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
    );

    setState(() {
      _draftFiles = files;
      _loading = false;
    });
  }

  Future<void> _deleteDraft(FileSystemEntity file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Draft'),
        content: const Text('Are you sure you want to delete this draft?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );

    if (confirmed == true) {
      await file.delete();
      await _loadDrafts();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Draft deleted')),
      );
    }
  }

  Future<void> _shareDraft(FileSystemEntity file) async {
    final xfile = XFile(file.path);
    await SharePlus.instance.share(
      ShareParams(
        text: 'Shrifal Blog Draft',
        files: [xfile],
      ),
    );
  }


  Future<void> _previewDraft(FileSystemEntity file) async {
    final content = await File(file.path).readAsString();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Draft Preview'),
        content: SingleChildScrollView(child: SelectableText(content)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _shareDraft(file);
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Drafts Manager')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _draftFiles.isEmpty
          ? const Center(child: Text('No drafts saved yet.'))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _draftFiles.length,
        itemBuilder: (context, index) {
          final file = _draftFiles[index];
          final fileName = file.path.split(Platform.pathSeparator).last;

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              title: Text(fileName),
              subtitle: FutureBuilder<DateTime>(
                future: File(file.path).lastModified(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  final date = snapshot.data!;
                  return Text('Last modified: ${date.toLocal()}');
                },
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'delete') {
                    await _deleteDraft(file);
                  } else if (value == 'share') {
                    await _shareDraft(file);
                  } else if (value == 'preview') {
                    await _previewDraft(file);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'preview', child: Text('Preview')),
                  PopupMenuItem(value: 'share', child: Text('Share')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
              onTap: () => _previewDraft(file),
            ),
          );
        },
      ),
    );
  }
}
