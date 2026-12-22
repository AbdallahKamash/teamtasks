import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/motion.dart';
import '../../../helpers/pump_app.dart';

Finder _editable() => find.byType(EditableText);

EditableText _editableWidget(WidgetTester tester) =>
    tester.widget<EditableText>(_editable());

Border _border(WidgetTester tester) {
  final box = tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(TTFieldFrame),
          matching: find.byType(DecoratedBox),
        ),
      )
      .firstWhere((b) => b.position == DecorationPosition.foreground);
  return (box.decoration as BoxDecoration).border! as Border;
}

Widget _gallery({required bool arabic}) => SingleChildScrollView(
  padding: const EdgeInsets.all(AppSpace.x5),
  child: Column(
    spacing: AppSpace.x4,
    children: [
      TTTextField(
        label: arabic ? 'عنوان المهمة' : 'Task title',
        hint: arabic ? 'مثال: مراجعة العقد' : 'Such as: review the contract',
        helper: arabic ? 'اجعله قصيرًا وواضحًا' : 'Keep it short',
        maxLength: 80,
      ),
      TTTextField(
        label: arabic ? 'البريد الإلكتروني' : 'Email',
        initialValue: 'sara@example.com',
        keyboardType: TextInputType.emailAddress,
        prefix: const Icon(AppIcons.mail),
        errorText: arabic
            ? 'هذا البريد مسجّل بالفعل. سجّل الدخول بدلًا من ذلك.'
            : 'This email is already registered. Sign in instead.',
        maxLength: 60,
      ),
      TTTextField(
        label: arabic ? 'كلمة المرور' : 'Password',
        initialValue: 'secret',
        obscure: true,
      ),
      TTTextField(
        label: arabic ? 'الوصف' : 'Description',
        initialValue: arabic ? 'سطر أول\nسطر ثانٍ' : 'One\nTwo',
        minLines: 3,
        maxLines: 6,
      ),
      TTTextField(
        label: arabic ? 'معطّل' : 'Disabled',
        initialValue: 'x',
        enabled: false,
      ),
    ],
  ),
);

void main() {
  for (final m in kThemeMatrix) {
    testWidgets('renders its states, ${m.name}', (tester) async {
      await tester.pumpApp(
        _gallery(arabic: m.locale == kArabic),
        locale: m.locale,
        brightness: m.brightness,
        size: TestSizes.phone,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    await tester.pumpApp(
      _gallery(arabic: true),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
    await expectMeetsA11yGuidelines(tester);
  });

  testWidgets('the text field carries its label once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      const TTTextField(label: 'Title', initialValue: 'Report'),
    );
    expect(find.bySemanticsLabel('Title'), findsOneWidget);
    expect(
      tester.getSemantics(_editable()),
      isSemantics(
        label: 'Title',
        value: 'Report',
        isTextField: true,
        isEnabled: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a hidden label is still read', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(const TTTextField(label: 'Search', showLabel: false));
    expect(find.text('Search'), findsNothing);
    expect(
      tester.getSemantics(_editable()),
      isSemantics(label: 'Search', isTextField: true),
    );
    handle.dispose();
  });

  testWidgets('the resting border is lineStrong in both themes', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpApp(
        const TTTextField(label: 'Title'),
        brightness: brightness,
      );
      expect(
        _border(tester).top.color,
        AppColors.of(brightness).lineStrong,
        reason: brightness.name,
      );
    }
  });

  testWidgets('focus thickens the border and moves nothing', (tester) async {
    await tester.pumpApp(
      const Column(
        children: [
          TTTextField(label: 'Title', helper: 'Help'),
          Text('Below'),
        ],
      ),
    );
    final text = tester.getRect(_editable());
    final below = tester.getRect(find.text('Below'));
    expect(_border(tester).top.width, 1);
    expect(_border(tester).top.color, AppColors.light.lineStrong);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(_border(tester).top.width, 2);
    expect(_border(tester).top.color, AppColors.light.textPrimary);
    expect(tester.getRect(_editable()), text);
    expect(tester.getRect(find.text('Below')), below);
  });

  testWidgets('an error is an icon and text in a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      const TTTextField(
        label: 'Title',
        helper: 'Help',
        errorText: 'Add a title',
      ),
    );
    expect(find.text('Help'), findsNothing);
    expect(find.byIcon(AppIcons.error), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Add a title')).style!.color,
      AppColors.light.signalText,
    );
    expect(
      tester.getSemantics(find.text('Add a title')),
      isSemantics(label: 'Add a title', isLiveRegion: true),
    );
    handle.dispose();
  });

  for (final (inForm, mode, live) in [
    (false, AutovalidateMode.always, true),
    (true, AutovalidateMode.always, true),
    (true, AutovalidateMode.disabled, false),
  ]) {
    testWidgets('validator errors are announced once: form $inForm, $mode', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final form = GlobalKey<FormState>();
      final field = TTTextField(
        label: 'Title',
        autovalidateMode: mode,
        validator: (_) => 'Add a title',
      );
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(supportsAnnounce: true),
            child: inForm ? Form(key: form, child: field) : field,
          ),
        ),
      );
      form.currentState?.validate();
      await tester.pump();
      expect(
        tester.getSemantics(find.text('Add a title')),
        isSemantics(isLiveRegion: live),
      );
      handle.dispose();
    });
  }

  group('an error', () {
    Widget field(String? error) =>
        TTTextField(label: 'Title', errorText: error);
    double height(WidgetTester tester) =>
        tester.getSize(find.byType(TTFieldFrame)).height;
    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(TTFieldFrame),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;

    testWidgets('fades and grows in, and its room closes after it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final change = await pumpChanging<String?>(tester, null, field);
      final without = height(tester);

      change('Add a title');
      await tester.pump();
      expect(height(tester), without);
      expect(opacity(tester), 0);
      expect(
        tester.getSemantics(find.text('Add a title')),
        isSemantics(label: 'Add a title', isLiveRegion: true),
        reason: 'read out without waiting for the motion',
      );
      await tester.pump(AppMotion.fast ~/ 3);
      final early = height(tester);
      expect(early, greaterThan(without));
      expect(opacity(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      final full = height(tester);
      expect(full, greaterThan(early));
      expect(opacity(tester), 1);

      change(null);
      await tester.pump();
      expect(find.text('Add a title'), findsNothing);
      expect(height(tester), full);
      await tester.pump(AppMotion.fast ~/ 3);
      expect(height(tester), inExclusiveRange(without, full));
      await tester.pumpAndSettle();
      expect(height(tester), without);
      handle.dispose();
    });

    testWidgets('there from the start does not move', (tester) async {
      await tester.pumpApp(field('Add a title'), settle: false);
      final first = height(tester);
      expect(opacity(tester), 1);
      await tester.pumpAndSettle();
      expect(height(tester), first);
    });

    for (final ios in [false, true]) {
      testWidgets('is there at once with reduced motion, iOS: $ios', (
        tester,
      ) async {
        final change = await pumpChanging<String?>(
          tester,
          null,
          field,
          reducedMotion: !ios,
          iosReducedMotion: ios,
        );
        final without = height(tester);
        change('Add a title');
        await tester.pump();
        final full = height(tester);
        expect(full, greaterThan(without));
        expect(opacity(tester), 1);
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pumpAndSettle();
        expect(height(tester), full);
        change(null);
        await tester.pump();
        expect(height(tester), without);
      });
    }
  });

  testWidgets('works inside a Form', (tester) async {
    final form = GlobalKey<FormState>();
    final controller = TextEditingController(text: 'start');
    addTearDown(controller.dispose);
    String? saved;
    await tester.pumpApp(
      Form(
        key: form,
        child: TTTextField(
          label: 'Title',
          controller: controller,
          validator: (v) => v!.isEmpty ? 'Add a title' : null,
          onSaved: (v) => saved = v,
        ),
      ),
    );
    controller.text = '';
    expect(form.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Add a title'), findsOneWidget);

    await tester.enterText(_editable(), 'Report');
    expect(form.currentState!.validate(), isTrue);
    form.currentState!.save();
    await tester.pump();
    expect(find.text('Add a title'), findsNothing);
    expect(saved, 'Report');

    form.currentState!.reset();
    await tester.pump();
    expect(controller.text, 'start');
  });

  testWidgets('swapping the controller keeps the form value in step', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final second = TextEditingController(text: '');
    addTearDown(second.dispose);
    Widget build(TextEditingController? controller) => Form(
      key: form,
      child: TTTextField(
        label: 'Title',
        controller: controller,
        validator: (v) => v!.isEmpty ? 'Empty' : null,
      ),
    );
    await tester.pumpApp(build(null));
    await tester.enterText(_editable(), 'typed');
    await tester.pumpApp(build(second));
    expect(form.currentState!.validate(), isFalse);
    await tester.pumpApp(build(null));
    await tester.enterText(_editable(), 'again');
    expect(form.currentState!.validate(), isTrue);
  });

  testWidgets('reveals and hides a password', (tester) async {
    await tester.pumpApp(
      const TTTextField(label: 'Password', initialValue: 'x', obscure: true),
    );
    expect(_editableWidget(tester).obscureText, isTrue);
    await tester.tap(find.byIcon(AppIcons.eye));
    await tester.pumpAndSettle();
    expect(_editableWidget(tester).obscureText, isFalse);
    expect(tester.getSize(find.byType(TTIconButton)), const Size(48, 48));
    expect(
      tester.widget<TTIconButton>(find.byType(TTIconButton)).label,
      'Hide password',
    );
    await tester.tap(find.byIcon(AppIcons.eyeOff));
    await tester.pumpAndSettle();
    expect(_editableWidget(tester).obscureText, isTrue);
  });

  testWidgets('counts characters', (tester) async {
    await tester.pumpApp(const TTTextField(label: 'Title', maxLength: 5));
    expect(find.text('0/5'), findsOneWidget);
    await tester.enterText(_editable(), 'مرحبا بك');
    await tester.pump();
    expect(find.text('5/5'), findsOneWidget);
  });

  testWidgets('emails and numbers stay left-to-right in Arabic', (
    tester,
  ) async {
    for (final (type, direction) in [
      (TextInputType.emailAddress, TextDirection.ltr),
      (const TextInputType.numberWithOptions(decimal: true), TextDirection.ltr),
    ]) {
      await tester.pumpApp(
        TTTextField(label: 'حقل', keyboardType: type, initialValue: 'a@b.c'),
        locale: kArabic,
      );
      expect(_editableWidget(tester).textDirection, direction);
      expect(_editableWidget(tester).textAlign, TextAlign.right);
    }
  });

  for (final locale in [kEnglish, kArabic]) {
    final page = locale == kArabic ? TextDirection.rtl : TextDirection.ltr;

    group('the direction of what is typed, ${locale.languageCode}', () {
      RenderEditable render(WidgetTester tester) =>
          tester.state<EditableTextState>(_editable()).renderEditable;

      /// The caret before the character at [offset], from the left of the text.
      double caret(WidgetTester tester, int offset) => render(
        tester,
      ).getLocalRectForCaret(TextPosition(offset: offset)).center.dx;

      testWidgets('follows the page while empty, and then the text', (
        tester,
      ) async {
        await tester.pumpApp(
          const TTTextField(label: 'Title', hint: 'Hint'),
          locale: locale,
        );
        final width = render(tester).size.width;
        void expectDirection(TextDirection direction) {
          expect(_editableWidget(tester).textDirection, direction);
          expect(_editableWidget(tester).textAlign, TextAlign.start);
          // The first character starts at the edge its script starts from.
          final start = caret(tester, 0);
          expect(
            direction == TextDirection.ltr ? start : width - start,
            lessThan(AppSpace.x2),
          );
        }

        expectDirection(page);
        await tester.showKeyboard(_editable());

        const latin = 'Call the bank?';
        await tester.enterText(_editable(), latin);
        await tester.pump();
        expectDirection(TextDirection.ltr);
        expect(
          caret(tester, latin.length),
          greaterThan(caret(tester, latin.length - 1)),
          reason: 'the question mark ends the sentence on the right',
        );

        const arabic = 'اتصل بالبنك؟';
        await tester.enterText(_editable(), arabic);
        await tester.pump();
        expectDirection(TextDirection.rtl);
        expect(
          caret(tester, arabic.length),
          lessThan(caret(tester, arabic.length - 1)),
          reason: 'the question mark ends the sentence on the left',
        );

        // No letter decides.
        await tester.enterText(_editable(), '2026?');
        await tester.pump();
        expect(_editableWidget(tester).textDirection, page);

        await tester.enterText(_editable(), '');
        await tester.pump();
        expectDirection(page);
      });

      testWidgets('is known from the start and follows the controller', (
        tester,
      ) async {
        final controller = TextEditingController(text: 'اتصل بالبنك');
        addTearDown(controller.dispose);
        await tester.pumpApp(
          TTTextField(label: 'Title', controller: controller),
          locale: locale,
        );
        expect(_editableWidget(tester).textDirection, TextDirection.rtl);
        controller.text = 'Call the bank';
        await tester.pump();
        expect(_editableWidget(tester).textDirection, TextDirection.ltr);
      });

      testWidgets('is left-to-right for an email, empty or not', (
        tester,
      ) async {
        await tester.pumpApp(
          const TTTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
          ),
          locale: locale,
        );
        for (final text in ['', 'sara@example.com', 'سارة']) {
          await tester.enterText(_editable(), text);
          await tester.pump();
          expect(_editableWidget(tester).textDirection, TextDirection.ltr);
        }
      });
    });
  }

  testWidgets('a disabled field takes no input', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(const TTTextField(label: 'Title', enabled: false));
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pump();
    expect(_editableWidget(tester).focusNode.hasFocus, isFalse);
    expect(
      tester.getSemantics(_editable()),
      isSemantics(label: 'Title', isTextField: true, isEnabled: false),
    );
    handle.dispose();
  });
}
