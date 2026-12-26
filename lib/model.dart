enum Categories { Food, Travel, Shopping, Bills, Other }

class ExpenseModal {
  String id;
  String title;
  double amount;
  Categories categories;
  DateTime date;

  ExpenseModal({
    required this.id,
    required this.title,
    required this.amount,
    required this.categories,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': categories.name,
      'date': date.toIso8601String(),
    };
  }

  factory ExpenseModal.fromJson(Map<String, dynamic> json) {
    return ExpenseModal(
      id: json['id'],
      title: json['title'],
      amount: (json['amount'] as num).toDouble(),
      categories: Categories.values.firstWhere((e) => e.name == json['category']),
      date: DateTime.parse(json['date']),
    );
  }
}

// enum Categoreis { food, travel, shopping, bill, other }
//
// class Expenses {
//   String id;
//   String title;
//   double amount;
//   Categoreis category;
//   DateTime date;
//
//   Expenses({
//     required this.id,
//     required this.title,
//     required this.amount,
//     required this.category,
//     required this.date,
//   });
// }
//
