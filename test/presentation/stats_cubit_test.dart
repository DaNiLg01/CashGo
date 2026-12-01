import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/di/service_locator.dart';
import 'package:expense_tracker/features/categories/data/category_service.dart';
import 'package:expense_tracker/features/expenses/data/services/storage_service.dart';
import 'package:expense_tracker/features/stats/presentation/bloc/stats_cubit.dart';
import 'package:expense_tracker/features/stats/presentation/bloc/stats_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() async {
    // ✅ In-memory база
    db = AppDatabase.forTesting(NativeDatabase.memory());
    CategoryService.init(db);
    StorageService.init(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('StatsCubit', () {
    late StatsCubit cubit;

    setUp(() {
      cubit = StatsCubit();
    });

    tearDown(() async {
      await cubit.close();
    });

    test('начальное состояние — StatsInitial', () {
      expect(cubit.state, isA<StatsInitial>());
    });

    test('loadStats эмитит StatsLoaded', () async {
      await cubit.loadStats();

      expect(cubit.state, isA<StatsLoaded>(), reason: cubit.state.toString());
      final state = cubit.state as StatsLoaded;
      expect(state.period, StatsPeriod.week);
    });

    test('changePeriod(month) меняет период', () async {
      await cubit.changePeriod(StatsPeriod.month);

      expect(cubit.state, isA<StatsLoaded>(), reason: cubit.state.toString());
      final state = cubit.state as StatsLoaded;
      expect(state.period, StatsPeriod.month);
    });

    test('changePeriod(week) возвращает период неделя', () async {
      await cubit.changePeriod(StatsPeriod.month);
      await cubit.changePeriod(StatsPeriod.week);

      final state = cubit.state as StatsLoaded;
      expect(state.period, StatsPeriod.week);
    });

    test('totalAmount — неотрицательное число', () async {
      await cubit.loadStats();

      final state = cubit.state as StatsLoaded;
      expect(state.totalAmount, greaterThanOrEqualTo(0));
    });

    test('StatsPeriod.label возвращает правильные строки', () {
      expect(StatsPeriod.week.label, 'Неделя');
      expect(StatsPeriod.month.label, 'Месяц');
      expect(StatsPeriod.custom.label, 'Произвольный');
    });
  });
}