import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/features/events/presentation/widgets/worker_selector_dialog.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/features/workers/presentation/providers/worker_providers.dart';

void main() {
  Worker createWorker({
    required int id,
    required String firstName,
    required String lastName,
    String? specialty,
    bool isActive = true,
  }) {
    return Worker(
      id: id,
      firstName: firstName,
      lastName: lastName,
      phone: '600123456',
      specialty: specialty,
      isActive: isActive,
      createdAt: DateTime(2027, 1, 1),
      updatedAt: DateTime(2027, 1, 1),
    );
  }

  final workers = [
    createWorker(
      id: 1,
      firstName: 'Juan',
      lastName: 'García',
      specialty: 'Montador',
    ),
    createWorker(
      id: 2,
      firstName: 'María',
      lastName: 'Fernández',
      specialty: 'Electricista',
    ),
    createWorker(id: 3, firstName: 'Pedro', lastName: 'López', isActive: false),
  ];

  Future<void> pumpSelector(
    WidgetTester tester, {
    List<int> selectedIds = const [],
    ValueChanged<List<int>?>? onResult,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider.overrideWith((ref) => Stream.value(workers)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  final result = await showDialog<List<int>>(
                    context: context,
                    builder: (_) =>
                        WorkerSelectorDialog(selectedWorkerIds: selectedIds),
                  );

                  onResult?.call(result);
                },
                child: const Text('Abrir selector'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir selector'));
    await tester.pumpAndSettle();
  }

  group('WorkerSelectorDialog', () {
    testWidgets('shows active workers only', (tester) async {
      await pumpSelector(tester);

      expect(find.text('Juan García'), findsOneWidget);
      expect(find.text('María Fernández'), findsOneWidget);
      expect(find.text('Pedro López'), findsNothing);
    });

    testWidgets('filters workers by specialty', (tester) async {
      await pumpSelector(tester);

      await tester.enterText(find.byType(TextField), 'electricista');
      await tester.pumpAndSettle();

      expect(find.text('María Fernández'), findsOneWidget);
      expect(find.text('Juan García'), findsNothing);
    });

    testWidgets('preserves selection when filtering', (tester) async {
      List<int>? result;

      await pumpSelector(tester, onResult: (value) => result = value);

      await tester.tap(find.text('Juan García'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'María');
      await tester.pumpAndSettle();

      await tester.tap(find.text('María Fernández'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirmar (2)'));
      await tester.pumpAndSettle();

      expect(result, unorderedEquals([1, 2]));
    });

    testWidgets('cancel does not modify original selection', (tester) async {
      final originalIds = [1];
      List<int>? result;
      var dialogClosed = false;

      await pumpSelector(
        tester,
        selectedIds: originalIds,
        onResult: (value) {
          result = value;
          dialogClosed = true;
        },
      );

      await tester.tap(find.text('María Fernández'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(dialogClosed, isTrue);
      expect(result, isNull);
      expect(originalIds, [1]);
    });

    testWidgets('allows removing an assigned inactive worker', (tester) async {
      await pumpSelector(tester, selectedIds: [3]);

      expect(find.text('Pedro López'), findsOneWidget);
      expect(find.text('Trabajador inactivo'), findsOneWidget);
      expect(find.text('Confirmar (1)'), findsOneWidget);

      await tester.tap(find.text('Pedro López'));
      await tester.pumpAndSettle();

      expect(find.text('Confirmar (0)'), findsOneWidget);

      final tile = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, 'Pedro López'),
      );

      expect(tile.value, isFalse);
      expect(tile.onChanged, isNull);
    });
  });
}
