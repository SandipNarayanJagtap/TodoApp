import 'package:flutter/material.dart';
import 'package:lmg_todo_demo_app/screens/todo_details_screen.dart';
import 'package:lmg_todo_demo_app/screens/todo_form_bottom_sheet.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../utils/todo_item_widget.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TodoProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white,),
            onPressed: () {
              showSearch(
                context: context,
                delegate: TodoSearchDelegate(Provider.of<TodoProvider>(context, listen: false)),
              );
            },
          ),
        ],
      ),
      body: Container(
        padding: EdgeInsets.only(left: 10, right: 10),
        child: Column(
          children: [
            SizedBox(height: 20,),
            Container(
              margin: EdgeInsets.only(left: 10, right: 10),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                    hintText: 'Search todos name',
                    hintStyle: TextStyle(color: Colors.grey),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(
                        color: Colors.deepPurple,
                        width: 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(
                        color: Colors.grey,
                        width: 1,
                      ),
                    ),
                    prefixIcon: Icon(Icons.search_rounded, color: Colors.grey, size: 25,),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 10,
                      // horizontal: 10
                    )
                ),
                onChanged: (value) {
                  provider.searchTodos(value);
                },
              ),
            ),

            SizedBox(height: 10,),

            if(provider.filteredTodos.isNotEmpty)  
             Expanded(
              child: ListView.builder(
                itemCount: provider.filteredTodos.length,
                itemBuilder: (context, index) {
                  final todo = provider.filteredTodos[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TodoDetailsScreen(todo: todo)),
                      );
                      searchController.clear();
                    },
                    child: TodoItemWidget(todo: todo),
                  );
                },
              ),
            )
            else
              Expanded(
                  child: Center(child: Text('No todos found', style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),),)
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => TodoFormBottomSheet(),
          );
        },
        child: const Icon(Icons.add, color: Colors.white,),
      ),
    );
  }
}

class TodoSearchDelegate extends SearchDelegate {
  final TodoProvider provider;

  TodoSearchDelegate(this.provider);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () {
          query = '';
          provider.searchTodos(query);
        },
        icon: const Icon(Icons.clear),
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    provider.searchTodos(query);
    return ListView.builder(
      itemCount: provider.filteredTodos.length,
      itemBuilder: (context, index) {
        final todo = provider.filteredTodos[index];
        return TodoItemWidget(todo: todo);
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const SizedBox.shrink();
  }
}