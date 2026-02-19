import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class Errands extends StatefulWidget {
  const Errands({super.key});

  @override
  State<Errands> createState() => _ErrandsState();
}

class _ErrandsState extends State<Errands> {
  final box = Hive.box("database");
  List<dynamic> todo = [];
  final TextEditingController _task = TextEditingController();

  @override
  void initState() {
    super.initState();
    todo = List<dynamic>.from(box.get("todo", defaultValue: []));
  }

  void _addTask() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('New Errand'),
        message: CupertinoTextField(
          controller: _task,
          autofocus: true,
          placeholder: 'What needs to be done?',
          placeholderStyle: const TextStyle(color: Color(0xFF8E8E93)),
          style: const TextStyle(color: CupertinoColors.white),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2E),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              if (_task.text.trim().isNotEmpty) {
                setState(() {
                  todo.add({'task': _task.text.trim(), 'isDone': false});
                  box.put('todo', todo);
                });
                _task.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('Add Errand'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () {
            _task.clear();
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFF000000),
        navigationBar: CupertinoNavigationBar(
          backgroundColor: const Color(0xFF000000),
          border: null,
          automaticallyImplyLeading: false,
          middle: const Text(
            'Errands',
            style: TextStyle(
                color: CupertinoColors.white, fontWeight: FontWeight.w600),
          ),
          trailing: todo.isEmpty
              ? null
              : Text(
            '${todo.where((t) => t['isDone'] == true).length}/${todo.length}',
            style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 13),
          ),
        ),
      child: SafeArea(
        child: Stack(
          children: [
            todo.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(CupertinoIcons.checkmark_circle,
                      size: 52, color: Color(0xFF2C2C2E)),
                  SizedBox(height: 12),
                  Text(
                    'No Errands Today',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w300,
                      color: Color(0xFF8E8E93),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap + to add a task',
                    style: TextStyle(
                        fontSize: 13, color: Color(0xFF48484A)),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: todo.length,
              itemBuilder: (context, index) {
                final item = todo[index];
                final isDone = item['isDone'] == true;

                return Dismissible(
                  key: ValueKey('${item['task']}_$index'),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) async {
                    return await showCupertinoDialog<bool>(
                      context: context,
                      builder: (_) => CupertinoAlertDialog(
                        title: const Text('Delete Errand'),
                        content: Text('Delete "${item['task']}"?'),
                        actions: [
                          CupertinoDialogAction(
                            isDestructiveAction: true,
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: const Text('Delete'),
                          ),
                          CupertinoDialogAction(
                            isDefaultAction: true,
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (_) {
                    setState(() {
                      todo.removeAt(index);
                      box.put('todo', todo);
                    });
                  },
                  background: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: CupertinoColors.destructiveRed,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(
                      CupertinoIcons.trash_fill,
                      color: CupertinoColors.white,
                      size: 18,
                    ),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        todo[index]['isDone'] = !isDone;
                        box.put('todo', todo);
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1C1E),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isDone
                                ? CupertinoIcons.check_mark_circled_solid
                                : CupertinoIcons.circle,
                            color: isDone
                                ? CupertinoColors.systemGreen
                                : const Color(0xFF636366),
                            size: 22,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item['task'],
                              style: TextStyle(
                                fontSize: 16,
                                color: isDone
                                    ? const Color(0xFF636366)
                                    : CupertinoColors.white,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor:
                                const Color(0xFF636366),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // Floating + button
            Positioned(
              bottom: 24,
              right: 24,
              child: GestureDetector(
                onTap: _addTask,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: CupertinoColors.activeBlue,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: CupertinoColors.activeBlue.withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    CupertinoIcons.add,
                    color: CupertinoColors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}