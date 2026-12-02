import 'package:go_router/go_router.dart';
import 'package:ledgerly/core/widgets/dropdown/app_dropdown_preview.dart';
import 'package:ledgerly/core/widgets/inputs/app_text_field_preview.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return const AppDropdownPreview();
        },
      ),
    ],
  );
}
