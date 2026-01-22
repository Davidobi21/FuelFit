import 'package:flutter/material.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class NoResultsWidget extends StatelessWidget {
  const NoResultsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          const Icon(Icons.search, size: 64),
          context.responsive.heightBox(8, min: 6, max: 9),
          Text(S.of(context).noResultsFound,
              style: Theme.of(context).textTheme.titleMedium)
        ],
      ),
    );
  }
}
