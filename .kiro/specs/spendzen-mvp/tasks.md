# Implementation Plan

- [x] 1. Set up project structure and dependencies

  - Verify all required packages are in pubspec.yaml (sqflite, receive_sharing_intent, ogp_data_extract, provider, intl)
  - Create directory structure for models, services, providers, and widgets
  - Set up testing framework with test package
  - _Requirements: All_

- [ ] 2. Implement core data models

  - [ ] 2.1 Create LockedItem model class

    - Define all fields (id, url, title, price, imagePath, status, unlockDate, mood)
    - Implement isLocked getter
    - Implement timeRemaining getter
    - Add factory constructor for database deserialization
    - _Requirements: 7.4_

  - [ ] 2.2 Write property test for LockedItem
    - **Property 5: Lock status determination**
    - **Validates: Requirements 3.2, 3.3**

- [ ] 3. Implement DatabaseService

  - [ ] 3.1 Create DatabaseService singleton

    - Implement database initialization with schema creation
    - Create items table with all required fields
    - Implement addItem method
    - Implement getItems method with ordering by unlock_date
    - Implement deleteItem method
    - Implement unlockItem method
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 5.6_

  - [ ] 3.2 Write property test for item persistence

    - **Property 4: Item persistence round-trip**
    - **Validates: Requirements 7.1, 7.2, 7.4, 4.3**

  - [ ] 3.3 Write property test for items ordering

    - **Property 8: Items ordering**
    - **Validates: Requirements 5.6**

  - [ ] 3.4 Write property test for item deletion

    - **Property 7: Item deletion consistency**
    - **Validates: Requirements 6.3, 6.4, 7.3**

  - [ ] 3.5 Write unit tests for DatabaseService
    - Test database initialization creates correct schema
    - Test addItem returns valid ID
    - Test getItems returns empty list on empty database
    - Test deleteItem with non-existent ID returns 0
    - _Requirements: 7.5_

- [ ] 4. Implement MetadataService

  - [ ] 4.1 Create MetadataService class

    - Implement fetchMetadata method using ogp_data_extract
    - Add error handling to return null on failure
    - Add timeout for network requests (10 seconds)
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.6_

  - [ ] 4.2 Write property test for metadata extraction

    - **Property 2: Metadata extraction completeness**
    - **Validates: Requirements 2.1, 2.2, 2.3, 2.4**

  - [ ] 4.3 Write unit tests for MetadataService
    - Test successful OGP extraction with valid URL
    - Test null return on network failure
    - Test null return on invalid URL
    - _Requirements: 2.4_

- [ ] 5. Implement SharingService

  - [ ] 5.1 Create SharingService class

    - Implement ValueNotifier for shared URL
    - Set up receive_sharing_intent listeners for stream (app in memory)
    - Set up receive_sharing_intent listeners for initial intent (app closed)
    - Implement initialize method
    - Implement dispose method
    - _Requirements: 1.1, 1.2, 1.3, 1.4_

  - [ ] 5.2 Write property test for share intent reception

    - **Property 1: Share intent reception and UI activation**
    - **Validates: Requirements 1.1, 1.2, 4.1**

  - [ ] 5.3 Write unit tests for SharingService
    - Test ValueNotifier updates on share intent
    - Test disposal cleans up subscriptions
    - _Requirements: 1.1_

- [ ] 6. Implement MainProvider

  - [ ] 6.1 Create MainProvider with ChangeNotifier

    - Inject DatabaseService, MetadataService, SharingService dependencies
    - Implement items list state
    - Implement pendingUrl getter
    - Implement isLoading state
    - Implement \_init method to load items and set up listeners
    - Implement \_loadItems method
    - Implement \_onSharedUrlReceived callback
    - Implement dispose method
    - _Requirements: 5.1, 7.2_

  - [ ] 6.2 Implement addItem method

    - Accept url and mood parameters
    - Fetch metadata using MetadataService
    - Calculate unlock date (24 hours from now)
    - Create item with all fields and default values
    - Store item in database
    - Reload items list
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 3.1, 4.3, 4.4, 7.1_

  - [ ] 6.3 Write property test for lock duration

    - **Property 3: Lock duration enforcement**
    - **Validates: Requirements 3.1, 3.6**

  - [ ] 6.4 Implement deleteItem method

    - Delete item from database
    - Reload items list
    - _Requirements: 6.3, 6.4, 7.3_

  - [ ] 6.5 Implement clearSharedUrl method

    - Set sharedUrlNotifier value to null
    - _Requirements: 4.5_

  - [ ] 6.6 Write property test for check-in cancellation
    - **Property 11: Check-in cancellation**
    - **Validates: Requirements 4.5**

- [ ] 7. Implement app theme and styling

  - [ ] 7.1 Create custom theme configuration

    - Define color palette constants (lavender, mint green, soft yellow, pale blue, warm peach)
    - Set up ThemeData with custom colors
    - Configure rounded corner defaults (16-24px border radius)
    - Set up text theme with Poppins/Quicksand for headings
    - Configure soft shadow elevations
    - _Requirements: All UI requirements_

  - [ ] 7.2 Create reusable styled components
    - Create SoftCard widget with rounded corners and gentle shadows
    - Create PillButton widget with rounded style
    - Create RoundedTextField widget for mood input
    - Create custom color extension methods
    - _Requirements: 4.1, 5.1, 5.2_

- [ ] 8. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [ ] 9. Implement CheckInDialog widget

  - [ ] 9.1 Create CheckInDialog stateful widget

    - Display shared URL to user with soft gray text
    - Show "How are you feeling right now?" prompt
    - Create RoundedTextField for mood input with hint text
    - Implement soft Cancel button with gentle styling
    - Implement "Lock It Away" PillButton with warm peach accent
    - Make dialog non-dismissible (barrierDismissible: false)
    - Apply 24px rounded corners to dialog
    - Add soft backdrop blur effect
    - Implement gentle entrance animation (scale + fade)
    - _Requirements: 4.1, 4.2, 4.3, 4.5, 4.6_

  - [ ] 9.2 Write property test for URL display

    - **Property 12: URL display in check-in**
    - **Validates: Requirements 4.6**

  - [ ] 9.3 Write widget tests for CheckInDialog
    - Test input validation
    - Test cancel behavior
    - Test submit behavior
    - _Requirements: 4.2, 4.5_

- [ ] 10. Implement RewardAnimationWidget

  - [ ] 10.1 Create RewardAnimationWidget stateful widget

    - Accept onComplete callback parameter
    - Set up AnimationController with 1.5 second duration
    - Implement spring simulation for physics-based animation
    - Create piggy bank icon with scale and rotation animations
    - Create particle effect with 10-15 pastel-colored coin particles
    - Implement gravity effect for particles
    - Add confetti-like celebration with soft colors
    - Use smooth, satisfying motion curves
    - Call onComplete callback when animation finishes
    - Handle animation errors by calling onComplete immediately
    - _Requirements: 9.1, 9.2, 9.3, 9.5_

  - [ ] 10.2 Write property test for animation sequence

    - **Property 15: Reward animation sequence**
    - **Validates: Requirements 9.1, 9.3, 9.5**

  - [ ] 10.3 Write widget tests for RewardAnimationWidget
    - Test animation plays
    - Test callback invoked
    - _Requirements: 9.3_

- [ ] 11. Implement HomePage widget

  - [ ] 11.1 Create HomePage stateful widget with styling

    - Set up Provider consumer for MainProvider
    - Apply lavender gradient background
    - Implement initState to listen for pendingUrl changes
    - Show CheckInDialog when pendingUrl is not null
    - Display loading indicator with soft colors when isLoading is true
    - Display empty state with playful piggy bank illustration and encouraging message
    - Use soft pastel background for empty state
    - _Requirements: 5.1, 5.5_

  - [ ] 11.2 Implement styled items list view

    - Create ListView.builder with generous spacing
    - Wrap each item in SoftCard with rounded corners and gentle shadows
    - Display product image with 12px rounded corners
    - Apply gradient overlays based on locked/unlocked state (pale blue/mint green)
    - Show soft lock icon for locked items
    - Show gentle unlock icon for unlocked items
    - Display remaining time in pill-shaped indicator with "Xh Ym" format
    - Display "Ready to decide!" for unlocked items with mint green accent
    - Use smooth transitions between states
    - Order items by unlock date (handled by database)
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.6, 8.1, 8.2, 8.5_

  - [ ] 11.3 Write property test for all items display

    - **Property 13: All items display on launch**
    - **Validates: Requirements 5.1, 5.2**

  - [ ] 11.4 Write property test for time remaining display

    - **Property 9: Time remaining display**
    - **Validates: Requirements 3.4, 5.3, 8.5**

  - [ ] 11.5 Write property test for lock status icons

    - **Property 10: Lock status icon display**
    - **Validates: Requirements 8.1, 8.2**

  - [ ] 11.6 Implement item tap behavior for locked items

    - Add gentle scale animation on tap (0.95x)
    - Show soft SnackBar with unlock time when locked item is tapped
    - Format unlock time using DateFormat
    - Do not remove item or open URL
    - Add haptic feedback
    - _Requirements: 3.5, 6.2_

  - [ ] 11.7 Write property test for locked item access

    - **Property 6: Locked item access prevention**
    - **Validates: Requirements 3.2, 3.5, 6.2**

  - [ ] 11.8 Implement item tap behavior for unlocked items

    - Add gentle scale animation on tap (0.95x)
    - Show RewardAnimationWidget when unlocked item is tapped
    - Call deleteItem in onComplete callback
    - Show soft confirmation SnackBar with encouraging message after deletion
    - Add haptic feedback
    - _Requirements: 6.1, 6.5, 9.1, 9.3, 9.5_

  - [ ] 11.9 Write property test for unlocked item removal

    - **Property 14: Unlocked item removal**
    - **Validates: Requirements 6.1, 6.5**

  - [ ] 11.10 Add styled FloatingActionButton for manual testing

    - Create rounded FAB with soft shadow
    - Use warm peach accent color
    - Show CheckInDialog with example URL when pressed
    - _Requirements: None (debug feature)_

  - [ ] 11.11 Write widget tests for HomePage
    - Test empty state rendering
    - Test loading state rendering
    - Test items list rendering
    - Test lock/unlock icon display
    - Test time remaining formatting
    - _Requirements: 5.1, 5.5, 8.1, 8.2, 8.5_

- [ ] 12. Configure platform-specific share intents

  - [ ] 12.1 Configure Android share intent

    - Update AndroidManifest.xml with intent filters for text/plain
    - Add intent filters for ACTION_SEND
    - Test share from browser and shopping apps
    - _Requirements: 1.1, 1.5_

  - [ ] 12.2 Configure iOS share extension
    - Update Info.plist with NSExtensionActivationRule
    - Configure share extension for URL types
    - Set up App Groups if needed
    - Test share from Safari and shopping apps
    - _Requirements: 1.1, 1.6_

- [ ] 13. Final checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [ ] 14. End-to-end testing and polish

  - [ ] 14.1 Test complete share-to-lock flow

    - Share URL from external app
    - Verify check-in dialog appears
    - Enter mood and lock item
    - Verify item appears in list with correct data
    - _Requirements: 1.1, 1.2, 4.1, 4.3, 5.1_

  - [ ] 14.2 Test unlock and delete flow

    - Create item with short timer (for testing)
    - Wait for unlock
    - Tap unlocked item
    - Verify reward animation plays
    - Verify item is removed
    - Verify confirmation message shown
    - _Requirements: 3.3, 6.1, 6.5, 9.1, 9.3_

  - [ ] 14.3 Test app lifecycle scenarios

    - Share URL while app is closed, verify app launches
    - Share URL while app is running, verify dialog shows
    - Close and reopen app, verify items persist
    - _Requirements: 1.3, 1.4, 7.2_

  - [ ] 14.4 Polish UI and animations
    - Verify pastel color scheme (lavender, mint green, soft yellow, pale blue, warm peach)
    - Test all rounded corners (16-24px) and soft shadows
    - Test reward animation smoothness with pastel-colored particles
    - Verify image loading with error handling and 12px rounded corners
    - Test empty state illustration and encouraging messaging
    - Verify all micro-interactions (scale on tap, smooth transitions, subtle bounce)
    - Test haptic feedback on all interactions
    - Verify WCAG AA color contrast compliance (4.5:1 minimum)
    - Test backdrop blur on dialog
    - Verify gentle entrance animations
    - _Requirements: 5.5, 9.2_
