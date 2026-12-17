import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lab_final/main.dart';
import 'package:lab_final/models/pc_component.dart';
import 'package:lab_final/services/component_repository.dart';
import 'package:lab_final/services/settings_service.dart';
import 'package:lab_final/state/build_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('PcComponent fromJson and toJson round-trip preserves all fields', () {
    final Map<String, dynamic> raw = <String, dynamic>{
      'id': 12,
      'title': 'DDR5 32GB 6400MHz CL30',
      'body': 'SK Hynix A-Die Dual Channel Kit',
      'userId': 3,
      'category': 'ram',
    };

    final PcComponent part = PcComponent.fromJson(raw);
    expect(part.id, 12);
    expect(part.name, 'DDR5 32GB 6400MHz CL30');
    expect(part.category, ComponentCategory.ram);
    expect(part.toJson(), raw);
  });

  test('SettingsService persists themeMode, category filter, and sort order',
      () async {
    final SettingsService service = SettingsService();

    await service.saveThemeMode(ThemeMode.dark);
    await service.saveSelectedCategory(ComponentCategory.gpu);
    await service.saveSortAlphabetically(true);

    expect(await service.loadThemeMode(), ThemeMode.dark);
    expect(await service.loadSelectedCategory(), ComponentCategory.gpu);
    expect(await service.loadSortAlphabetically(), isTrue);
  });

  test('ComponentRepository performs GET list, GET one, POST, PUT, and DELETE',
      () async {
    final MockClient mockClient = MockClient((http.Request request) async {
      if (request.method == 'GET' && request.url.path.endsWith('/posts')) {
        return http.Response(
          jsonEncode([
            <String, dynamic>{
              'id': 1,
              'title': 'Intel Core i7-13700F',
              'body': '16-Core Desktop Processor',
              'userId': 1,
              'category': 'cpu',
            },
          ]),
          200,
        );
      }
      if (request.method == 'GET' && request.url.path.endsWith('/posts/1')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'id': 1,
            'title': 'Intel Core i7-13700F',
            'body': '16-Core Desktop Processor',
            'userId': 1,
            'category': 'cpu',
          }),
          200,
        );
      }
      if (request.method == 'POST') {
        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;
        body['id'] = 101;
        return http.Response(jsonEncode(body), 201);
      }
      if (request.method == 'PUT') {
        return http.Response(request.body, 200);
      }
      if (request.method == 'DELETE') {
        return http.Response('{}', 200);
      }
      return http.Response('{}', 404);
    });

    final ComponentRepository repo = ComponentRepository(client: mockClient);

    final List<PcComponent> list = await repo.fetchComponents();
    expect(list.length, 1);

    final PcComponent single = await repo.fetchComponentById(1);
    expect(single.name, 'Intel Core i7-13700F');

    final PcComponent created = await repo.createComponent(
      const PcComponent(
        id: 0,
        name: 'RTX 4070 Ti',
        specs: '12GB GDDR6X Graphics Card',
        category: ComponentCategory.gpu,
      ),
    );
    expect(created.id, 101);
    expect(created.category, ComponentCategory.gpu);

    final PcComponent updated = await repo.updateComponent(
      single.copyWith(name: 'Intel Core i7-13700K'),
    );
    expect(updated.name, 'Intel Core i7-13700K');

    await repo.deleteComponent(1);
    repo.dispose();
  });

  testWidgets(
    'App handles Error+Retry, Form validation+Create, Detail+Delete, and Empty State',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      int getListCalls = 0;

      final MockClient mockClient = MockClient((http.Request request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/posts')) {
          getListCalls++;
          if (getListCalls == 1) {
            return http.Response('Server Error', 500);
          }
          return http.Response(
            jsonEncode([
              <String, dynamic>{
                'id': 1,
                'title': 'Intel Core i7-13700F',
                'body': '16-Core LGA1700 Desktop Processor',
                'userId': 1,
                'category': 'cpu',
              },
            ]),
            200,
          );
        }
        if (request.method == 'GET' && request.url.path.endsWith('/posts/1')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'id': 1,
              'title': 'Intel Core i7-13700F',
              'body': '16-Core LGA1700 Desktop Processor',
              'userId': 1,
              'category': 'cpu',
            }),
            200,
          );
        }
        if (request.method == 'POST') {
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          body['id'] = 101;
          return http.Response(jsonEncode(body), 201);
        }
        if (request.method == 'DELETE') {
          return http.Response('{}', 200);
        }
        return http.Response('{}', 404);
      });

      final BuildState state = BuildState(
        repository: ComponentRepository(client: mockClient),
        settingsService: SettingsService(),
      );

      await tester.pumpWidget(PcBuildTrackerApp(buildState: state));
      await tester.pumpAndSettle();

      // 1. Verify Error state and Retry button.
      expect(find.text('Could not load components'), findsOneWidget);
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pumpAndSettle();

      // 2. Verify loaded list item.
      expect(find.text('Intel Core i7-13700F'), findsOneWidget);

      // 3. Open Create Form, test validation, then submit valid component.
      await tester.tap(find.byKey(const Key('add_part_fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('part_submit_button')));
      await tester.pumpAndSettle();
      expect(find.text('Component name is required.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('part_name_field')),
        'RTX 4070 Ti',
      );
      await tester.enterText(
        find.byKey(const Key('part_specs_field')),
        '12GB GDDR6X GPU with DLSS 3 support',
      );
      await tester.tap(find.byKey(const Key('part_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('RTX 4070 Ti'), findsOneWidget);

      // 4. Open Detail screen and delete Intel Core i7-13700F with confirmation.
      await tester.tap(find.text('Intel Core i7-13700F'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('detail_delete_part_button')));
      await tester.pumpAndSettle();
      expect(find.text('Delete this component?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm_delete_part')));
      await tester.pumpAndSettle();
      expect(find.text('Intel Core i7-13700F'), findsNothing);

      // 5. Trigger Empty State via menu and verify empty-state UI.
      await tester.tap(find.byKey(const Key('demo_states_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Test Empty State'));
      await tester.pumpAndSettle();

      expect(find.text('No components yet'), findsOneWidget);
    },
  );
}