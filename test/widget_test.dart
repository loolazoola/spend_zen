import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:impulse_guard/main.dart';
import 'package:impulse_guard/providers/main_provider.dart';
import 'package:impulse_guard/services/database_service.dart';
import 'package:impulse_guard/services/metadata_service.dart';
import 'package:impulse_guard/services/sharing_service.dart';
import 'package:ogp_data_extract/ogp_data_extract.dart';

// Mocks
class MockDatabaseService implements DatabaseService {
  @override
  Future<List<Map<String, dynamic>>> getItems() async {
    return [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockMetadataService implements MetadataService {
  @override
  Future<OgpData?> fetchMetadata(String url) async {
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockSharingService implements SharingService {
  @override
  final ValueNotifier<String?> sharedUrlNotifier = ValueNotifier<String?>(null);

  @override
  void initialize() {
    // Do nothing for mock
  }

  @override
  void dispose() {
    sharedUrlNotifier.dispose();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('App starts with empty state', (WidgetTester tester) async {
    // Create mocks
    final mockDb = MockDatabaseService();
    final mockMeta = MockMetadataService();
    final mockSharing = MockSharingService();

    // Init Provider with mocks
    final mainProvider = MainProvider(
      dbService: mockDb,
      metaService: mockMeta,
      sharingService: mockSharing,
    );

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MainProvider>.value(value: mainProvider),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );

    // Verify initial state
    expect(find.text('SpendZen'), findsOneWidget);
    expect(find.text("No locked items. You are saving money!"), findsOneWidget);
    expect(find.byIcon(Icons.savings_outlined), findsOneWidget);
  });
}
