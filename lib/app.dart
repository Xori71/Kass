import 'package:kass/controllers/library_controller.dart';
import 'package:kass/ui/root_shell.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatelessWidget {
    final LibraryController libraryController;

    const App({super.key, required this.libraryController}); 

    @override
    Widget build(BuildContext context) {
        return MaterialApp(
            title: 'Flutter Demo',
            theme: ThemeData(
                colorScheme: .fromSeed(seedColor: Colors.blue),
            ),
            home: RootShell(libraryController: libraryController)
        );
    }
}
