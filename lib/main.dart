import 'package:flutter/material.dart';
import 'core/theme/theme_service.dart';
import 'core/utils/settings_service.dart';
import 'core/theme/app_colors.dart';
import 'core/di/service_locator.dart';
import 'main_shell.dart';

final ValueNotifier<Locale> appLocaleNotifier = ValueNotifier(const Locale('ru'));
final ValueNotifier<String> appCurrencyNotifier = ValueNotifier('RUB');

void main() async {
  // 1. Инициализация Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // 2. НАСТРОЙКА DEPENDENCY INJECTION
  await setupServiceLocator();

  // 3. Загрузка пользовательских настроек
  final isDark = await ThemeService.isDarkTheme();
  final locale = await SettingsService.getLocale();
  final currency = await SettingsService.getCurrency();

  appLocaleNotifier.value = locale;
  appCurrencyNotifier.value = currency;

  // 4. Запуск приложения
  runApp(ExpenseApp(isDarkTheme: isDark));
}

class ExpenseApp extends StatefulWidget {
  final bool? isDarkTheme;
  const ExpenseApp({super.key, required this.isDarkTheme});

  @override
  State<ExpenseApp> createState() => _ExpenseAppState();
}

class _ExpenseAppState extends State<ExpenseApp> {
  late bool? _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDarkTheme;
  }

  void toggleTheme(bool? isDark) {
    setState(() {
      _isDark = isDark;
    });
    ThemeService.setDarkTheme(isDark);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appCurrencyNotifier,
      builder: (context, currency, child) {
        return AnimatedTheme(
          data: _getTheme(),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          child: MaterialApp(
            title: 'Учёт расходов',
            debugShowCheckedModeBanner: false,
            theme: _getTheme(),
            home: MainShell(onThemeChanged: toggleTheme),
          ),
        );
      },
    );
  }

  ThemeData _getTheme() {
    if (_isDark == null) {
      final platformBrightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      return platformBrightness == Brightness.dark ? _darkTheme : _lightTheme;
    }
    return _isDark! ? _darkTheme : _lightTheme;
  }

  ThemeData get _darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.textLight,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textLight,
      onSurfaceVariant: AppColors.textSecondaryDark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundDark,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.textLight),
      foregroundColor: AppColors.textLight,
      titleTextStyle: TextStyle(color: AppColors.textLight, fontSize: 24, fontWeight: FontWeight.bold),
    ),
    cardTheme: const CardThemeData(color: AppColors.surfaceDark, elevation: 0),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textLight,
    ),
  );

  ThemeData get _lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.textLight,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.textDark,
      onSurfaceVariant: AppColors.textSecondaryLight,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surfaceLight,
      elevation: 1,
      iconTheme: IconThemeData(color: Colors.black87),
      foregroundColor: Colors.black87,
      titleTextStyle: TextStyle(color: Colors.black87, fontSize: 24, fontWeight: FontWeight.bold),
    ),
    cardTheme: const CardThemeData(color: AppColors.surfaceLight, elevation: 0),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textLight,
    ),
  );
}