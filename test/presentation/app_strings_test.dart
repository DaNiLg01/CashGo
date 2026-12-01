import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/core/localization/app_strings.dart';

void main() {
  group('AppStrings translations', () {
    test('tr() returns Russian translation by default', () {
      expect(AppStrings.tr('appName'), 'Учёт расходов');
      expect(AppStrings.tr('save'), 'Сохранить');
      expect(AppStrings.tr('delete'), 'Удалить');
      expect(AppStrings.tr('cancel'), 'Отмена');
      expect(AppStrings.tr('categoriesScreen'), 'Категории');
      expect(AppStrings.tr('statsScreen'), 'Статистика');
    });

    test('tr() returns key when translation missing', () {
      expect(AppStrings.tr('nonExistentKey'), 'nonExistentKey');
    });

    test('translateCategory() translates standard categories', () {
      expect(AppStrings.translateCategory('Еда'), 'Еда');
      expect(AppStrings.translateCategory('Транспорт'), 'Транспорт');
      expect(AppStrings.translateCategory('Продукты'), 'Продукты');
    });

    test('translateCategory() returns original for non-standard', () {
      expect(AppStrings.translateCategory('My category'), 'My category');
    });

    test('getCurrencySymbol() returns ruble by default', () {
      expect(AppStrings.getCurrencySymbol(), '₽');
    });
  });
}
