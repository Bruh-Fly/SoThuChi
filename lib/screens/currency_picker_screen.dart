import 'package:flutter/material.dart';

import '../utils/currency_data.dart';
import '../utils/ui_helpers.dart';

class CurrencyPickerScreen extends StatelessWidget {
  final String selected;
  const CurrencyPickerScreen({super.key, required this.selected});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: T4.bg,
    appBar: AppBar(
      backgroundColor: T4.yellow,
      title: const Text(
        'Tiền tệ',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      actions: [
        IconButton(
          tooltip: 'Tìm kiếm tiền tệ',
          onPressed: () => showSearch(
            context: context,
            delegate: _CurrencySearchDelegate(selected),
          ),
          icon: const Icon(Icons.search),
        ),
      ],
    ),
    body: Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tiền tệ mặc định', style: TextStyle(fontSize: 18)),
              Text(
                '$selected (${currencyInfo(selected).name})',
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: allCurrencies.length,
            itemBuilder: (_, i) {
              final c = allCurrencies[i];
              final isSelected = c.code == selected;
              return ListTile(
                tileColor: Colors.white,
                title: Text(
                  '${c.code} (${c.symbol})',
                  style: const TextStyle(fontSize: 17),
                ),
                subtitle: Text(c.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (c.code != 'USD')
                      Text(
                        '${c.code} 1 = USD ${c.usdRate.toStringAsFixed(4)}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                    const SizedBox(width: 12),
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: isSelected
                          ? T4.yellow
                          : Colors.transparent,
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.black)
                          : null,
                    ),
                  ],
                ),
                onTap: () => Navigator.pop(context, c),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _CurrencySearchDelegate extends SearchDelegate<CurrencyInfo?> {
  final String selected;
  _CurrencySearchDelegate(this.selected);

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear)),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_back),
  );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final list = allCurrencies
        .where(
          (c) =>
              '${c.code} ${c.name}'.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    return ListView(
      children: [
        for (final c in list)
          ListTile(
            title: Text('${c.code} (${c.symbol})'),
            subtitle: Text(c.name),
            trailing: c.code == selected ? const Icon(Icons.check) : null,
            onTap: () => close(context, c),
          ),
      ],
    );
  }
}
