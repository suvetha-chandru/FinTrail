import 'package:expense_tracker_client1/models/monthly_model.dart';
import 'package:flutter/material.dart';

class ExpenseTable extends StatelessWidget {
  final List<ExpenseEntry> entries;

  const ExpenseTable({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicWidth(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: DataTable(
            columnSpacing: 42,
            headingRowColor: WidgetStateColor.resolveWith(
              (states) => Color.fromARGB(255, 18, 14, 24),
            ),
            columns: const [
              DataColumn(
                label: Text('Title', style: TextStyle(color: Colors.white)),
              ),
              DataColumn(
                label: Text('Category', style: TextStyle(color: Colors.white)),
              ),
              DataColumn(
                label: Text('Sub-Category', style: TextStyle(color: Colors.white)),
              ),
              DataColumn(
                label: Text('Amount', style: TextStyle(color: Colors.white)),
              ),
            ],
            rows: entries
                .map(
                  (e) => DataRow(
                    cells: [
                      DataCell(
                        Center(child: Text(e.title, style: TextStyle(color: Colors.white))),
                      ),
                      DataCell(
                        Center(child: Text(e.category, style: TextStyle(color: Colors.white))),
                      ),
                      DataCell(
                        Center(child: Text(e.subCategory, style: TextStyle(color: Colors.white))),
                      ),
                      DataCell(
                        Center(child: Text(e.amount, style: TextStyle(color: Colors.white))),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
