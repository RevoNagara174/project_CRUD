import 'package:flutter/material.dart';
import 'db_helper.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
        home: const NotesPage(),
      );
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<Map<String, dynamic>> _allNotes = [];
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  void _refreshData() async {
    final data = await DatabaseHelper.instance.readAll();
    setState(() => _allNotes = data);
  }

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _showForm(int? id) async {
    if (id != null) {
      final existingData = _allNotes.firstWhere((element) => element['id'] == id);
      _titleController.text = existingData['title'];
      _contentController.text = existingData['content'];
    } else {
      _titleController.clear();
      _contentController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 50),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 10),
            TextField(controller: _contentController, decoration: const InputDecoration(labelText: 'Content')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (_titleController.text.isNotEmpty) {
                  if (id == null) {
                    await DatabaseHelper.instance.create(_titleController.text, _contentController.text);
                  } else {
                    await DatabaseHelper.instance.update(id, _titleController.text, _contentController.text);
                  }
                  _refreshData();
                  if (!mounted) return;
                  Navigator.pop(context);
                }
              },
              child: Text(id == null ? 'Create' : 'Update'),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Notes')),
      body: _allNotes.isEmpty 
          ? const Center(child: Text('No Data Found'))
          : ListView.builder(
              itemCount: _allNotes.length,
              itemBuilder: (context, index) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  title: Text(_allNotes[index]['title']),
                  subtitle: Text(_allNotes[index]['content']),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit), onPressed: () => _showForm(_allNotes[index]['id'])),
                      IconButton(icon: const Icon(Icons.delete), onPressed: () async {
                        await DatabaseHelper.instance.delete(_allNotes[index]['id']);
                        _refreshData();
                      }),
                    ],
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}