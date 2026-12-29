import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'features/map/views/optimized_map_view.dart';
import 'features/map/viewmodels/map_viewmodel.dart';
import 'features/map/tourism/viewmodels/tourism_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlmeriaRutaApp());
}

class AlmeriaRutaApp extends StatelessWidget {
  const AlmeriaRutaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MapViewModel()),
        ChangeNotifierProvider(create: (_) => TourismViewModel()..load()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        home: const OptimizedMapView(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}