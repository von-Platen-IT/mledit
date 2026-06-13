# Flutter Development Rules

## Project Structure
- Follow feature-first or clean architecture organization
- Separate UI (widgets/pages), business logic (providers/blocs), and data (repositories/models)
- Use packages for shared utilities and common widgets
- Keep assets organized in dedicated directories (assets/images, assets/fonts, etc.)

## Dart Coding Standards
- Follow the official Dart style guide (effective_dart)
- Use PascalCase for classes, camelCase for variables/functions
- Prefer final for local variables that won't be reassigned
- Use const constructors where possible for better performance
- Run `dart format` before committing code
- Use meaningful variable and function names

## Widget Design
- Prefer composition over inheritance
- Keep widget trees shallow by extracting reusable widgets
- Use StatelessWidget when possible, StatefulWidget only when needed
- Avoid business logic in widgets — use state management
- Use keys appropriately for list items

## State Management
- Use a consistent state management solution (Riverpod, BLoC, or Provider)
- Keep state as local as possible
- Avoid deeply nested state dependencies
- Use immutable state objects

## Database / Local Storage
- Use sqflite or drift for structured local data
- Use SharedPreferences for simple key-value storage
- Use Hive for fast NoSQL local storage
- Define data models with JSON serialization (json_serializable or freezed)

## API / Networking
- Use dio or http package for network requests
- Implement proper error handling for network calls
- Use interceptors for common request/response processing
- Cache API responses where appropriate

## Testing
- Write unit tests for business logic and data layer
- Write widget tests for UI components
- Use integration tests for full user flows
- Mock external dependencies in unit and widget tests

## Performance
- Use const widgets where possible
- Implement lazy loading for lists (ListView.builder)
- Avoid unnecessary rebuilds (use selectors, Consumer)
- Profile the app regularly with Flutter DevTools
