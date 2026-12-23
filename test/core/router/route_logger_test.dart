import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/router/route_logger.dart';

void main() {
  test('a route is its path and its safe parameters; what the user typed stays out', () {
    expect(RouteLogger.describe(Uri.parse('/wallet?id=momo')), '/wallet {id: momo}');
    expect(RouteLogger.describe(Uri.parse('/add?amount=314000&note=secret')), '/add');
    expect(RouteLogger.describe(Uri.parse('/lock?next=%2Fadd%3Fnote%3Dsecret')), '/lock');
  });

  testWidgets('each change is heard once: open, push, back, and not a refresh', (WidgetTester tester) async {
    final List<String> heard = <String>[];
    final GoRouter router = GoRouter(
      initialLocation: '/home',
      routes: <RouteBase>[
        for (final String path in <String>['/home', '/wallet']) GoRoute(path: path, builder: (BuildContext _, GoRouterState _) {
          return Text(path, textDirection: TextDirection.ltr);
        }),
      ],
    );
    final RouteLogger logger = RouteLogger(router, log: heard.add);

    addTearDown(router.dispose);
    addTearDown(logger.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.push<void>('/wallet?id=momo').ignore();
    await tester.pumpAndSettle();
    router.refresh();
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    expect(heard, <String>['opened /home', '/home => /wallet {id: momo}', '/wallet {id: momo} => /home']);
  });
}
