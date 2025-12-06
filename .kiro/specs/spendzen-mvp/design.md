# Design Document

## Overview

SpendZen is a Flutter mobile application that implements an impulse purchase prevention system through URL interception, metadata extraction, time-locked storage, and behavioral reinforcement. The system architecture follows a clean separation of concerns with a Provider-based state management pattern, service layer for business logic, and SQLite for persistence. The application leverages platform-specific share mechanisms (Android Intent Filters, iOS Share Extensions) to intercept shopping URLs, extracts product metadata using Open Graph Protocol parsers, enforces a 24-hour cooling period, and provides physics-based reward animations to reinforce positive saving behavior.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Presentation Layer                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   HomePage   │  │ CheckInDialog│  │RewardAnimation│      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                      State Management Layer                  │
│                    ┌──────────────────┐                      │
│                    │  MainProvider    │                      │
│                    └──────────────────┘                      │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                        Service Layer                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │SharingService│  │MetadataService│  │DatabaseService│     │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                      Platform/Storage Layer                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │Share Intents │  │  HTTP Client │  │    SQLite    │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

### Design Patterns

1. **Provider Pattern**: State management using Flutter Provider for reactive UI updates
2. **Service Layer Pattern**: Business logic encapsulated in dedicated service classes
3. **Singleton Pattern**: DatabaseService uses singleton to ensure single database connection
4. **Repository Pattern**: DatabaseService acts as a repository for item persistence
5. **Observer Pattern**: ValueNotifier for sharing service to notify UI of incoming URLs

## Components and Interfaces

### 1. MainProvider

**Responsibility**: Central state management for the application, coordinating between services and UI.

**Interface**:

```dart
class MainProvider with ChangeNotifier {
  List<Map<String, dynamic>> get items;
  String? get pendingUrl;
  bool get isLoading;

  Future<void> addItem(String url, String mood);
  Future<void> deleteItem(int id);
  void clearSharedUrl();
}
```

**Dependencies**: DatabaseService, MetadataService, SharingService

### 2. SharingService

**Responsibility**: Handle platform-specific share intents and notify the application of incoming URLs.

**Interface**:

```dart
class SharingService {
  ValueNotifier<String?> sharedUrlNotifier;

  void initialize();
  void dispose();
}
```

**Implementation Details**:

- Uses `receive_sharing_intent` package for cross-platform support
- Listens to both stream (app in memory) and initial intent (app closed)
- Exposes shared URL via ValueNotifier for reactive updates

### 3. MetadataService

**Responsibility**: Extract product metadata from URLs using Open Graph Protocol.

**Interface**:

```dart
class MetadataService {
  Future<OgpData?> fetchMetadata(String url);
}
```

**Implementation Details**:

- Uses `ogp_data_extract` package for OGP parsing
- Returns null on failure, allowing graceful degradation
- Extracts title, image, and attempts price extraction

### 4. DatabaseService

**Responsibility**: Persist and retrieve locked items using SQLite.

**Interface**:

```dart
class DatabaseService {
  Future<Database> get database;
  Future<int> addItem(Map<String, dynamic> item);
  Future<List<Map<String, dynamic>>> getItems();
  Future<int> deleteItem(int id);
  Future<int> unlockItem(int id);
}
```

**Implementation Details**:

- Singleton pattern for single database instance
- Schema: items(id, url, title, price, image_path, status, unlock_date, mood)
- Uses `sqflite` package for SQLite operations

### 5. RewardAnimationWidget

**Responsibility**: Display physics-based reward animation when user dismisses an item.

**Interface**:

```dart
class RewardAnimationWidget extends StatefulWidget {
  final VoidCallback onComplete;

  @override
  State<RewardAnimationWidget> createState() => _RewardAnimationWidgetState;
}
```

**Implementation Details**:

- Uses Flutter's AnimationController for timing
- Implements physics-based animation using AnimationController with spring simulation
- Displays piggy bank smashing animation with particle effects
- Calls onComplete callback when animation finishes

## Data Models

### LockedItem

Represents a product URL that has been intercepted and locked.

```dart
class LockedItem {
  final int id;
  final String url;
  final String title;
  final String price;
  final String imagePath;
  final int status;          // 0 = Locked, 1 = Unlocked
  final int unlockDate;      // Milliseconds since epoch
  final String mood;

  bool get isLocked => DateTime.now().isBefore(
    DateTime.fromMillisecondsSinceEpoch(unlockDate)
  );

  Duration get timeRemaining => DateTime.fromMillisecondsSinceEpoch(unlockDate)
    .difference(DateTime.now());
}
```

**Storage**: SQLite table with corresponding schema

**Validation**:

- URL must be non-empty string
- unlockDate must be in the future when created
- status must be 0 or 1

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

### Property 1: Share intent reception and UI activation

_For any_ valid URL shared from an external application, SpendZen should receive the URL through the SharingService and activate the contextual check-in interface.

**Validates: Requirements 1.1, 1.2, 4.1**

### Property 2: Metadata extraction completeness

_For any_ URL shared to SpendZen, the system should extract all available metadata fields (title, price, image) and use default placeholder values for any fields that fail extraction.

**Validates: Requirements 2.1, 2.2, 2.3, 2.4**

### Property 3: Lock duration enforcement

_For any_ newly created locked item, the unlock date should be exactly 24 hours (86400000 milliseconds) from the creation time, stored as milliseconds since epoch.

**Validates: Requirements 3.1, 3.6**

### Property 4: Item persistence round-trip

_For any_ locked item added to the database with all fields (URL, title, price, image path, status, unlock date, mood), retrieving all items should include that item with identical field values.

**Validates: Requirements 7.1, 7.2, 7.4, 4.3**

### Property 5: Lock status determination

_For any_ item with an unlock date, the isLocked property should return true if and only if the current time is before the unlock date.

**Validates: Requirements 3.2, 3.3**

### Property 6: Locked item access prevention

_For any_ locked item, attempting to access it should display the unlock time message and not open the product URL or remove the item.

**Validates: Requirements 3.2, 3.5, 6.2**

### Property 7: Item deletion consistency

_For any_ item in the database, after calling deleteItem with that item's id, subsequent calls to getItems should not include that item, and the UI should update to reflect the removal.

**Validates: Requirements 6.3, 6.4, 7.3**

### Property 8: Items ordering

_For any_ list of items retrieved from the database, the items should be ordered by unlock_date in ascending order.

**Validates: Requirements 5.6**

### Property 9: Time remaining display

_For any_ locked item displayed in the UI, the remaining time should be formatted in hours and minutes and match the calculated difference between the unlock date and current time.

**Validates: Requirements 3.4, 5.3, 8.5**

### Property 10: Lock status icon display

_For any_ item displayed in the UI, locked items should show a lock icon and unlocked items should show an unlock icon.

**Validates: Requirements 8.1, 8.2**

### Property 11: Check-in cancellation

_For any_ shared URL, if the user cancels the check-in prompt, no item should be created in the database.

**Validates: Requirements 4.5**

### Property 12: URL display in check-in

_For any_ shared URL, the check-in prompt should display the URL to the user.

**Validates: Requirements 4.6**

### Property 13: All items display on launch

_For any_ set of items in the database, when SpendZen launches, all items should be displayed in the UI with their title, image, and lock status.

**Validates: Requirements 5.1, 5.2**

### Property 14: Unlocked item removal

_For any_ unlocked item, when the user taps it, the item should be removed from the vault and a confirmation message should be displayed.

**Validates: Requirements 6.1, 6.5**

### Property 15: Reward animation sequence

_For any_ unlocked item dismissal, the reward animation should be triggered, complete fully, then remove the item from the vault and update the UI.

**Validates: Requirements 9.1, 9.3, 9.5**

## Error Handling

### Network Errors

- **Scenario**: Metadata extraction fails due to network issues
- **Handling**: MetadataService returns null, MainProvider uses default values ("Unknown Item", empty image)
- **User Experience**: Item is still created with placeholder data

### Invalid URLs

- **Scenario**: Shared URL is malformed or not a product page
- **Handling**: OGP extraction fails gracefully, returns null
- **User Experience**: Item created with URL as title

### Database Errors

- **Scenario**: SQLite operations fail (disk full, corruption)
- **Handling**: Exceptions propagated to MainProvider, caught and logged
- **User Experience**: Error message displayed, operation retried or skipped

### Share Intent Errors

- **Scenario**: Platform fails to deliver share intent
- **Handling**: SharingService logs error, continues listening
- **User Experience**: User can manually add items via FAB

### Animation Errors

- **Scenario**: Animation controller fails to initialize
- **Handling**: Skip animation, immediately call onComplete callback
- **User Experience**: Item removed without animation

## Testing Strategy

### Unit Testing

Unit tests will verify specific examples and edge cases:

1. **MetadataService Tests**

   - Test successful OGP extraction with valid URL
   - Test null return on network failure
   - Test null return on invalid URL

2. **DatabaseService Tests**

   - Test database initialization creates correct schema
   - Test addItem returns valid ID
   - Test getItems returns empty list on empty database
   - Test deleteItem with non-existent ID returns 0

3. **LockedItem Model Tests**

   - Test isLocked returns true for future unlock dates
   - Test isLocked returns false for past unlock dates
   - Test timeRemaining calculation accuracy

4. **SharingService Tests**
   - Test ValueNotifier updates on share intent
   - Test disposal cleans up subscriptions

### Property-Based Testing

Property-based tests will verify universal properties across all inputs using the `test` package with custom generators. Each test will run a minimum of 100 iterations.

**Testing Framework**: Dart's built-in `test` package with custom property-based testing utilities

**Property Test Implementation**:

1. **Property 1: Share intent reception and UI activation**

   - Generator: Random valid URLs
   - Test: Simulate share intent, verify pendingUrl is set and check-in UI activates
   - **Feature: spendzen-mvp, Property 1: Share intent reception and UI activation**

2. **Property 2: Metadata extraction completeness**

   - Generator: Mix of valid URLs, invalid URLs, malformed strings
   - Test: Call fetchMetadata, verify all fields extracted or defaults used, no exceptions
   - **Feature: spendzen-mvp, Property 2: Metadata extraction completeness**

3. **Property 3: Lock duration enforcement**

   - Generator: Random timestamps
   - Test: Create item, verify unlock date is exactly 24 hours later in milliseconds
   - **Feature: spendzen-mvp, Property 3: Lock duration enforcement**

4. **Property 4: Item persistence round-trip**

   - Generator: Random LockedItem data with all fields
   - Test: Add item, retrieve all items, verify all fields match exactly
   - **Feature: spendzen-mvp, Property 4: Item persistence round-trip**

5. **Property 5: Lock status determination**

   - Generator: Random unlock dates (past and future)
   - Test: Create item, verify isLocked matches time comparison
   - **Feature: spendzen-mvp, Property 5: Lock status determination**

6. **Property 6: Locked item access prevention**

   - Generator: Random locked items
   - Test: Attempt access, verify message shown and item not removed
   - **Feature: spendzen-mvp, Property 6: Locked item access prevention**

7. **Property 7: Item deletion consistency**

   - Generator: Random item IDs
   - Test: Add item, delete item, verify not in getItems and UI updated
   - **Feature: spendzen-mvp, Property 7: Item deletion consistency**

8. **Property 8: Items ordering**

   - Generator: Random lists of items with different unlock dates
   - Test: Add items, retrieve all, verify sorted by unlock_date ascending
   - **Feature: spendzen-mvp, Property 8: Items ordering**

9. **Property 9: Time remaining display**

   - Generator: Random locked items with various unlock dates
   - Test: Display item, verify time format and accuracy
   - **Feature: spendzen-mvp, Property 9: Time remaining display**

10. **Property 10: Lock status icon display**

    - Generator: Random mix of locked and unlocked items
    - Test: Display items, verify correct icons shown
    - **Feature: spendzen-mvp, Property 10: Lock status icon display**

11. **Property 11: Check-in cancellation**

    - Generator: Random URLs
    - Test: Show check-in, cancel, verify no item created
    - **Feature: spendzen-mvp, Property 11: Check-in cancellation**

12. **Property 12: URL display in check-in**

    - Generator: Random URLs
    - Test: Show check-in, verify URL displayed
    - **Feature: spendzen-mvp, Property 12: URL display in check-in**

13. **Property 13: All items display on launch**

    - Generator: Random sets of items
    - Test: Add items, restart app, verify all displayed with correct data
    - **Feature: spendzen-mvp, Property 13: All items display on launch**

14. **Property 14: Unlocked item removal**

    - Generator: Random unlocked items
    - Test: Tap item, verify removed and confirmation shown
    - **Feature: spendzen-mvp, Property 14: Unlocked item removal**

15. **Property 15: Reward animation sequence**

    - Generator: Random unlocked items
    - Test: Dismiss item, verify animation plays then item removed
    - **Feature: spendzen-mvp, Property 15: Reward animation sequence**

### Integration Testing

Integration tests will verify end-to-end flows:

1. **Share to Lock Flow**: Share URL → Check-in dialog → Item created → Appears in list
2. **Unlock Flow**: Create item with short timer → Wait for unlock → Verify unlocked state
3. **Delete Flow**: Create item → Unlock → Delete → Verify removed from list and database
4. **Reward Animation Flow**: Create item → Unlock → Trigger delete → Verify animation plays → Verify item removed

### Widget Testing

Widget tests will verify UI behavior:

1. **HomePage**: Empty state, loading state, items list rendering
2. **CheckInDialog**: Input validation, cancel behavior, submit behavior
3. **RewardAnimationWidget**: Animation plays, callback invoked
4. **Item Cards**: Lock/unlock icon display, time remaining formatting

## Platform-Specific Considerations

### Android

**Share Intent Configuration**:

- Manifest configuration for intent filters
- Handle both text/plain and text/uri-list MIME types
- Support both ACTION_SEND and ACTION_VIEW intents

**Permissions**: None required for basic functionality

### iOS

**Share Extension Configuration**:

- Info.plist configuration for share extension
- NSExtensionActivationRule for URL types
- App Groups for data sharing between extension and main app

**Permissions**: None required for basic functionality

## UI/UX Design

### Visual Style

SpendZen adopts a soft, calming aesthetic inspired by mindful design principles to reduce anxiety around spending decisions and create a peaceful user experience.

### Color Scheme

- **Primary Palette**: Soft pastels for a calming, non-judgmental feel
  - Lavender (#E8D5F2) - Main background, gentle and soothing
  - Mint Green (#D4F1E8) - Success states, unlocked items
  - Soft Yellow (#FFF4D6) - Highlights, savings celebrations
  - Pale Blue (#D6E8F5) - Locked items, cooling period indicator
  - Warm Peach (#FFE5D9) - Accent for mood tracking
- **Text Colors**:
  - Primary text: Dark charcoal (#2D3436) for readability
  - Secondary text: Soft gray (#636E72) for metadata
- **State Indicators**:
  - Locked: Pale blue with subtle lock icon
  - Unlocked: Mint green with gentle unlock icon
  - No harsh reds or aggressive colors

### Typography

- **Headings**: Rounded sans-serif (e.g., Poppins, Quicksand) for friendly feel
- **Body**: Clean, readable sans-serif (e.g., Inter, SF Pro)
- **Sizes**: Generous spacing, comfortable reading sizes
- **Weight**: Mix of medium and semibold for hierarchy without harshness

### Layout & Spacing

- **Rounded Corners**: 16-24px border radius on all cards and containers
- **Generous Padding**: 20-24px internal padding for breathing room
- **Soft Shadows**: Subtle elevation (2-4dp) with soft, diffused shadows
- **White Space**: Ample spacing between elements to reduce visual clutter

### Component Design

**Item Cards**:

- Soft rounded rectangles with gentle shadows
- Product image with rounded corners (12px)
- Gradient overlays for locked/unlocked states
- Smooth transitions between states
- Pill-shaped time remaining indicator

**Check-In Dialog**:

- Centered modal with soft backdrop blur
- Rounded corners (24px)
- Gentle entrance animation (scale + fade)
- Mood input with rounded text field
- Soft, friendly button styles

**Empty State**:

- Playful illustration (piggy bank or zen garden theme)
- Encouraging, positive messaging
- Soft pastel background

### Animations

- **Reward Animation**:
  - Duration: 1.5 seconds
  - Physics: Spring simulation with medium damping
  - Visual: Piggy bank icon scales up, rotates, and explodes into coin particles
  - Particles: 10-15 coins scatter with gravity effect
  - Confetti-like celebration with pastel colors
  - Smooth, satisfying motion curves
  - Sound: Optional gentle coin clink sound effect
- **Micro-interactions**:
  - Gentle scale on button press (0.95x)
  - Smooth fade transitions between states
  - Subtle bounce on item unlock
  - Soft ripple effects on taps

### Iconography

- Rounded, friendly icon style
- Consistent stroke width (2px)
- Soft, approachable shapes
- Lock/unlock icons with gentle curves

### Accessibility

- WCAG AA compliant color contrast (4.5:1 minimum)
- Semantic labels for screen readers
- Sufficient touch target sizes (48x48dp minimum)
- Haptic feedback on item interactions
- Animation can be skipped for reduced motion preferences
- Support for dynamic type sizing

## Performance Considerations

1. **Database Queries**: Index on unlock_date for efficient sorting
2. **Image Loading**: Use cached_network_image for product images
3. **Metadata Fetching**: Timeout after 10 seconds to prevent hanging
4. **Animation Performance**: Use RepaintBoundary to isolate animation repaints
5. **Memory Management**: Dispose controllers and subscriptions properly

## Security Considerations

1. **URL Validation**: Sanitize URLs before storage to prevent injection
2. **Database**: SQLite injection prevention through parameterized queries
3. **Network Requests**: HTTPS only for metadata fetching
4. **Data Privacy**: All data stored locally, no cloud sync in MVP

## Future Enhancements (Out of Scope for MVP)

1. Customizable lock durations
2. Price tracking and savings calculations
3. Mood analytics and insights
4. Notification when items unlock
5. Category-based organization
6. Export data functionality
7. Cloud backup and sync
