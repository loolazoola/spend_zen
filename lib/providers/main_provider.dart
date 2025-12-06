import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/metadata_service.dart';
import '../services/sharing_service.dart';
import 'package:ogp_data_extract/ogp_data_extract.dart';

class MainProvider with ChangeNotifier {
  DatabaseService _dbService;
  MetadataService _metaService;
  SharingService _sharingService;

  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> get items => _items;

  String? get pendingUrl => _sharingService.sharedUrlNotifier.value;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  MainProvider({
    DatabaseService? dbService,
    MetadataService? metaService,
    SharingService? sharingService,
  }) : _dbService = dbService ?? DatabaseService(),
       _metaService = metaService ?? MetadataService(),
       _sharingService = sharingService ?? SharingService() {
    _init();
  }

  void _init() async {
    _isLoading = true;
    notifyListeners();
    await _loadItems();
    _sharingService.initialize();
    _sharingService.sharedUrlNotifier.addListener(_onSharedUrlReceived);
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sharingService.sharedUrlNotifier.removeListener(_onSharedUrlReceived);
    _sharingService.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    _items = await _dbService.getItems();
    notifyListeners();
  }

  void _onSharedUrlReceived() {
    final url = _sharingService.sharedUrlNotifier.value;
    if (url != null) {
      // Trigger UI to show add dialog (handled via a global key or callback usually,
      // but for simplicity we might expose this state to the View)
      // For now, we'll just print it. The View should listen to this provider and react.
      notifyListeners();
    }
  }

  // Called when user confirms adding an item
  Future<void> addItem(String url, String mood) async {
    _isLoading = true;
    notifyListeners();

    OgpData? metadata = await _metaService.fetchMetadata(url);

    // Default lock time: 24 hours from now
    int unlockDate = DateTime.now()
        .add(const Duration(hours: 24))
        .millisecondsSinceEpoch;

    await _dbService.addItem({
      'url': url,
      'title': metadata?.title ?? 'Unknown Item',
      'price':
          'Unknown', // OGP doesn't always have price, might need regex later
      'image_path': metadata?.image ?? '',
      'status': 0, // 0 = Locked
      'unlock_date': unlockDate,
      'mood': mood,
    });

    await _loadItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteItem(int id) async {
    await _dbService.deleteItem(id);
    await _loadItems();
  }

  // Clear the shared URL after processing
  void clearSharedUrl() {
    _sharingService.sharedUrlNotifier.value = null;
  }
}
