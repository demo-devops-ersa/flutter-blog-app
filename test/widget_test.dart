import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_blog_app/main.dart';

void main() {
  testWidgets('BlogApp renders app bar title', (WidgetTester tester) async {
    await tester.pumpWidget(const BlogApp());
    expect(find.text('Blog Demo'), findsOneWidget);
  });
}
