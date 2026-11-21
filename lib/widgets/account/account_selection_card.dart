import 'package:flutter/material.dart';
import '../../data/accounts/account_icon_catalog.dart';
import '../../models/account.dart';
import '../../utils/ui_helpers.dart';

class AccountSelectionCard extends StatelessWidget {
  final Account? account;
  final String emptyLabel;
  final VoidCallback onTap;

  const AccountSelectionCard({
    super.key,
    required this.account,
    required this.emptyLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xffe5e5e5),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: SizedBox(
        height: 158,
        child: Center(
          child: account == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: const Color(0xffffd740),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: const Icon(Icons.add, size: 48),
                    ),
                    const SizedBox(height: 14),
                    Text(emptyLabel, style: const TextStyle(fontSize: 17)),
                  ],
                )
              : Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 31,
                        backgroundColor: const Color(0xffffd740),
                        child: Icon(
                          AccountIconCatalog.iconByCodePoint(account!.iconCode),
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        account!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${account!.currencyCode} ${fmtMoney(account!.balance)}',
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    ),
  );
}
