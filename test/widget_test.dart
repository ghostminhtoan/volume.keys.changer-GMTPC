import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volume_keys_changer/l10n/app_strings.dart';
import 'package:volume_keys_changer/main.dart';
import 'package:volume_keys_changer/models/action_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ActionCatalog contains all 48 actions across 5 categories', () {
    expect(ActionCatalog.categories.length, 5);
    expect(ActionCatalog.byCategory('actions').length, 14);
    expect(ActionCatalog.byCategory('system').length, 19);
    expect(ActionCatalog.byCategory('media').length, 6);
    expect(ActionCatalog.byCategory('application').length, 4);
    expect(ActionCatalog.byCategory('navigation').length, 5);
    expect(ActionCatalog.all.length, 48);

    // Every action must have distinct EN/VI labels (not raw ID fallback)
    const en = AppStrings(AppLocale.en);
    const vi = AppStrings(AppLocale.vi);
    for (final a in ActionCatalog.all) {
      expect(en.actionLabel(a.id), isNot(equals(a.id)));
      expect(vi.actionLabel(a.id), isNot(equals(a.id)));
    }
  });

  testWidgets('Home screen renders Image 7 sections and toggles EN/VI',
      (WidgetTester tester) async {
    const channel = MethodChannel('com.gmtpc.volume_keys_changer/methods');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getConfig':
        case 'saveConfig':
          return call.arguments is Map ? call.arguments : <String, Object?>{};
        case 'resetConfig':
          return <String, Object?>{};
        case 'getPermissions':
          return <String, bool>{
            'accessibility': false,
            'accessibilityConnected': false,
            'writeSettings': false,
            'dnd': false,
            'battery': false,
            'notifications': false,
          };
        default:
          return null;
      }
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    await tester.pumpWidget(const VolumeKeysChangerApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Volume Keys Changer'), findsOneWidget);
    expect(find.text('Bypass Volume Dialog'), findsOneWidget);
    expect(find.text('Volume Up Actions'), findsOneWidget);
    expect(find.text('Volume Down Actions'), findsOneWidget);
    expect(find.text('Haptic & Vibration'), findsOneWidget);
    expect(find.text('Update Beta'), findsOneWidget);
    expect(find.text('Reset to Default'), findsOneWidget);

    // Switch language to VI
    await tester.tap(find.text('VI'));
    await tester.pumpAndSettle();

    expect(find.text('Bỏ qua hộp thoại âm lượng'), findsOneWidget);
    expect(find.text('Hành động phím Tăng âm'), findsOneWidget);
    expect(find.text('Cập nhật Beta'), findsOneWidget);
    expect(find.text('Khôi phục mặc định'), findsOneWidget);

    // Open Choose Action sheet on Volume Up -> Single Press
    await tester.tap(find.text('Nhấn đơn').first);
    await tester.pumpAndSettle();

    expect(find.text('Chọn hành động'), findsOneWidget);
    expect(find.text('ÁP DỤNG'), findsOneWidget);
  });
}
