import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashboi/shared/widgets/page_container.dart';
import 'package:pashboi/shared/widgets/responsive_content.dart';

void main() {
  testWidgets('uses themed abstract shapes behind page content', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        home: const Scaffold(body: PageContainer(child: Text('Page content'))),
      ),
    );

    expect(find.byType(Image), findsNothing);
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is! DecoratedBox) return false;
        final decoration = widget.decoration;
        return decoration is BoxDecoration &&
            decoration.gradient is LinearGradient;
      }),
      findsOneWidget,
    );
    expect(find.byType(Positioned), findsNWidgets(3));
    expect(find.text('Page content'), findsOneWidget);
    expect(find.byType(ResponsiveContent), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
