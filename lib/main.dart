import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ExpenseHome(),
    );
  }
}

class ExpenseHome extends StatefulWidget {
  const ExpenseHome({super.key});

  @override
  State<ExpenseHome> createState() => _ExpenseHomeState();
}

class _ExpenseHomeState extends State<ExpenseHome> {
  List expenses = [];
  TextEditingController titleController = TextEditingController();
  TextEditingController amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("expenses");

    if (data != null) {
      setState(() {
        expenses = jsonDecode(data);
      });
    }
  }

  Future<void> saveExpenses() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("expenses", jsonEncode(expenses));
  }

  void addExpense() {
    String title = titleController.text.trim();
    String amount = amountController.text.trim();

    if (title.isNotEmpty && amount.isNotEmpty) {
      setState(() {
        expenses.add({
          "title": title,
          "amount": double.parse(amount),
        });
      });
      saveExpenses();
      titleController.clear();
      amountController.clear();
    }
  }

  void deleteExpense(int index) {
    setState(() {
      expenses.removeAt(index);
    });
    saveExpenses();
  }

  double getTotal() {
    double total = 0;
    for (var e in expenses) {
      total += e["amount"];
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense Tracker"),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 15),

          // TOTAL EXPENSE
          Text(
            "Total: ₹${getTotal().toStringAsFixed(2)}",
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),

          const SizedBox(height: 20),

          // INPUT FIELDS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: "Expense Title",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Amount (₹)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: addExpense,
                  child: const Text("Add Expense"),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // LIST OF EXPENSES
          Expanded(
            child: ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.money, color: Colors.teal),
                    title: Text(expenses[index]["title"]),
                    subtitle:
                        Text("₹ ${expenses[index]["amount"].toString()}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteExpense(index),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}