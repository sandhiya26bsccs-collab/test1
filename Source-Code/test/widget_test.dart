import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paint_picker/main.dart';
import 'package:paint_picker/state/home_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void configurePhoneViewport(WidgetTester tester) {
  // Use a phone-sized viewport so mobile widgets are on screen.
  tester.view.physicalSize = const Size(400, 820);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() => tester.view.resetPhysicalSize());
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('PaintPicker shows catalogue and previews a chosen colour',
      (tester) async {
    configurePhoneViewport(tester);
    final state = HomeState();
    await state.load();
    await tester.pumpWidget(PaintPickerApp(state: state));

    expect(find.text('Explore colours'), findsOneWidget);
    expect(find.text('Alabaster'), findsOneWidget);

    await tester.tap(find.text('Alabaster'));
    await tester.pumpAndSettle();

    expect(find.text('Wall Preview'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('preview-scroll')),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-room-color')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Home'));
    await tester.pumpAndSettle();

    expect(find.text('1/6'), findsOneWidget);
    expect(find.textContaining('Alabaster · #F5F1E8'), findsOneWidget);
  });

  testWidgets('custom colours can be created from the dialog', (tester) async {
    configurePhoneViewport(tester);
    final state = HomeState();
    await state.load();
    await tester.pumpWidget(PaintPickerApp(state: state));

    await tester.tap(find.byTooltip('Create custom colour'));
    await tester.pumpAndSettle();

    expect(find.text('Create a colour'), findsOneWidget);
    await tester.enterText(
        find.byKey(const Key('custom-color-name')), 'Sunny Yellow');
    await tester.tap(find.text('Use colour'));
    await tester.pumpAndSettle();

    expect(find.text('Wall Preview'), findsOneWidget);
    expect(state.customColors, hasLength(1));
    expect(state.selectedColor.name, 'Sunny Yellow');
  });
}
