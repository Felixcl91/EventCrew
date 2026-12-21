import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/features/workers/presentation/screens/worker_form_screen.dart';
import 'package:eventcrew/features/workers/presentation/providers/worker_providers.dart';

void main() {
  Future<void> pumpForm(WidgetTester tester, {Worker? worker}) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: WorkerFormScreen(worker: worker)),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('WorkerFormScreen', () {
    testWidgets('Displays worker creation form', (tester) async {
      await pumpForm(tester);

      expect(find.text('Nuevo trabajador'), findsOneWidget);
      expect(find.text('Datos del trabajador'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(6));
      expect(find.byType(SwitchListTile), findsOneWidget);
      expect(find.text('Guardar trabajador'), findsOneWidget);
    });

    testWidgets('Validates required fields', (tester) async {
      await pumpForm(tester);

      final saveButton = find.text('Guardar trabajador');

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Este campo es obligatorio'), findsNWidgets(3));
    });

    testWidgets('Rejects invalid phone numbers', (tester) async {
      await pumpForm(tester);

      final phoneField = find.byType(TextFormField).at(2);

      await tester.ensureVisible(phoneField);
      await tester.enterText(phoneField, '600ABC001');
      await tester.pumpAndSettle();

      expect(find.text('Introduce un teléfono válido'), findsOneWidget);
    });

    testWidgets('Rejects invalid email addresses', (tester) async {
      await pumpForm(tester);

      final emailField = find.byType(TextFormField).at(3);

      await tester.ensureVisible(emailField);
      await tester.enterText(emailField, 'marcos@example');
      await tester.pumpAndSettle();

      expect(
        find.text('Introduce un correo electrónico válido'),
        findsOneWidget,
      );
    });

    testWidgets('Displays existing worker data when editing', (tester) async {
      final worker = Worker(
        id: 1,
        firstName: 'Marcos',
        lastName: 'García López',
        phone: '600000001',
        email: 'marcos@example.com',
        specialty: 'Montador',
        notes: 'Experiencia en ferias',
        isActive: false,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      await pumpForm(tester, worker: worker);

      expect(find.text('Editar trabajador'), findsOneWidget);
      expect(find.text('Guardar cambios'), findsOneWidget);

      final fields = tester
          .widgetList<TextFormField>(find.byType(TextFormField))
          .toList();

      expect(fields[0].controller!.text, 'Marcos');
      expect(fields[1].controller!.text, 'García López');
      expect(fields[2].controller!.text, '600000001');
      expect(fields[3].controller!.text, 'marcos@example.com');
      expect(fields[4].controller!.text, 'Montador');
      expect(fields[5].controller!.text, 'Experiencia en ferias');

      final activeSwitch = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile),
      );

      expect(activeSwitch.value, isFalse);
    });

    testWidgets('Disables form interactions while saving', (tester) async {
      final actions = LoadingWorkerActions();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [workerActionsProvider.overrideWith(() => actions)],
          child: const MaterialApp(home: WorkerFormScreen()),
        ),
      );

      await tester.pumpAndSettle();

      actions.simulateSaving();

      await tester.pump();

      expect(find.text('Guardando...'), findsOneWidget);

      final fields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      );

      expect(fields, hasLength(6));

      for (final field in fields) {
        expect(field.enabled, isFalse);
      }

      final activeSwitch = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile),
      );

      expect(activeSwitch.onChanged, isNull);

      final saveButton = tester.widget<FilledButton>(find.byType(FilledButton));

      expect(saveButton.onPressed, isNull);

      final popScope = tester.widget<PopScope>(find.byType(PopScope));

      expect(popScope.canPop, isFalse);

      actions.simulateFinished();

      await tester.pumpAndSettle();

      expect(find.text('Guardar trabajador'), findsOneWidget);

      final enabledFields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      );

      for (final field in enabledFields) {
        expect(field.enabled, isTrue);
      }

      final enabledButton = tester.widget<FilledButton>(
        find.byType(FilledButton),
      );

      expect(enabledButton.onPressed, isNotNull);

      final enabledPopScope = tester.widget<PopScope>(find.byType(PopScope));

      expect(enabledPopScope.canPop, isTrue);
    });
  });
}

class LoadingWorkerActions extends WorkerActions {
  @override
  Future<void> build() {
    return Future<void>.value();
  }

  void simulateSaving() {
    state = const AsyncLoading();
  }

  void simulateFinished() {
    state = const AsyncData(null);
  }
}
