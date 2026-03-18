import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_kt_5/app.dart';
import 'package:flutter_kt_5/user_session_storage.dart';

void main() {
  testWidgets('user can sign in and sign out locally', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final InMemoryUserSessionStorage storage = InMemoryUserSessionStorage();

    await tester.pumpWidget(UserProfileApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Авторизация'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Имя'), 'Игорь');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'igor@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Город'),
      'Москва',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'О себе'),
      'Люблю Flutter',
    );

    await tester.ensureVisible(find.text('Сохранить и войти'));
    await tester.tap(find.text('Сохранить и войти'));
    await tester.pumpAndSettle();

    expect(find.text('Здравствуйте, Игорь!'), findsOneWidget);
    expect(find.text('igor@example.com'), findsOneWidget);
    expect(find.text('Москва'), findsOneWidget);
    expect(find.text('Люблю Flutter'), findsOneWidget);

    await tester.tap(find.text('Выйти из аккаунта'));
    await tester.pumpAndSettle();

    expect(find.text('Авторизация'), findsOneWidget);
    expect(
      find.text('Данные подставлены из локального хранилища.'),
      findsOneWidget,
    );

    final session = await storage.readSession();
    expect(session.isAuthorized, isFalse);
    expect(session.profile?.name, 'Игорь');
  });
}
