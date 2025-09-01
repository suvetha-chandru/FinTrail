import 'package:expense_tracker_client1/models/daily_model.dart';
import 'package:flutter/material.dart';

class DailyEntryTable extends StatelessWidget {
  final List<DailyModel> dailyEntries;
  const DailyEntryTable({super.key,required this.dailyEntries});

  @override
  Widget build(BuildContext context) {
    return  SingleChildScrollView(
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
                label: Text('Product Name', style: TextStyle(color: Colors.white)),
              ),
              DataColumn(
                label: Text('Amount', style: TextStyle(color: Colors.white)),
              ),
              DataColumn(
                label: Text('Category', style: TextStyle(color: Colors.white)),
              ),
              DataColumn(
                label: Center(child: Text('Date', style: TextStyle(color: Colors.white))),
              ),
            ],
            rows: dailyEntries
                .map(
                  (e) => DataRow(
                    cells: [
                      DataCell(
                        Center(child: Text(e.productName, style: TextStyle(color: Colors.white))),
                      ),
                      DataCell(
                        Center(child: Text(e.amount, style: TextStyle(color: Colors.white))),
                      ),
                      DataCell(
                        Center(child: Text(e.category, style: TextStyle(color: Colors.white))),
                      ),
                      DataCell(
                        Center(child: Text('${e.date.day}/${e.date.month}/${e.date.year}', style: TextStyle(color: Colors.white))),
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
