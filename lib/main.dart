import 'package:kass/app.dart';
import 'package:kass/controllers/library_controller.dart';
import 'package:kass/data/database/database.dart';
import 'package:kass/data/repository.dart';
import 'package:kass/data/settings_repository.dart';
import 'package:kass/services/file_scanner.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    final database = KassDatabase();
    final repository = Repository(database);
    final settingsRepository = await SettingsRepository.create();
    final fileScanner = FileScanner(
        repository: repository,
        settingsRepository: settingsRepository
    );
    final libraryController = LibraryController(
        settingsRepository: settingsRepository,
        repository: repository
    );
    runApp(App(libraryController: libraryController));
}
