import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/widgets/new_item.dart';
import 'package:http/http.dart' as http;

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<StatefulWidget> createState() {
    return _GroceryListState();
  }
}

class _GroceryListState extends State<GroceryList> {
  final List<GroceryItem> _groceryItems = [];
  var _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    final url = Uri.https(
      'grocery-list-fa26-default-rtdb.firebaseio.com',
      'shopping-list.json',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode >= 400) {
        throw Exception('Failed to fetch grocery items.');
      }

      final List<GroceryItem> loadedItems = [];

      if (response.body != 'null') {
        final Map<String, dynamic> listData =
            json.decode(response.body);

        for (final item in listData.entries) {
          final category = categories.entries
              .firstWhere(
                (catItem) =>
                    catItem.value.title ==
                    item.value['category'],
              )
              .value;

          loadedItems.add(
            GroceryItem(
              id: item.key,
              name: item.value['name'],
              quantity: item.value['quantity'],
              category: category,
            ),
          );
        }
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _groceryItems.clear();
        _groceryItems.addAll(loadedItems);
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to load grocery items.';
        _isLoading = false;
      });
    }
  }

  void _addItem() async {
    final newItem = await Navigator.of(context).push<GroceryItem>(
      MaterialPageRoute(builder: (ctx) => const NewItem()),
    );

    if (newItem == null || !mounted) {
      return;
    }

    setState(() {
      _groceryItems.add(newItem);
    });
  }

  Future<bool> _removeItem(GroceryItem item) async {
    final url = Uri.https(
      'grocery-list-fa26-default-rtdb.firebaseio.com',
      'shopping-list/${item.id}.json',
    );

    try {
      final response = await http.delete(url);

      if (response.statusCode >= 400) {
        throw Exception('Failed to delete item.');
      }

      return true;
    } catch (error) {
      if (!mounted) {
        return false;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to delete item.'),
        ),
      );

      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content = const Center(
      child: Text("Please click the + to add your First Item!"),
    );

    if (_isLoading) {
      content = const Center(
        child: CircularProgressIndicator(),
      );
    } else if (_error != null) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _loadItems();
              },
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    } else if (_groceryItems.isNotEmpty) {
      content = ListView.builder(
        itemCount: _groceryItems.length,
        itemBuilder: (ctx, index) {
          final item = _groceryItems[index];

          return Dismissible(
            key: ValueKey(item.id),
            confirmDismiss: (direction) {
              return _removeItem(item);
            },
            onDismissed: (direction) {
              setState(() {
                _groceryItems.remove(item);
              });
            },
            child: ListTile(
              leading: Container(
                width: 24,
                height: 24,
                color: item.category.color,
              ),
              title: Text(item.name),
              trailing: Text(item.quantity.toString()),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Grocery List"),
        actions: [
          IconButton(
            onPressed: _isLoading || _error != null
                ? null
                : _addItem,
            icon: const Icon(Icons.add_box),
          ),
        ],
      ),
      body: content,
    );
  }
}