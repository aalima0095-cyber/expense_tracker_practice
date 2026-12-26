import 'dart:convert';
import 'dart:math';

import 'package:expense_tracker_practice/model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: MyHomePage());
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  TextEditingController titleController = TextEditingController();
  TextEditingController amountController = TextEditingController();
  Categories? selectCategory;
  DateTime? selectDate;
  List<ExpenseModal> expense = [];

  void addExpense() {
    final amount = double.tryParse(amountController.text.trim());
    final newExpense = ExpenseModal(
      id: DateTime.now().toString(),
      title: titleController.text.trim(),
      amount: amount ?? 0.0,
      categories: selectCategory!,
      date: selectDate!,
    );
    setState(() {
      expense.add(newExpense);
    });
    saveExpense();
  }

  Future<void> saveExpense() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    final encodeExpense = expense.map((e) => e.toJson()).toList();
    pref.setString('expen', jsonEncode(encodeExpense));
  }

  Future<void> loadExpense() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    final data = pref.getString('expen');
    if (data == null) {
      return;
    }
    List<dynamic> decodeExpen = jsonDecode(data);
    setState(() {
      expense = decodeExpen.map((e) => ExpenseModal.fromJson(e)).toList();
    });
  }

  double get expencesTotal {
    return expense.fold(
      0.0,
      (previousValue, element) => previousValue + element.amount,
    );
  }

  double itemAmount(Categories category) {
    return expense
        .where((element) {
          return element.categories == category;
        })
        .fold(0.0, (previousValue, element) => previousValue + element.amount);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadExpense();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('data')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemBuilder: (context, index) => ListTile(
                leading: Text(expense[index].amount.toString()),
                title: Text(expense[index].title),
                subtitle: Column(
                  children: [
                    Text(expense[index].categories.name),
                    Text(expense[index].date.toString()),
                  ],
                ),
                trailing: Container(
                  width: 100,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () async {
                          await Navigator.of(context)
                              .push(
                                MaterialPageRoute(
                                  builder: (context) {
                                    return EditScreen(
                                      //saveEdit: saveExpense,
                                      id: expense[index].id,
                                      title: expense[index].title,
                                      amount: expense[index].amount,
                                      category: expense[index].categories.name,
                                      date: expense[index].date,
                                    );
                                  },
                                ),
                              )
                              .then((value) {
                                setState(() {
                                  expense[index] = value;
                                  saveExpense();
                                });
                              });
                        },
                        icon: Icon(Icons.edit),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            expense.removeWhere(
                              (element) => element.id == expense[index].id,
                            );
                            saveExpense();
                          });
                        },
                        icon: Icon(Icons.delete),
                      ),
                    ],
                  ),
                ),
              ),
              itemCount: expense.length,
            ),
          ),
          Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: Categories.values
                .map(
                  (e) => Expanded(
                    child: Column(
                      children: [
                        Text(e.name), Text(itemAmount(e).toString()),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          Text('total: $expencesTotal'),
          SizedBox(
            height: 300,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                      value: itemAmount(Categories.Food),
                    title: 'Food',
                  ),
                  PieChartSectionData(color: Colors.red,
                     value: itemAmount(Categories.Travel),
                    title: 'Travel',
                  ),
                  PieChartSectionData(color: Colors.green,
                     value: itemAmount(Categories.Shopping),
                    title: 'Shopping',
                  ),
                  PieChartSectionData(color: Colors.yellow,
                     value: itemAmount(Categories.Bills),
                    title: 'Bills',
                  ),
                  PieChartSectionData(color: Colors.purple,
                     value: itemAmount(Categories.Other),
                    title: 'Other',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (context) {
              return Container(
                child: Column(
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(labelText: 'title'),
                    ),
                    TextField(
                      keyboardType: TextInputType.number,
                      controller: amountController,
                      decoration: InputDecoration(labelText: 'amount'),
                    ),
                    DropdownButton(
                      value: selectCategory,
                      hint: Text('category'),
                      items: Categories.values.map((cate) {
                        return DropdownMenuItem(
                          child: Text(cate.name),
                          value: cate,
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectCategory = value;
                        });
                      },
                    ),
                    Row(
                      children: [
                        Text(
                          selectDate == null
                              ? 'no date picked!'
                              : '${selectDate}',
                        ),
                        TextButton(
                          child: Text('pick the date'),
                          onPressed: () async {
                            await showDatePicker(
                              context: context,
                              firstDate: DateTime(2021),
                              lastDate: DateTime.now(),
                            ).then((value) {
                              if (value == null) {
                                return;
                              }
                              setState(() {
                                selectDate = value;
                              });
                            });
                          },
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        addExpense();
                      },
                      child: Text('add'),
                    ),
                  ],
                ),
              );
            },
          );
        },
        child: Text('add'),
      ),
    );
  }
}

class EditScreen extends StatefulWidget {
  EditScreen({
    super.key,
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    // required this.saveEdit
  });

  String id;
  String title;
  double amount;
  String category;
  DateTime date;

  // Function saveEdit;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late TextEditingController editTitle = TextEditingController(
    text: widget.title,
  );
  late TextEditingController editAmount = TextEditingController(
    text: widget.amount.toString(),
  );
  Categories? editCategory;
  DateTime? editDate;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    editCategory = Categories.values.firstWhere(
      (element) => element.name == widget.category,
    );

    editDate = widget.date;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('edit')),
      body: Column(
        children: [
          TextField(
            controller: editTitle,
            decoration: InputDecoration(labelText: 'title'),
          ),
          TextField(
            keyboardType: TextInputType.number,
            controller: editAmount,
            decoration: InputDecoration(labelText: 'amount'),
          ),
          DropdownButton(
            value: editCategory,
            hint: Text('category'),
            items: Categories.values.map((cate) {
              return DropdownMenuItem(value: cate, child: Text(cate.name));
            }).toList(),
            onChanged: (value) {
              setState(() {
                editCategory = value;
              });
            },
          ),
          Row(
            children: [
              Text(editDate == null ? 'no date picked!' : '${editDate}'),
              TextButton(
                child: Text('pick the date'),
                onPressed: () async {
                  await showDatePicker(
                    context: context,
                    firstDate: DateTime(2021),
                    lastDate: DateTime.now(),
                  ).then((value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      editDate = value;
                    });
                  });
                },
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              final updateExpense = ExpenseModal(
                id: widget.id,
                title: editTitle.text,
                amount: double.tryParse(editAmount.text)!,
                categories: editCategory!,
                date: editDate!,
              );
              Navigator.of(context).pop(updateExpense);
              // widget.saveEdit;
            },
            child: Text('save'),
          ),
        ],
      ),
    );
  }
}

// import 'dart:math';
//
// import 'package:expense_tracker_practice/model.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
//
// void main() {
//   runApp(MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(home: HomeScreen());
//   }
// }
//
// class HomeScreen extends StatefulWidget {
//   HomeScreen({super.key});
//
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends State<HomeScreen> {
//   TextEditingController titleController = TextEditingController();
//
//   TextEditingController amountController = TextEditingController();
//   Categoreis? category;
//   List<Expenses> expense = [];
//   DateTime? selectedDate;
//
//   void addExpenses() {
//     final amount = double.tryParse(amountController.text);
//     if (amount == null) {
//       return;
//     }
//     final newExpense = Expenses(
//       id: DateTime.now().toString(),
//       title: titleController.text,
//       amount: amount,
//       category: category!,
//       date: selectedDate!,
//     );
//     setState(() {
//       expense.add(newExpense);
//     });
//     titleController.clear();
//     amountController.clear();
//     selectedDate = null;
//     category = null;
//     Navigator.of(context).pop();
//   }
//
//   Future<void> datePicker() async {
//     await showDatePicker(
//       context: context,
//       firstDate: DateTime(2021),
//       lastDate: DateTime.now(),
//     ).then((value) {
//       if (value == null) {
//         return;
//       }
//       setState(() {
//         selectedDate = value;
//       });
//     });
//   }
//
//   Future<void> openAddExpenses() async {
//     await showModalBottomSheet(
//       context: context,
//       builder: (context) => Column(
//         children: [
//           TextField(
//             controller: titleController,
//             decoration: InputDecoration(labelText: 'enter title'),
//           ),
//           TextField(
//             controller: amountController,
//             decoration: InputDecoration(labelText: 'anter amount'),
//             keyboardType: TextInputType.number,
//           ),
//           DropdownButton(
//             value: category,
//             hint: Text('select category'),
//             items: Categoreis.values
//                 .map((e) => DropdownMenuItem(child: Text(e.name), value: e))
//                 .toList(),
//             onChanged: (value) {
//               setState(() {
//                 category = value;
//               });
//             },
//           ),
//           Text(selectedDate == null ? 'no dete picked' : '${selectedDate!}'),
//           TextButton(onPressed: datePicker, child: Text('pick date!')),
//           ElevatedButton(onPressed: addExpenses, child: Text('save')),
//         ],
//       ),
//     );
//   }
//
//   void deleteItem(String id) {
//     setState(() {
//       expense.removeWhere((element) => element.id == id);
//     });
//   }
//
//   double get totalAmount {
//     return expense.fold(
//       0.0,
//       (previousValue, element) => previousValue + element.amount,
//     );
//   }
//
//   double  categoryAmount(Categoreis catgr) {
//     return expense
//         .where((element) => element.category == catgr)
//         .fold(0.0, (previousValue, element) => previousValue + element.amount);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Expenses')),
//       body: Column(
//         children: [
//           Expanded(
//             child: expense.isEmpty
//                 ? Center(child: Text('no data added'))
//                 : ListView.builder(
//                   itemCount: expense.length,
//                   itemBuilder: (context, index) {
//                     return ListTile(
//                       leading: Text(expense[index].amount.toString()),
//                       title: Text(expense[index].title),
//                       subtitle: Text(expense[index].date.toString()),
//                       trailing: Container(
//                         width: 150,
//                         child: Row(
//                           children: [
//                             Text(expense[index].category.name),
//                             IconButton(
//                               onPressed: () async {
//                                 var currentExpenses = await showDialog(
//                                   context: context,
//                                   builder: (context) => EditClass(
//                                     id: expense[index].id,
//                                     category: expense[index].category.name,
//                                     date: expense[index].date,
//                                     title: expense[index].title,
//                                     amount: expense[index].amount.toString(),
//                                   ),
//                                 );
//                                 if (currentExpenses == null) {
//                                   return;
//                                 }
//                                 setState(() {
//                                   expense[index] = currentExpenses;
//                                 });
//                               },
//                               icon: Icon(Icons.edit),
//                             ),
//                             IconButton(
//                               onPressed: () {
//                                 deleteItem(expense[index].id);
//                               },
//                               icon: Icon(Icons.delete),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//           ),
//           SizedBox(
//             height: 250,
//             child: ListView.builder(
//               itemBuilder: (context, index) {
//                 final cat = Categoreis.values[index];
//                 return ListTile(title: Text(cat.name),trailing: Text(categoryAmount(cat).toString()),);
//               },
//               itemCount: Categoreis.values.length,
//             ),
//           ),
//           Divider(),
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Text(totalAmount.toString()),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton.small(
//         onPressed: openAddExpenses,
//         child: Text('add'),
//       ),
//     );
//   }
// }
//
// class EditClass extends StatefulWidget {
//   EditClass({
//     super.key,
//     required this.id,
//     required this.category,
//     required this.date,
//     required this.title,
//     required this.amount,
//   });
//
//   String id;
//   String title;
//   String amount;
//   String category;
//   DateTime date;
//
//   @override
//   State<EditClass> createState() => _EditClassState();
// }
//
// class _EditClassState extends State<EditClass> {
//   late TextEditingController editTitleController = TextEditingController(
//     text: widget.title,
//   );
//
//   late TextEditingController editAmountController = TextEditingController(
//     text: widget.amount,
//   );
//   Categoreis? selectCategory;
//   DateTime? selectDate;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     selectCategory = Categoreis.values.firstWhere(
//       (element) => element.name == widget.category,
//     );
//     selectDate = widget.date;
//   }
//
//   void saveEdit() {
//     final amount = double.tryParse(editAmountController.text.trim());
//     final updateExpense = Expenses(
//       id: widget.id,
//       title: editTitleController.text,
//       amount: amount!,
//       category: selectCategory!,
//       date: selectDate!,
//     );
//     Navigator.of(context).pop(updateExpense);
//   }
//
//   Future<void> showDate() async {
//     await showDatePicker(
//       context: context,
//       firstDate: DateTime(2021),
//       lastDate: DateTime.now(),
//       initialDate: widget.date,
//     ).then((value) {
//       setState(() {
//         selectDate = value;
//       });
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       child: AlertDialog(
//         title: Text(widget.title),
//         content: Column(
//           children: [
//             TextField(
//               controller: editTitleController,
//               decoration: InputDecoration(),
//             ),
//             TextField(
//               controller: editAmountController,
//               decoration: InputDecoration(),
//             ),
//             DropdownButton(
//               value: selectCategory,
//               items: Categoreis.values
//                   .map((e) => DropdownMenuItem(child: Text(e.name), value: e))
//                   .toList(),
//               onChanged: (value) {
//                 setState(() {
//                   selectCategory = value;
//                 });
//               },
//             ),
//             Text(selectDate.toString()),
//             TextButton(onPressed: showDate, child: Text('change date')),
//           ],
//         ),
//         actions: [ElevatedButton(onPressed: saveEdit, child: Text('save'))],
//       ),
//     );
//   }
// }
//
// // import 'package:expense_tracker_practice/model.dart';
// // import 'package:flutter/material.dart';
// //
// // void main() {
// //   runApp(MyApp());
// // }
// //
// // class MyApp extends StatelessWidget {
// //   const MyApp({super.key});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(home: ExpenseScreen());
// //   }
// // }
// //
// // class ExpenseScreen extends StatefulWidget {
// //   const ExpenseScreen({super.key});
// //
// //   @override
// //   State<ExpenseScreen> createState() => _ExpenseScreenState();
// // }
// //
// // class _ExpenseScreenState extends State<ExpenseScreen> {
// //   TextEditingController titleController = TextEditingController();
// //   TextEditingController amountController = TextEditingController();
// //
// //   List<Expenses> expense = [];
// //   DateTime? selectedDate;
// //   Category? selectCategory;
// //
// //   void addExpense() {
// //     final amount = double.tryParse(amountController.text.trim());
// //     final title = titleController.text.trim();
// //     final category = selectCategory;
// //     if (amount == null || title.isEmpty || selectedDate == null) {
// //       return;
// //     }
// //     final newExpense = Expenses(
// //       id: DateTime.now().toString(),
// //       title: title,
// //       amount: amount,
// //       category: category!,
// //       date: selectedDate!,
// //     );
// //     setState(() {
// //       expense.add(newExpense);
// //     });
// //   }
// //
// //   void openModalSheet() {
// //     showModalBottomSheet(
// //       context: context,
// //       builder: (context) => Column(
// //         children: [
// //           TextField(
// //             controller: titleController,
// //             decoration: InputDecoration(labelText: 'title'),
// //           ),
// //           TextField(
// //             keyboardType: TextInputType.number,
// //             controller: amountController,
// //             decoration: InputDecoration(labelText: 'amount'),
// //           ),
// //           Row(
// //             children: [
// //               // Expanded(
// //               //   child: TextField(
// //               //     //controller: categoryController,
// //               //     onChanged: (value) => selectCategory,
// //               //     decoration: InputDecoration(labelText: 'category'),
// //               //   ),
// //               // ),
// //               // DropdownButton<Category>(
// //               //   value: selectCategory,
// //               //   hint: const Text('Select category'),
// //               //
// //               //   items: Category.values.map((category) {
// //               //     return
// //               //       DropdownMenuItem<Category>(
// //               //       value: category,
// //               //       child: Text(category.name),
// //               //     );
// //               //   }).toList(),
// //               //
// //               //   onChanged: (value) {
// //               //     setState(() {
// //               //       selectCategory = value;
// //               //     });
// //               //   },
// //               // ),
// //               DropdownButton(
// //                 value: selectCategory,
// //                 hint: Text('select category'),
// //                 items: Category.values
// //                     .map((e) => DropdownMenuItem(child: Text(e.name), value: e))
// //                     .toList(),
// //                 onChanged: (value) => setState(() {
// //                   selectCategory = value;
// //                 }),
// //               ),
// //               //IconButton(onPressed: () {}, icon: Icon(Icons.expand_more)),
// //             ],
// //           ),
// //           Row(
// //             children: [
// //               Text(
// //                 selectedDate == null ? 'no date pick' : selectedDate.toString(),
// //               ),
// //               TextButton(onPressed: pickDate, child: Text('pick date')),
// //             ],
// //           ),
// //           ElevatedButton(
// //             onPressed: () {
// //               addExpense();
// //               titleController.clear();
// //               amountController.clear();
// //               selectCategory = null;
// //               selectedDate = null;
// //               Navigator.of(context).pop();
// //             },
// //             child: Text('save'),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Future<void> pickDate() async {
// //     showDatePicker(
// //       context: context,
// //       firstDate: DateTime(2021),
// //       lastDate: DateTime.now(),
// //     ).then((pickedDate) {
// //       if (pickedDate == null) {
// //         return;
// //       }
// //       setState(() {
// //         selectedDate = pickedDate;
// //       });
// //     });
// //   }
// //
// //   double get totalAmount {
// //     return expense.fold(
// //       0.0,
// //       (previousValue, element) =>
// //           previousValue = previousValue + element.amount,
// //     );
// //   }
// //
// //   void deleteItem(String id) {
// //     setState(() {
// //       expense.removeWhere((element) => element.id == id);
// //     });
// //   }
// //
// //   double categoryAmount(Category category) {
// //     return expense
// //         .where((element) => element.category == category)
// //         .fold(0.0, (previousValue, element) => previousValue + element.amount);
// //   }
// //
// //   @override
// //   void dispose() {
// //     // TODO: implement dispose
// //     titleController.dispose();
// //     amountController.dispose();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: Text('Expense tracker')),
// //       body: Column(
// //         children: [
// //           Expanded(
// //             child: expense.isEmpty
// //                 ? Center(child: Text('no expense yet'))
// //                 : ListView.builder(
// //                     itemBuilder: (context, index) => ListTile(
// //                       leading: Text(expense[index].amount.toString()),
// //                       title: Text(expense[index].title),
// //                       subtitle: Text(expense[index].date.toString()),
// //                       trailing: Container(
// //                         width: 150,
// //                         child: Row(
// //                           children: [
// //                             Text(expense[index].category.name),
// //                             IconButton(
// //                               icon: Icon(Icons.edit),
// //                               onPressed: () async {
// //                                 final updateExpense = await showDialog(
// //                                   context: context,
// //                                   builder: (context) => AlertDialog(
// //                                     content: EditScreen(
// //                                       id: expense[index].id,
// //                                       title: expense[index].title,
// //                                       amount: expense[index].amount,
// //                                       category: expense[index].category.name,
// //                                       date: expense[index].date,
// //                                     ),
// //                                   ),
// //                                 );
// //                                 //.then((value) {
// //                                 if (updateExpense == null) {
// //                                   return;
// //                                 }
// //                                 setState(() {
// //                                   expense[index] = updateExpense;
// //                                 });
// //                                 // });
// //                               },
// //                             ),
// //                             IconButton(
// //                               icon: Icon(Icons.delete),
// //                               onPressed: () {
// //                                 deleteItem(expense[index].id);
// //                               },
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     ),
// //                     itemCount: expense.length,
// //                   ),
// //           ),
// //           SizedBox(
// //             height: 250,
// //             child: Expanded(
// //               child: ListView.builder(
// //                 itemBuilder: (context, index) {
// //                final category = Category.values[index];
// //                 return ListTile(
// //                   title: Text(category.name),
// //                   trailing: Text('₹${categoryAmount(category).toStringAsFixed(2)}'),
// //                 );},
// //                 itemCount: Category.values.length,
// //               ),
// //             ),
// //           ),
// //           Divider(),
// //           Card(
// //             margin: EdgeInsets.all(30),
// //             child: Padding(
// //               padding: const EdgeInsets.all(8.0),
// //               child: Text('total: $totalAmount'),
// //             ),
// //           ),
// //         ],
// //       ),
// //       floatingActionButton: FloatingActionButton.small(
// //         child: Text('add'),
// //         onPressed: () {
// //           openModalSheet();
// //         },
// //       ),
// //     );
// //   }
// // }
// //
// // class EditScreen extends StatefulWidget {
// //   EditScreen({
// //     super.key,
// //     required this.id,
// //     required this.title,
// //     required this.amount,
// //     required this.category,
// //     required this.date,
// //   });
// //
// //   String id;
// //   String title;
// //   double amount;
// //   String category;
// //   DateTime date;
// //
// //   @override
// //   State<EditScreen> createState() => _EditScreenState();
// // }
// //
// // class _EditScreenState extends State<EditScreen> {
// //   late TextEditingController editTitleController = TextEditingController(
// //     text: widget.title,
// //   );
// //   late TextEditingController editAmountController = TextEditingController(
// //     text: widget.amount.toString(),
// //   );
// //   DateTime? datetime;
// //   Category? selectCategory;
// //
// //   @override
// //   void initState() {
// //     // TODO: implement initState
// //     super.initState();
// //     datetime = widget.date;
// //     selectCategory = Category.values.firstWhere(
// //       (element) => element.name == widget.category,
// //     );
// //   }
// //
// //   //TextEditingController editAmountController = TextEditingController();
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       children: [
// //         TextField(
// //           controller: editTitleController,
// //           decoration: InputDecoration(),
// //         ),
// //         TextField(
// //           controller: editAmountController,
// //           decoration: InputDecoration(),
// //         ),
// //         DropdownButton(
// //           items: Category.values.map((e) {
// //             return DropdownMenuItem(child: Text(e.name), value: e);
// //           }).toList(),
// //           value: selectCategory,
// //           onChanged: (value) {
// //             setState(() {
// //               selectCategory = value;
// //             });
// //           },
// //         ),
// //         Row(
// //           children: [
// //             Text(datetime.toString()),
// //             TextButton(
// //               onPressed: () async {
// //                 final pickdate = await showDatePicker(
// //                   context: context,
// //                   initialDate: datetime,
// //                   firstDate: DateTime(2021),
// //                   lastDate: DateTime.now(),
// //                 );
// //                 if (pickdate == null) {
// //                   return;
// //                 }
// //                 setState(() {
// //                   datetime = pickdate;
// //                 });
// //               },
// //               child: Text('edit date'),
// //             ),
// //           ],
// //         ),
// //         ElevatedButton(
// //           onPressed: () {
// //             final expense = Expenses(
// //               id: widget.id,
// //               title: editTitleController.text,
// //               amount: double.tryParse(editAmountController.text) as double,
// //               category: selectCategory!,
// //               date: datetime!,
// //             );
// //
// //             Navigator.of(context).pop(expense);
// //           },
// //           child: Text('save'),
// //         ),
// //       ],
// //     );
// //   }
// // }
