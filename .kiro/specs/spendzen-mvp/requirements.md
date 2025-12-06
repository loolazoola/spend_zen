# Requirements Document

## Introduction

SpendZen is a mobile application designed to combat impulse buying by introducing a mandatory cooling-off period between the moment a user discovers a product and when they can make a purchase decision. The application intercepts product URLs shared from shopping platforms, extracts metadata, locks the purchase for a configurable period (default 24 hours), and captures the user's emotional state to promote mindful spending habits. The system provides a dashboard to visualize money saved through avoided impulse purchases.

## Glossary

- **SpendZen**: The mobile application system that manages impulse purchase prevention
- **Vault**: The system component that intercepts and stores shared product URLs
- **Share Intent**: Platform-specific mechanism (Android Intent Filter, iOS Share Extension) for receiving URLs from other applications
- **Cooling Timer**: A mandatory time-lock period that prevents immediate purchase decisions
- **Locked Item**: A product URL that is stored in the system and cannot be accessed until the cooling timer expires
- **Unlocked Item**: A product URL whose cooling timer has expired and is available for user decision
- **Metadata**: Product information including title, price, and image extracted from shared URLs
- **OGP**: Open Graph Protocol, a standard for extracting structured metadata from web pages
- **Contextual Check-In**: A user prompt that captures emotional state when adding an item to the vault
- **Anti-Cart Dashboard**: A visualization interface showing items and money saved by avoiding impulse purchases

## Requirements

### Requirement 1

**User Story:** As a user, I want to share product URLs from shopping apps directly to SpendZen, so that I can intercept my impulse buying behavior without manually opening the app.

#### Acceptance Criteria

1. WHEN a user shares a URL from an external application THEN SpendZen SHALL receive the shared URL via platform-specific share mechanisms
2. WHEN SpendZen receives a shared URL THEN SpendZen SHALL activate and display the contextual check-in interface
3. WHEN the shared URL is received while SpendZen is closed THEN SpendZen SHALL launch and process the URL
4. WHEN the shared URL is received while SpendZen is running THEN SpendZen SHALL display the check-in interface without restarting
5. WHERE the platform is Android, SpendZen SHALL register intent filters for URL sharing
6. WHERE the platform is iOS, SpendZen SHALL implement share extensions for URL sharing

### Requirement 2

**User Story:** As a user, I want the app to automatically extract product information from shared URLs, so that I can see what I'm saving without manually entering details.

#### Acceptance Criteria

1. WHEN a URL is shared to SpendZen THEN SpendZen SHALL extract the product title from the URL metadata
2. WHEN a URL is shared to SpendZen THEN SpendZen SHALL extract the product price from the URL metadata
3. WHEN a URL is shared to SpendZen THEN SpendZen SHALL extract the product image from the URL metadata
4. WHEN metadata extraction fails for any field THEN SpendZen SHALL use default placeholder values
5. WHEN extracting metadata THEN SpendZen SHALL use OGP parsers rather than full HTML scraping
6. WHEN the URL does not contain price information THEN SpendZen SHALL store the price as "Unknown"

### Requirement 3

**User Story:** As a user, I want shared products to be locked for a cooling period, so that I cannot make impulsive purchase decisions immediately.

#### Acceptance Criteria

1. WHEN a user adds an item to the vault THEN SpendZen SHALL set the unlock date to 24 hours from the current time
2. WHEN an item is locked THEN SpendZen SHALL prevent the user from accessing the product URL
3. WHEN the cooling timer expires THEN SpendZen SHALL mark the item as unlocked
4. WHEN displaying a locked item THEN SpendZen SHALL show the remaining time until unlock
5. WHEN a user attempts to access a locked item THEN SpendZen SHALL display a message indicating when the item will be available
6. WHEN storing unlock dates THEN SpendZen SHALL use timestamps in milliseconds since epoch

### Requirement 4

**User Story:** As a user, I want to record how I'm feeling when I want to buy something, so that I can reflect on my emotional triggers for spending.

#### Acceptance Criteria

1. WHEN a user shares a URL to SpendZen THEN SpendZen SHALL display a contextual check-in prompt
2. WHEN displaying the check-in prompt THEN SpendZen SHALL ask "How are you feeling right now?"
3. WHEN the user provides a mood response THEN SpendZen SHALL store the mood text with the locked item
4. WHEN the user submits the check-in THEN SpendZen SHALL create the locked item with the associated mood
5. WHEN the user cancels the check-in THEN SpendZen SHALL discard the shared URL without creating an item
6. WHEN displaying the check-in prompt THEN SpendZen SHALL show the shared URL to the user

### Requirement 5

**User Story:** As a user, I want to see all my locked and unlocked items in a dashboard, so that I can track my impulse buying patterns.

#### Acceptance Criteria

1. WHEN the user opens SpendZen THEN SpendZen SHALL display a list of all locked and unlocked items
2. WHEN displaying items THEN SpendZen SHALL show the product title, image, and lock status for each item
3. WHEN displaying locked items THEN SpendZen SHALL show the remaining time until unlock
4. WHEN displaying unlocked items THEN SpendZen SHALL indicate that the item is ready for decision
5. WHEN the items list is empty THEN SpendZen SHALL display a message indicating no locked items exist
6. WHEN displaying items THEN SpendZen SHALL order them by unlock date in ascending order

### Requirement 6

**User Story:** As a user, I want to make a decision on unlocked items, so that I can either proceed with the purchase or dismiss the impulse.

#### Acceptance Criteria

1. WHEN a user taps an unlocked item THEN SpendZen SHALL remove the item from the vault
2. WHEN a user taps a locked item THEN SpendZen SHALL display the unlock time without removing the item
3. WHEN an item is removed THEN SpendZen SHALL delete it from persistent storage
4. WHEN an item is removed THEN SpendZen SHALL update the dashboard to reflect the removal
5. WHEN a user removes an unlocked item THEN SpendZen SHALL display a confirmation message

### Requirement 7

**User Story:** As a user, I want my locked items to persist across app restarts, so that I don't lose my saved items when I close the app.

#### Acceptance Criteria

1. WHEN a user adds an item THEN SpendZen SHALL store the item in a local SQLite database
2. WHEN SpendZen launches THEN SpendZen SHALL load all items from the database
3. WHEN an item is deleted THEN SpendZen SHALL remove it from the database
4. WHEN storing items THEN SpendZen SHALL persist the URL, title, price, image path, status, unlock date, and mood
5. WHEN the database does not exist THEN SpendZen SHALL create the database schema on first launch

### Requirement 8

**User Story:** As a user, I want to see visual indicators of locked vs unlocked items, so that I can quickly understand which items are still in the cooling period.

#### Acceptance Criteria

1. WHEN displaying a locked item THEN SpendZen SHALL show a lock icon
2. WHEN displaying an unlocked item THEN SpendZen SHALL show an unlock icon
3. WHEN displaying a locked item THEN SpendZen SHALL use visual styling to indicate the locked state
4. WHEN displaying an unlocked item THEN SpendZen SHALL use visual styling to indicate the unlocked state
5. WHEN displaying the remaining time THEN SpendZen SHALL format it in hours and minutes

### Requirement 9

**User Story:** As a user, I want to experience a satisfying reward animation when I decide not to buy an item, so that I get an immediate dopamine hit for making a good financial decision.

#### Acceptance Criteria

1. WHEN a user dismisses an unlocked item THEN SpendZen SHALL trigger a physics-based reward animation
2. WHEN the reward animation plays THEN SpendZen SHALL display a piggy bank smashing animation
3. WHEN the animation completes THEN SpendZen SHALL remove the item from the vault
4. WHEN the animation plays THEN SpendZen SHALL provide visual feedback that reinforces the saving behavior
5. WHEN a user dismisses an item THEN SpendZen SHALL complete the animation before updating the item list
