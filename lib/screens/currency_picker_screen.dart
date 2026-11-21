import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/currency_data.dart';

class CurrencyPickerScreen extends StatelessWidget {
  final String selected;
  const CurrencyPickerScreen({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiền tệ'),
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
            color: scheme.surface,
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tiền tệ mặc định', style: theme.textTheme.titleMedium),
                Flexible(
                  child: Text(
                    '$selected (${currencyInfo(selected).name})',
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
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
                  tileColor: scheme.surface,
                  title: Text(
                    '${c.code} (${c.symbol})',
                    style: theme.textTheme.bodyLarge,
                  ),
                  subtitle: Text(c.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (c.code != 'USD')
                        Text(
                          '${c.code} 1 = USD ${c.usdRate.toStringAsFixed(4)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: isSelected
                            ? colors.brandYellow
                            : Colors.transparent,
                        child: isSelected
                            ? Icon(Icons.check, color: colors.onBrandYellow)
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
