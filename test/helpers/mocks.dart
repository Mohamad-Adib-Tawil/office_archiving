import 'package:mocktail/mocktail.dart';
import 'package:office_archiving/services/sqlite_service.dart';

class MockDatabaseService extends Mock implements DatabaseService {}

// Register fallback values for types used in verify/when calls
void registerFallbacks() {
  // No custom fallback values needed at the moment
}
