/// Application string constants for localization and maintainability
abstract class AppStrings {
  // App
  static const String appTitle = 'Щоденник музики';

  // Authentication - Login
  static const String loginTitle = 'Вхід';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Пароль';
  static const String loginButton = 'Увійти';
  static const String loginWithGoogle = 'Увійти через Google';
  static const String noAccount = 'Немає акаунту?';
  static const String signUpLink = 'Зареєструватися';
  static const String loginSuccess = 'Успішний вхід!';

  // Authentication - Registration
  static const String registrationTitle = 'Реєстрація';
  static const String confirmPasswordLabel = 'Підтвердіть пароль';
  static const String registerButton = 'Зареєструватися';
  static const String continueWithGoogle = 'Продовжити з Google';
  static const String haveAccount = 'Вже маєте акаунт?';
  static const String signInLink = 'Увійти';
  static const String registrationSuccess = 'Реєстрація успішна!';

  // Validation
  static const String emailRequired = 'Email обов\'язковий';
  static const String emailInvalidFormat = 'Невірний формат email';
  static const String passwordRequired = 'Пароль обов\'язковий';
  static const String passwordMinLength =
      'Пароль має містити мінімум 6 символів';
  static const String confirmPasswordRequired =
      'Підтвердження пароля обов\'язкове';
  static const String passwordsDoNotMatch = 'Паролі не співпадають';

  // Firebase Auth Errors
  static const String errorUserNotFound = 'Користувача не знайдено';
  static const String errorWrongPassword = 'Невірний пароль';
  static const String errorInvalidCredential = 'Невірний email або пароль';
  static const String errorEmailAlreadyInUse = 'Цей email вже зареєстрований';
  static const String errorWeakPassword = 'Пароль занадто слабкий';
  static const String errorInvalidEmail = 'Недійсний email';
  static const String errorUserDisabled = 'Цей акаунт заблокований';
  static const String errorTooManyRequests =
      'Забагато спроб. Спробуйте пізніше';
  static const String errorOperationNotAllowed = 'Реєстрація недоступна';
  static const String errorGoogleSignIn = 'Помилка входу через Google';
  static const String errorGoogleRegistration =
      'Помилка реєстрації через Google';
  static const String errorUnknown = 'Виникла помилка';

  // Home Screen
  static const String homeTitle = 'Щоденник музики';
  static const String homeButton = 'На головну';
  static const String notificationsButton = 'Сповіщення';
  static const String statsMenuItem = 'Статистика';
  static const String logoutMenuItem = 'Вийти';
  static const String defaultUser = 'Користувач';

  // Music Entries
  static const String filtersTitle = 'Фільтри';
  static const String searchPlaceholder = 'Пошук за назвою...';
  static const String entryTypeLabel = 'Тип запису:';
  static const String entryTypeAll = 'Усі';
  static const String entryTypeTrack = 'Трек';
  static const String entryTypeAlbum = 'Альбом';
  static const String entryTypeArtist = 'Виконавець';
  static const String minRatingLabel = 'Мінімальна оцінка:';
  static const String minRatingAny = 'Будь-яка';
  static const String tagsLabel = 'Теги:';
  static const String tagsPlaceholder = 'Введіть тег і натисніть Enter...';
  static const String myEntriesTitle = 'Мої записи';
  static const String addEntryButton = 'Додати новий запис';

  // Sentry Test (Debug only)
  static const String testNonFatalError = 'Test Non-Fatal Error';
  static const String testFatalCrash = 'Test Fatal Crash';
  static const String testNonFatalSuccess = '✓ Non-fatal error sent to Sentry!';
  static const String testFatalWarningTitle = '⚠️ Test Fatal Crash';
  static const String testFatalWarningMessage =
      'This will crash the app immediately!\n\n'
      'After the crash, the error will be sent to Sentry.\n\n'
      'Are you sure?';
  static const String cancel = 'Cancel';
  static const String crashNow = 'Crash Now!';

  // Private constructor to prevent instantiation
  const AppStrings._();
}
