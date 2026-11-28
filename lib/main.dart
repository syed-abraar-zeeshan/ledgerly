import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledgerly/app/app.dart';
import 'package:ledgerly/app/cubit/theme/theme_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    BlocProvider(create: (context) => ThemeCubit(), child: const LedgerlyApp()),
  );
}
