import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moopro/domain/conflict_record_display.dart';
import 'package:moopro/widgets/conflict_record_tile.dart';

void main() {
  testWidgets('does not truncate a long breadcrumb title — it wraps instead of '
      'ellipsizing (a conflicting record\'s full container path must stay '
      'readable)', (tester) async {
    const longTitle =
        'Income › Spendings › Holiday › Transport → '
        'Income › Spendings › Savings';
    const display = ConflictRecordDisplay(
      icon: Icons.account_tree_outlined,
      iconColor: Colors.blueGrey,
      title: longTitle,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ConflictRecordSummaryTile(display: display)),
      ),
    );

    final titleText = tester.widget<Text>(find.text(longTitle));
    expect(titleText.maxLines, isNull);
    expect(titleText.overflow, isNot(TextOverflow.ellipsis));
  });
}
