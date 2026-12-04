import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mobile_employee_self_service/redesign/helper/app_language.dart';

void main() {
  tearDown(Get.reset);

  test('the default is Bahasa Indonesia', () {
    expect(AppLanguage.fromCode(null), AppLanguage.indonesian);
    expect(AppLanguage.fromCode('xx'), AppLanguage.indonesian);
    expect(AppLanguageController().language.value, AppLanguage.indonesian);
  });

  test('a saved choice is read back', () {
    expect(AppLanguage.fromCode('en'), AppLanguage.english);
    expect(AppLanguage.fromCode('id'), AppLanguage.indonesian);
  });

  test('the header follows the choice, and is Indonesian before the app is ready', () {
    expect(AppLanguageController.headerValue, 'id');
    final c = Get.put(AppLanguageController());
    expect(AppLanguageController.headerValue, 'id');
    c.language.value = AppLanguage.english;
    expect(AppLanguageController.headerValue, 'en');
  });
}
