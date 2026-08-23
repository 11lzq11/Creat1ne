import 'package:creat1ne/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('app.creat1ne/device');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      return {
        'machine': 'iPhone10,6',
        'name': '测试设备',
        'systemName': 'iOS',
        'systemVersion': '16.7',
        'systemBuild': '20H19',
      };
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('显示 Creat1ne 设备概览', (tester) async {
    await tester.pumpWidget(const Creat1neApp());
    await tester.pumpAndSettle();

    expect(find.text('Creat1ne'), findsWidgets);
    expect(find.text('iPhone10,6'), findsOneWidget);
    expect(find.text('16.7'), findsOneWidget);
    expect(find.text('默认只读'), findsOneWidget);
    expect(find.text('Material 3'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('palera1n'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('palera1n'), findsOneWidget);
    expect(find.text('先同意协议'), findsOneWidget);
  });
}
