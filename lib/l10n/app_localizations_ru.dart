// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class SRu extends S {
  SRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Tonkatsu Box';

  @override
  String get navMain => 'Главная';

  @override
  String get navCollections => 'Коллекции';

  @override
  String get navWishlist => 'Желаемое';

  @override
  String get navSettings => 'Настройки';

  @override
  String get navReleases => 'Релизы';

  @override
  String get releasesEmpty => 'Нет отслеживаемых сериалов';

  @override
  String get releasesEmptyHint =>
      'Нажмите колокольчик на сериале или аниме, чтобы отслеживать новые серии.';

  @override
  String get releasesTrackShow => 'Отслеживать релизы';

  @override
  String get releasesUntrackShow => 'Не отслеживать';

  @override
  String get releasesViewDay => 'День';

  @override
  String get releasesViewWeek => 'Неделя';

  @override
  String get releasesViewMonth => 'Месяц';

  @override
  String get releasesTabCalendar => 'Календарь';

  @override
  String get releasesTabAll => 'Все релизы';

  @override
  String get releasesToday => 'Сегодня';

  @override
  String get refresh => 'Обновить';

  @override
  String get releasesNoEpisodes => 'Серий нет';

  @override
  String releasesEpisode(int season, int episode) {
    return 'Сезон $season · серия $episode';
  }

  @override
  String get calendarAdd => 'Добавить в календарь';

  @override
  String get calendarRemove => 'Убрать из календаря';

  @override
  String get date => 'Дата';

  @override
  String get calendarRepeat => 'Повтор';

  @override
  String get recurrenceOnce => 'Один раз';

  @override
  String get recurrenceWeekly => 'Еженедельно';

  @override
  String get recurrenceMonthly => 'Ежемесячно';

  @override
  String get statusNotStarted => 'Не начато';

  @override
  String get statusPlaying => 'Играю';

  @override
  String get statusWatching => 'Смотрю';

  @override
  String get statusListening => 'Слушаю';

  @override
  String get statusReading => 'Читаю';

  @override
  String get statusInProgress => 'В процессе';

  @override
  String get statusCompleted => 'Завершено';

  @override
  String get statusDropped => 'Брошено';

  @override
  String get statusPlanned => 'Запланировано';

  @override
  String get statusReplay => 'Повтор';

  @override
  String get statusIgnored => 'Игнор';

  @override
  String statusFilterSelected(int count) {
    return 'Статусы: $count';
  }

  @override
  String get rewatchCountEdit => 'Повторы';

  @override
  String get rewatchCountHint => 'Пусто = не отслеживается';

  @override
  String get statusReplaying => 'Перепрохожу';

  @override
  String get statusRewatching => 'Пересматриваю';

  @override
  String get statusRereading => 'Перечитываю';

  @override
  String get statusRelistening => 'Переслушиваю';

  @override
  String get all => 'Все';

  @override
  String get mediaTypeGame => 'Игра';

  @override
  String get mediaTypeMovie => 'Фильм';

  @override
  String get mediaTypeTvShow => 'Сериал';

  @override
  String get mediaTypeAnimation => 'Анимация';

  @override
  String get mediaTypeVisualNovel => 'Визуальная новелла';

  @override
  String get mediaTypeManga => 'Манга';

  @override
  String get mediaTypeAnime => 'Аниме';

  @override
  String get mediaTypeBook => 'Книга';

  @override
  String get mediaTypeAudio => 'Аудио';

  @override
  String get mediaTypeCustom => 'Своё';

  @override
  String get sortManualDisplay => 'Вручную';

  @override
  String get sortManualDesc => 'Свой порядок';

  @override
  String get sortDateDisplay => 'Дата добавления';

  @override
  String get sortDateDesc => 'Сначала новые';

  @override
  String get status => 'Статус';

  @override
  String get movieStatusReleased => 'Вышел';

  @override
  String get movieStatusCompleted => 'Завершён';

  @override
  String get movieStatusPostProduction => 'Съёмки / постпродакшн';

  @override
  String get movieStatusPreProduction => 'Препродакшн';

  @override
  String get movieStatusAnnounced => 'Анонсирован';

  @override
  String get sortStatusDesc => 'Сначала активные';

  @override
  String get name => 'Название';

  @override
  String get sortNameShort => 'А-Я';

  @override
  String get rating => 'Оценка';

  @override
  String get sortRatingDesc => 'Сначала лучшие';

  @override
  String get sortFavoriteDesc => 'Сначала избранные';

  @override
  String get sortExternalRatingDisplay => 'Внешний рейтинг';

  @override
  String get sortExternalRatingShort => 'IGDB/TMDB';

  @override
  String get sortLastActivityDisplay => 'Последняя активность';

  @override
  String get sortLastActivityShort => 'Активность';

  @override
  String get sortLastActivityDesc => 'Сначала недавние';

  @override
  String get sortStartDateDisplay => 'Дата начала';

  @override
  String get sortStartDateShort => 'Начато';

  @override
  String get sortCompletionDateDisplay => 'Дата завершения';

  @override
  String get sortCompletionDateShort => 'Завершено';

  @override
  String get sortReleaseDateDisplay => 'Дата выхода';

  @override
  String get sortReleaseDateShort => 'Выход';

  @override
  String get sortDateOldest => 'Сначала старые';

  @override
  String get sortStatusFinished => 'Сначала завершённые';

  @override
  String get sortRatingLowest => 'Сначала худшие';

  @override
  String get sortFavoriteLast => 'Избранные последними';

  @override
  String get searchSortRelevanceShort => 'Рел';

  @override
  String get searchSortRatingShort => 'Оценка';

  @override
  String get searchSortRatingDisplay => 'Рейтинг';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'ОК';

  @override
  String get restore => 'Восстановить';

  @override
  String get create => 'Создать';

  @override
  String get save => 'Сохранить';

  @override
  String get add => 'Добавить';

  @override
  String get delete => 'Удалить';

  @override
  String get rename => 'Переименовать';

  @override
  String get retry => 'Повторить';

  @override
  String get edit => 'Редактировать';

  @override
  String get done => 'Готово';

  @override
  String get clear => 'Очистить';

  @override
  String get reset => 'Сбросить';

  @override
  String get search => 'Поиск';

  @override
  String get open => 'Открыть';

  @override
  String get remove => 'Убрать';

  @override
  String get moveToTop => 'В начало списка';

  @override
  String get moveToBottom => 'В конец списка';

  @override
  String get favorite => 'Избранное';

  @override
  String get randomPick => 'Случайное';

  @override
  String get randomPickEmpty => 'Не из чего выбирать';

  @override
  String get newYearGreeting => 'С Новым годом!';

  @override
  String get addToFavorites => 'В избранное';

  @override
  String get removeFromFavorites => 'Убрать из избранного';

  @override
  String bulkSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count',
      many: 'Выбрано $count',
      few: 'Выбрано $count',
      one: 'Выбран 1',
    );
    return '$_temp0';
  }

  @override
  String get bulkClearSelection => 'Снять выделение';

  @override
  String get selectAll => 'Выделить всё';

  @override
  String get bulkMove => 'Переместить выделенные в коллекцию';

  @override
  String get bulkCopy => 'Скопировать выделенные в коллекцию';

  @override
  String get bulkChangeStatus => 'Изменить статус';

  @override
  String bulkRemoveConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементов',
      many: '$count элементов',
      few: '$count элемента',
      one: '1 элемент',
    );
    return 'Удалить $_temp0 из коллекции?';
  }

  @override
  String bulkResult(int done, int skipped) {
    return 'Выполнено: $done • Дубликаты: $skipped';
  }

  @override
  String bulkRemoved(int count) {
    return 'Удалено: $count';
  }

  @override
  String bulkStatusUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементов',
      many: '$count элементов',
      few: '$count элементов',
      one: '1 элемента',
    );
    return 'Статус обновлён для $_temp0';
  }

  @override
  String get bulkAddTags => 'Добавить теги';

  @override
  String get bulkRemoveTags => 'Удалить теги';

  @override
  String bulkAddTagsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементам',
      few: '$count элементам',
      one: '1 элементу',
    );
    return 'Добавить теги к $_temp0';
  }

  @override
  String bulkRemoveTagsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементов',
      few: '$count элементов',
      one: '1 элемента',
    );
    return 'Удалить теги у $_temp0';
  }

  @override
  String bulkTagsAdded(int count) {
    return 'Добавлено тегов: $count';
  }

  @override
  String bulkTagsRemoved(int count) {
    return 'Удалено тегов: $count';
  }

  @override
  String get bulkTagsUnchanged => 'Нечего менять';

  @override
  String get bulkExportPngTitle => 'Экспорт в PNG';

  @override
  String get columnsCount => 'Колонок';

  @override
  String bulkExportPngItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементов',
      many: '$count элементов',
      few: '$count элемента',
      one: '1 элемент',
    );
    return '$_temp0';
  }

  @override
  String bulkExportPngItemsCountPreview(int total, int preview) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total элементов',
      many: '$total элементов',
      few: '$total элемента',
      one: '1 элемент',
    );
    return '$_temp0 (в превью $preview)';
  }

  @override
  String bulkExportPngPreparing(int done, int total) {
    return 'Подготовка обложек: $done / $total';
  }

  @override
  String get bulkExportPngSave => 'Сохранить PNG';

  @override
  String get imageSaved => 'Изображение сохранено';

  @override
  String get bulkExportPngFailed => 'Не удалось сохранить изображение';

  @override
  String get back => 'Назад';

  @override
  String get next => 'Далее';

  @override
  String get skip => 'Пропустить';

  @override
  String get update => 'Обновить';

  @override
  String get test => 'Тест';

  @override
  String get close => 'Закрыть';

  @override
  String get keep => 'Оставить';

  @override
  String get change => 'Изменить';

  @override
  String get settingsProfile => 'Автор коллекций';

  @override
  String get settingsProfileSubtitle => 'Имя автора для ваших коллекций';

  @override
  String get settingsAuthorName => 'Имя автора';

  @override
  String get settingsCredentialsSubtitle =>
      'Ключи API: IGDB, SteamGridDB, TMDB';

  @override
  String get settingsCacheSubtitle => 'Офлайн-режим и хранение обложек';

  @override
  String get settingsDatabaseSubtitle => 'Экспорт, импорт, сброс';

  @override
  String get settingsTraktImportSubtitle =>
      'История просмотров, оценки, вишлист';

  @override
  String get settingsKinoriumImport => 'Импорт Kinorium';

  @override
  String get settingsKinoriumImportSubtitle =>
      'Фильмы и сериалы из CSV-выгрузки';

  @override
  String get settingsDebug => 'Отладка';

  @override
  String get settingsDebugSubtitle => 'Инструменты разработчика';

  @override
  String get settingsDebugSubtitleNoKey => 'Сначала укажите ключ SteamGridDB';

  @override
  String get settingsHelp => 'Справка';

  @override
  String get settingsWelcomeGuide => 'Вводный тур';

  @override
  String get settingsWelcomeGuideSubtitle => 'Знакомство с Tonkatsu Box';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get settingsVersion => 'Версия';

  @override
  String get settingsCreditsLicenses => 'Благодарности и лицензии';

  @override
  String get settingsChangelog => 'Что нового';

  @override
  String get settingsChangelogEmpty => 'Нет заметок о выпуске';

  @override
  String get settingsCreditsLicensesSubtitle =>
      'TMDB, IGDB, SteamGridDB, open-source лицензии';

  @override
  String get settingsError => 'Ошибка';

  @override
  String get settingsAppLanguage => 'Язык приложения';

  @override
  String get settingsConnections => 'Подключения';

  @override
  String get settingsApiKeys => 'API ключи';

  @override
  String get credentialsServerTokenLabel => 'Токен доступа к серверу';

  @override
  String get credentialsServerTokenHint =>
      'Нужен только если сервер запущен с TONKATSU_AUTH=token. Сохранение перезапускает приложение.';

  @override
  String get credentialsServerTokenSaved => 'Токен сервера сохранён';

  @override
  String get serverTokenTitle => 'Токен доступа к серверу';

  @override
  String get serverTokenBody =>
      'Этот сервер требует токен доступа. Он печатается в логе сервера в виде ссылки для входа при каждом запуске и хранится в файле auth_token в папке данных.';

  @override
  String get serverTokenFieldLabel => 'Токен';

  @override
  String get serverTokenConnect => 'Подключиться';

  @override
  String get serverTokenRejected => 'Сервер отклонил этот токен';

  @override
  String get credentialsServerManagedTitle => 'Ключи хранятся на сервере';

  @override
  String get credentialsServerManagedBody =>
      'Всё, что введено ниже, сохраняется на селфхост-сервере, а не в браузере — именно оттуда уходят запросы к API. Можно также загрузить их из файла конфига, выгруженного на десктопе.';

  @override
  String get credentialsUploadFromConfig => 'Загрузить ключи из файла конфига';

  @override
  String get credentialsUploadNoKeys => 'В этом файле нет API-ключей';

  @override
  String credentialsUploadDone(int count) {
    return 'На сервере сохранено ключей: $count';
  }

  @override
  String settingsApiKeysValue(int active, int total) {
    return '$active/$total';
  }

  @override
  String get settingsAppearance => 'Оформление';

  @override
  String get settingsAppearanceSubtitle => 'Язык, отображение и контент';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsThemeSubtitle => 'Цветовая тема приложения';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsThemeSakura => 'Сакура';

  @override
  String get settingsThemePs1 => 'PS1 Ретро';

  @override
  String get settingsThemeEva => 'Eva Лазурь';

  @override
  String get settingsSkin => 'Стиль';

  @override
  String get settingsSkinSubtitle => 'Стекло или классический вид';

  @override
  String get settingsSkinGlass => 'Стекло';

  @override
  String get settingsSkinClassic => 'Классика';

  @override
  String get settingsCardLook => 'Вид карточек';

  @override
  String get settingsCardLookSubtitle => 'Как выглядят постеры в сетках';

  @override
  String get settingsCardLookClassic => 'Классика';

  @override
  String get settingsCardLookCurved => 'Изогнутое стекло';

  @override
  String get settingsCardLookSlab => 'Плитка';

  @override
  String get settingsCardLookJewel => 'Бокс';

  @override
  String get settingsCardLookCinema => 'Кино';

  @override
  String get settingsCardLookShelf => 'Полка';

  @override
  String get settingsCardLookTilt => 'Наклон';

  @override
  String get settingsCardLookKino => 'Шторка';

  @override
  String get settingsCardLookMinimal => 'Минимализм';

  @override
  String get settingsCardLookRibbon => 'Лента';

  @override
  String get settingsProxy => 'Прокси';

  @override
  String get settingsProxySubtitle =>
      'Направляет трафик приложения через локальный HTTP-прокси';

  @override
  String get settingsProxyHint =>
      'Укажите локальный HTTP-порт, который открывает ваш VPN (смешанный порт Clash обычно 7890). Адреса вашей локальной сети всегда подключаются напрямую.';

  @override
  String get settingsProxyEnabled => 'Включить прокси';

  @override
  String get settingsProxyHost => 'Хост';

  @override
  String get settingsProxyPort => 'Порт';

  @override
  String get settingsProxyInvalid =>
      'Введите имя хоста или IP-адрес и порт от 1 до 65535';

  @override
  String get settingsWallpaper => 'Обои';

  @override
  String get settingsWallpaperSubtitle => 'Картинка под стеклянной рамкой';

  @override
  String get settingsWallpaperDefault => 'По умолчанию';

  @override
  String get settingsWallpaperCustom => 'Своя картинка';

  @override
  String get settingsWallpaperChoose => 'Выбрать картинку…';

  @override
  String get settingsWallpaperReset => 'Сбросить';

  @override
  String get settingsWallpaperError => 'Не удалось сохранить обои';

  @override
  String get settingsAppLanguageSubtitle => 'Язык интерфейса';

  @override
  String get settingsContentLanguageSubtitle =>
      'Пока только для TMDB (фильмы и сериалы)';

  @override
  String get settingsDataSources => 'Источники данных';

  @override
  String get settingsDataSourcesSubtitle => 'IGDB, TMDB, SteamGridDB';

  @override
  String get settingsApiKeysSubtitle => 'Настройка подключений к базам данных';

  @override
  String get settingsStorage => 'Хранилище';

  @override
  String get settingsStorageSubtitle => 'Кэш изображений и база данных';

  @override
  String get settingsBackup => 'Резервное копирование';

  @override
  String get settingsBackupSubtitle => 'Полный бэкап и восстановление данных';

  @override
  String get settingsBackupAll => 'Создать бэкап';

  @override
  String get settingsBackupAllSubtitle => 'Все коллекции, вишлист и настройки';

  @override
  String get settingsRestoreBackup => 'Восстановить из бэкапа';

  @override
  String get settingsRestoreBackupSubtitle => 'Импорт архива бэкапа';

  @override
  String backupSuccess(int collections, int items) {
    return 'Бэкап сохранён: $collections коллекций, $items тайтлов';
  }

  @override
  String get restoreConfirmTitle => 'Восстановить бэкап?';

  @override
  String restoreConfirmBody(int collections, int items, int wishlist) {
    return '$collections коллекций, $items тайтлов, $wishlist записей вишлиста';
  }

  @override
  String get restoreConfirmHint => 'Существующие коллекции не будут затронуты';

  @override
  String get restoreSettings => 'Восстановить настройки';

  @override
  String get restoreWishlist => 'Восстановить вишлист';

  @override
  String restoreSuccess(int collections, int items) {
    return 'Восстановлено $collections коллекций, $items тайтлов';
  }

  @override
  String get restoreInvalidArchive => 'Некорректный архив бэкапа';

  @override
  String get restoreProgressTitle => 'Восстановление из бэкапа';

  @override
  String get restoreProgressWarning =>
      'Не закрывайте приложение. На больших бэкапах операция может занять несколько минут.';

  @override
  String get restoreStageReading => 'Читаем архив…';

  @override
  String restoreStageCollections(int current, int total) {
    return 'Восстанавливаем коллекции… ($current/$total)';
  }

  @override
  String get restoreStageWishlist => 'Восстанавливаем вишлист…';

  @override
  String get restoreStageSettings => 'Восстанавливаем настройки…';

  @override
  String get restoreStageFinalizing => 'Завершаем…';

  @override
  String get settingsImport => 'Импорт';

  @override
  String get settingsImportSubtitle => 'Импорт коллекций из внешних сервисов';

  @override
  String get settingsContentLanguage => 'Язык контента';

  @override
  String get settingsData => 'Данные';

  @override
  String settingsCacheValue(String size) {
    return '$size';
  }

  @override
  String get credentialsTitle => 'Учётные данные';

  @override
  String get credentialsWelcome => 'Добро пожаловать в Tonkatsu Box!';

  @override
  String get credentialsWelcomeHint =>
      'Для начала работы настройте учётные данные IGDB API. Получите Client ID и Client Secret в Twitch Developer Console.';

  @override
  String get credentialsCopyTwitchUrl => 'Копировать ссылку на Twitch Console';

  @override
  String credentialsUrlCopied(String url) {
    return 'URL скопирован: $url';
  }

  @override
  String get credentialsIgdbSection => 'Учётные данные IGDB API';

  @override
  String get credentialsClientId => 'Client ID';

  @override
  String get credentialsClientIdHint => 'Введите ваш Twitch Client ID';

  @override
  String get credentialsClientSecret => 'Client Secret';

  @override
  String get credentialsClientSecretHint => 'Введите ваш Twitch Client Secret';

  @override
  String get credentialsConnectionStatus => 'Статус подключения';

  @override
  String get credentialsPlatformsSynced => 'Платформы синхронизированы';

  @override
  String get credentialsPlatformsAvailable => 'Доступно платформ';

  @override
  String get credentialsLastSync => 'Последняя синхронизация';

  @override
  String get credentialsVerifyConnection => 'Проверить подключение';

  @override
  String get credentialsRefreshPlatforms => 'Обновить платформы';

  @override
  String get credentialsSteamGridDbSection => 'SteamGridDB API';

  @override
  String get credentialsApiKey => 'Ключ API';

  @override
  String get credentialsUsingBuiltInKey => 'Используется встроенный ключ';

  @override
  String get credentialsEnterSteamGridDbKey =>
      'Введите ваш ключ SteamGridDB API';

  @override
  String get credentialsTmdbSection => 'TMDB API (фильмы и сериалы)';

  @override
  String get credentialsTvdbSection => 'TheTVDB API (фильмы и сериалы)';

  @override
  String get credentialsEnterTmdbKey => 'Введите ваш ключ TMDB API (v3)';

  @override
  String get credentialsEnterTvdbKey => 'Введите ваш ключ TheTVDB API (v4)';

  @override
  String get credentialsComicVineSection => 'ComicVine API (комиксы)';

  @override
  String get credentialsEnterComicVineKey => 'Введите ваш ключ ComicVine API';

  @override
  String get credentialsGoogleBooksSection => 'Google Books API (книги)';

  @override
  String get credentialsEnterGoogleBooksKey =>
      'Введите ключ Google Books API (необязательно)';

  @override
  String get credentialsHardcoverSection => 'Hardcover API (книги)';

  @override
  String get credentialsEnterHardcoverKey => 'Введите токен Hardcover API';

  @override
  String get credentialsOwnKeyHint =>
      'Для лучших лимитов рекомендуем использовать свой ключ API.';

  @override
  String get credentialsConnected => 'Подключено';

  @override
  String get credentialsConnectionError => 'Ошибка подключения';

  @override
  String get credentialsChecking => 'Проверка...';

  @override
  String get credentialsNotConnected => 'Не подключено';

  @override
  String get credentialsEnterBoth => 'Введите и Client ID, и Client Secret';

  @override
  String get credentialsConnectedSynced =>
      'Подключено, платформы синхронизированы!';

  @override
  String get credentialsConnectedSyncFailed =>
      'Подключено, но синхронизация платформ не удалась';

  @override
  String get credentialsPlatformsSyncedOk =>
      'Платформы успешно синхронизированы!';

  @override
  String get credentialsDownloadingLogos => 'Загрузка логотипов платформ...';

  @override
  String credentialsDownloadedLogos(int count) {
    return 'Загружено логотипов: $count';
  }

  @override
  String get credentialsFailedDownloadLogos => 'Не удалось загрузить логотипы';

  @override
  String get credentialsApiKeySaved => 'Ключ API сохранён';

  @override
  String get credentialsNoApiKey => 'Нет ключа API';

  @override
  String get credentialsResetToBuiltIn => 'Сбросить на встроенный ключ';

  @override
  String get credentialsSteamGridDbKeyValid =>
      'Ключ SteamGridDB API действителен';

  @override
  String get credentialsSteamGridDbKeyInvalid =>
      'Ключ SteamGridDB API недействителен';

  @override
  String get credentialsTmdbKeyValid => 'Ключ TMDB API действителен';

  @override
  String get credentialsTmdbKeyInvalid => 'Ключ TMDB API недействителен';

  @override
  String get credentialsTvdbKeyValid => 'Ключ TheTVDB API действителен';

  @override
  String get credentialsTvdbKeyInvalid => 'Ключ TheTVDB API недействителен';

  @override
  String get credentialsComicVineKeyValid => 'Ключ ComicVine API действителен';

  @override
  String get credentialsComicVineKeyInvalid =>
      'Ключ ComicVine API недействителен';

  @override
  String get credentialsGoogleBooksKeyValid =>
      'Ключ Google Books API действителен';

  @override
  String get credentialsGoogleBooksKeyInvalid =>
      'Ключ Google Books API недействителен';

  @override
  String get credentialsHardcoverKeyValid => 'Токен Hardcover API действителен';

  @override
  String get credentialsHardcoverKeyInvalid =>
      'Токен Hardcover API недействителен или истёк';

  @override
  String get credentialsEnterSteamGridDbKeyError =>
      'Введите ключ SteamGridDB API';

  @override
  String get credentialsEnterTmdbKeyError => 'Введите ключ TMDB API';

  @override
  String get credentialsTmdbKeySaved => 'Ключ TMDB API сохранён';

  @override
  String timeAgo(int value, String unit) {
    return '$value $unit назад';
  }

  @override
  String timeUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дней',
      few: 'дня',
      one: 'день',
    );
    return '$_temp0';
  }

  @override
  String timeUnitHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'часов',
      few: 'часа',
      one: 'час',
    );
    return '$_temp0';
  }

  @override
  String timeUnitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'минут',
      few: 'минуты',
      one: 'минуту',
    );
    return '$_temp0';
  }

  @override
  String get timeJustNow => 'Только что';

  @override
  String get cacheTitle => 'Кэш';

  @override
  String get cacheImageCache => 'Кэш изображений';

  @override
  String get cacheOfflineMode => 'Офлайн-режим';

  @override
  String get cacheOfflineModeSubtitle =>
      'Сохранять изображения локально для офлайн-доступа';

  @override
  String get cacheCacheFolder => 'Папка кэша';

  @override
  String get cacheSelectFolder => 'Выбрать папку';

  @override
  String get cacheCacheSize => 'Размер кэша';

  @override
  String get cacheClearCache => 'Удалить неиспользуемые';

  @override
  String get cacheClearCacheTitle => 'Удалить неиспользуемые картинки?';

  @override
  String get cacheClearCacheMessage =>
      'Удалит загруженные обложки для медиа, которых больше нет ни в одной коллекции. Ваши собственные обложки и картинки досок не трогаются.';

  @override
  String get cacheFolderUpdated => 'Папка кэша обновлена';

  @override
  String cacheOrphansRemoved(int count) {
    return 'Удалено неиспользуемых картинок: $count';
  }

  @override
  String get cacheSelectFolderDialog => 'Выберите папку для кэша изображений';

  @override
  String cacheCacheStats(int count, String size) {
    return '$count файлов, $size';
  }

  @override
  String get databaseTitle => 'База данных';

  @override
  String get databaseConfiguration => 'Конфигурация';

  @override
  String get databaseConfigSubtitle =>
      'Экспорт или импорт ваших ключей API и настроек.';

  @override
  String get databaseExportConfig => 'Экспорт конфигурации';

  @override
  String get databaseImportConfig => 'Импорт конфигурации';

  @override
  String get databaseDangerZone => 'Опасная зона';

  @override
  String get databaseDangerZoneMessage =>
      'Удаляет все коллекции, игры, фильмы, сериалы и данные доски. Настройки и ключи API сохранятся.';

  @override
  String get databaseResetDatabase => 'Сбросить базу данных';

  @override
  String get databaseResetTitle => 'Сбросить базу данных?';

  @override
  String get databaseResetMessage =>
      'Это навсегда удалит все ваши коллекции, игры, фильмы, сериалы, прогресс просмотра и данные доски.\n\nВаши ключи API и настройки сохранятся.\n\nЭто действие нельзя отменить.';

  @override
  String databaseConfigExported(String path) {
    return 'Конфигурация экспортирована в $path';
  }

  @override
  String get databaseConfigImported => 'Конфигурация успешно импортирована';

  @override
  String get databaseReset => 'База данных сброшена';

  @override
  String get storageLocationTitle => 'Расположение данных';

  @override
  String get storageLocationSubtitle =>
      'Папка, где хранятся база данных и профили. Не выбирайте папку, которую облако синхронизирует на лету (OneDrive, Syncthing): база может повредиться посреди записи. Для переноса между устройствами используйте экспорт.';

  @override
  String get storageLocationDangerWarning =>
      'Внимание: смена папки данных может привести к их потере. Вы делаете это на свой страх и риск.';

  @override
  String get storageLocationFolder => 'Папка данных';

  @override
  String get storageLocationFallbackWarning =>
      'Выбранная папка недоступна, используется стандартная';

  @override
  String get storageLocationChange => 'Выбрать папку';

  @override
  String get storageLocationReset => 'Сбросить на стандартную';

  @override
  String get storageLocationSelectDialog => 'Выберите папку для данных';

  @override
  String storageLocationNotWritable(String path) {
    return 'Нет прав на запись: $path';
  }

  @override
  String get storageLocationPermissionTitle => 'Нужен доступ к файлам';

  @override
  String get storageLocationPermissionMessage =>
      'Для своей папки Android требует разрешение «Доступ ко всем файлам». В открывшемся списке найдите Tonkatsu Box, включите доступ, затем вернитесь и выберите папку ещё раз.';

  @override
  String get storageLocationLegacyPermissionMessage =>
      'Для своей папки нужно разрешение «Память». Включите его в настройках приложения, затем вернитесь и выберите папку ещё раз.';

  @override
  String get storageLocationOpenSettings => 'Открыть настройки';

  @override
  String get storageLocationDbTooNew =>
      'База данных в этой папке создана более новой версией приложения. Сначала обновите приложение на этом устройстве.';

  @override
  String get storageLocationDbCorrupted =>
      'База данных в этой папке повреждена или скопирована не до конца. Если её ещё копирует программа синхронизации, попробуйте позже.';

  @override
  String get storageLocationUseExistingTitle => 'Найдены существующие данные';

  @override
  String get storageLocationUseExistingMessage =>
      'В выбранной папке уже есть база данных. После перезапуска приложение переключится на эти данные.';

  @override
  String get storageLocationUseExistingConfirm => 'Использовать';

  @override
  String get storageLocationCopyTitle => 'Скопировать текущие данные?';

  @override
  String get storageLocationCopyMessage =>
      'Выбранная папка пуста. Коллекции будут скопированы туда; сохранённые картинки загрузятся заново по мере надобности. Данные в старой папке останутся на месте.';

  @override
  String get copy => 'Копировать';

  @override
  String get storageLocationCopyImages => 'Перенести и кэш картинок';

  @override
  String get storageLocationCopyImagesHint =>
      'Hero-баннеры и сохранённые обложки — больше по размеру, зато новая папка работает офлайн без перекачки';

  @override
  String get storageLocationCopyError =>
      'Не удалось скопировать данные в выбранную папку';

  @override
  String get storageLocationResetTitle => 'Сбросить папку данных?';

  @override
  String get storageLocationResetMessage =>
      'После перезапуска приложение вернётся к стандартной папке данных. Данные в вашей папке останутся на месте.';

  @override
  String get storageLocationRestartTitle => 'Нужен перезапуск';

  @override
  String get storageLocationRestartMessage =>
      'Новая папка данных начнёт использоваться после перезапуска. Перезапустить сейчас?';

  @override
  String get storageLocationRestartNow => 'Перезапустить';

  @override
  String get storageLocationRestartLater =>
      'Изменение вступит в силу после перезапуска';

  @override
  String get backupRestoreTile => 'Восстановить предыдущую базу';

  @override
  String get backupNone => 'Копии пока нет';

  @override
  String get backupRestoreConfirmTitle => 'Восстановить предыдущую базу?';

  @override
  String backupRestoreConfirmMessage(String date) {
    return 'Текущие данные будут заменены резервной копией от $date. Заменённые данные сами станут копией, так что повторное восстановление отменит это действие.';
  }

  @override
  String get backupRestored => 'База данных восстановлена';

  @override
  String get backupRestoreError => 'Не удалось восстановить копию';

  @override
  String get backupRestartMessage =>
      'Восстановленные данные начнут использоваться после перезапуска. Перезапустить сейчас?';

  @override
  String get lanSyncTitle => 'Синхронизация по сети';

  @override
  String get lanSyncOpenTile => 'Устройства поблизости';

  @override
  String get lanSyncTileSubtitle =>
      'Прямая передача данных между устройствами в одной Wi-Fi сети';

  @override
  String lanSyncVisibleAs(String name) {
    return 'Это устройство видно в сети как $name';
  }

  @override
  String get lanSyncNoDevices =>
      'Устройства не найдены. Откройте этот экран на обоих устройствах в одной Wi-Fi сети. Изоляция точки доступа и VPN мешают обнаружению.';

  @override
  String get lanSyncPull => 'Нажмите, чтобы забрать его данные';

  @override
  String get lanSyncReceiveTitle => 'Заменить данные?';

  @override
  String lanSyncReceiveMessage(
    String device,
    String date,
    int collections,
    int items,
  ) {
    return 'Данные с $device, $date: коллекций $collections, элементов $items.\n\nТекущие данные будут ЗАМЕНЕНЫ. Резервная копия останется рядом с базой данных.';
  }

  @override
  String get lanSyncReplace => 'Заменить';

  @override
  String lanSyncWaiting(String name) {
    return 'Подтвердите запрос на $name...';
  }

  @override
  String get lanSyncIncomingTitle => 'Запрос данных';

  @override
  String lanSyncIncomingMessage(String name) {
    return '$name хочет забрать копию ваших данных. Разрешить?';
  }

  @override
  String get lanSyncAllow => 'Разрешить';

  @override
  String get lanSyncDenied => 'На другом устройстве отклонили запрос';

  @override
  String get lanSyncManifestError => 'Устройство не ответило';

  @override
  String get lanSyncStartError =>
      'Не удалось запустить обмен по сети. Проверьте подключение и откройте экран заново.';

  @override
  String get lanSyncReceiveError => 'Не удалось получить данные';

  @override
  String get lanSyncTooNew =>
      'Данные на том устройстве созданы более новой версией приложения. Сначала обновите приложение здесь.';

  @override
  String get lanSyncCorrupted =>
      'Передача прошла с ошибкой. Попробуйте ещё раз.';

  @override
  String get lanSyncReceived => 'Данные получены';

  @override
  String get lanSyncReceivingImages => 'Перенос картинок...';

  @override
  String get lanSyncReceivingSettings => 'Перенос настроек...';

  @override
  String get lanSyncImportConfig => 'Также перенести настройки';

  @override
  String get lanSyncImportConfigSubtitle =>
      'Включая ключи API. Всё или ничего.';

  @override
  String get lanSyncImagesWarning =>
      'База перенесена, но картинки не удалось перенести';

  @override
  String get lanSyncRestartMessage =>
      'Полученные данные начнут использоваться после перезапуска. Перезапустить сейчас?';

  @override
  String get lanSyncFirewallNote =>
      'При первом запуске Windows может спросить разрешение брандмауэра - разрешите доступ в частных сетях.';

  @override
  String get folderPickerNewFolder => 'Новая папка';

  @override
  String get folderPickerVolumeList => 'Накопители';

  @override
  String get folderPickerInternalStorage => 'Внутренняя память';

  @override
  String get folderPickerSelect => 'Выбрать';

  @override
  String get folderPickerFolderName => 'Имя папки';

  @override
  String get folderPickerInvalidName => 'Недопустимое имя папки';

  @override
  String get folderPickerEmpty => 'Подпапок нет';

  @override
  String get folderPickerReadError => 'Не удалось прочитать папку';

  @override
  String get folderPickerCreateError => 'Не удалось создать папку';

  @override
  String get traktTitle => 'Импорт Trakt';

  @override
  String get traktImportFrom => 'Импорт из Trakt.tv';

  @override
  String get traktImportDescription =>
      'Скачайте данные с trakt.tv/users/YOU/data и выберите ZIP-файл ниже.';

  @override
  String get traktZipFile => 'ZIP-файл';

  @override
  String get traktSelectZipFile => 'Выбрать ZIP-файл';

  @override
  String get traktSelectZipExport => 'Выберите ZIP-экспорт Trakt';

  @override
  String get preview => 'Предпросмотр';

  @override
  String traktUser(String username) {
    return 'Пользователь Trakt: $username';
  }

  @override
  String get traktWatchedMovies => 'Просмотренные фильмы';

  @override
  String get traktWatchedShows => 'Просмотренные сериалы';

  @override
  String get traktRatedMovies => 'Оценённые фильмы';

  @override
  String get traktRatedShows => 'Оценённые сериалы';

  @override
  String get traktWatchlist => 'Список просмотра';

  @override
  String get importOptions => 'Параметры';

  @override
  String get traktImportWatched => 'Импортировать просмотренное';

  @override
  String get traktImportWatchedDesc => 'Фильмы и сериалы как завершённые';

  @override
  String get traktImportRatings => 'Импортировать оценки';

  @override
  String get traktImportRatingsDesc =>
      'Применить пользовательские оценки (1-10)';

  @override
  String get traktImportWatchlist => 'Импортировать список просмотра';

  @override
  String get traktImportWatchlistDesc =>
      'Добавить как запланированные или в вишлист';

  @override
  String get importTargetCollection => 'Целевая коллекция';

  @override
  String get importUseExistingCollection => 'Использовать существующую';

  @override
  String get importStart => 'Начать импорт';

  @override
  String get traktRequiresOwnTmdbKey =>
      'Для импорта из Trakt необходим собственный TMDB API ключ. Добавьте его в Настройки → Учётные данные.';

  @override
  String get traktInvalidExport => 'Некорректный экспорт Trakt';

  @override
  String get kinoriumImportFrom => 'Импорт из Kinorium';

  @override
  String get kinoriumImportDescription =>
      'Выгрузите список из Kinorium (приходит на почту в виде CSV) и выберите файл ниже.';

  @override
  String get kinoriumSelectCsvFile => 'Выбрать CSV-файл';

  @override
  String get kinoriumSelectCsvExport => 'Выберите CSV-выгрузку Kinorium';

  @override
  String get kinoriumIsWatchlist => 'Это список «Буду смотреть»';

  @override
  String get kinoriumIsWatchlistDesc =>
      'Импортировать все тайтлы как запланированные, а не просмотренные';

  @override
  String get kinoriumImportNotes => 'Импортировать актёров и режиссёров';

  @override
  String get kinoriumImportNotesDesc =>
      'Добавить режиссёров и актёров в заметку элемента';

  @override
  String get kinoriumImporting => 'Импорт из Kinorium...';

  @override
  String get kinoriumRecommendOwnTmdbKey =>
      'Совет: для больших импортов рекомендуется свой ключ TMDB (Настройки → API ключи), но это не обязательно — встроенный ключ тоже работает.';

  @override
  String get kinoriumReasonNotFound => 'Не найдено в TMDB';

  @override
  String get kinoriumReasonApiError =>
      'Ошибка TMDB или лимит запросов — попробуйте позже';

  @override
  String kinoriumReasonUnsupportedType(String type) {
    return 'Тип не поддерживается: $type';
  }

  @override
  String kinoriumReasonDuplicate(String title) {
    return 'Дубль тайтла «$title»';
  }

  @override
  String traktImportedItems(int count) {
    return 'Импортировано тайтлов: $count';
  }

  @override
  String get traktImporting => 'Импорт из Trakt';

  @override
  String get creditsTitle => 'Благодарности';

  @override
  String get creditsDataProviders => 'Источники данных';

  @override
  String get creditsTmdbAttribution =>
      'Приложение использует TMDB API, но не одобрено и не сертифицировано TMDB.';

  @override
  String get creditsTvdbAttribution =>
      'Метаданные предоставлены TheTVDB. Поддержите проект: дополняйте данные или оформите подписку.';

  @override
  String get creditsTvMazeAttribution =>
      'Данные о сериалах предоставлены TVmaze.';

  @override
  String get creditsIgdbAttribution => 'Данные об играх предоставлены IGDB.';

  @override
  String get creditsSteamGridDbAttribution =>
      'Иллюстрации предоставлены SteamGridDB.';

  @override
  String get creditsVndbAttribution =>
      'Данные о визуальных новеллах предоставлены VNDB.';

  @override
  String get creditsAniListAttribution =>
      'Данные о манге предоставлены AniList.';

  @override
  String get creditsMangaBakaAttribution =>
      'Данные о манге предоставлены MangaBaka.';

  @override
  String get creditsMangaDexAttribution =>
      'Данные о манге предоставлены MangaDex.';

  @override
  String get creditsKitsuAttribution => 'Данные о манге предоставлены Kitsu.';

  @override
  String get creditsOpenLibraryAttribution =>
      'Данные о книгах из Open Library (CC0 / ODbL).';

  @override
  String get creditsFantlabAttribution => 'Данные о книгах из Fantlab.';

  @override
  String get creditsComicVineAttribution =>
      'Данные о комиксах из ComicVine (некоммерческое использование).';

  @override
  String get creditsMusicBrainzAttribution =>
      'Данные о музыке из MusicBrainz, обложки из Cover Art Archive, прослушивания из ListenBrainz.';

  @override
  String get creditsGoogleBooksAttribution =>
      'Данные о книгах из Google Books.';

  @override
  String get creditsHardcoverAttribution => 'Данные о книгах из Hardcover.';

  @override
  String get creditsOpenSource => 'Открытый исходный код';

  @override
  String get creditsOpenSourceDesc =>
      'Tonkatsu Box — бесплатное ПО с открытым исходным кодом, распространяемое под лицензией MIT.';

  @override
  String get creditsViewLicenses => 'Посмотреть лицензии';

  @override
  String get creditsDiscord => 'Discord сервер';

  @override
  String get collectionsImportCollection => 'Импорт коллекции';

  @override
  String get collectionsNoCollectionsYet => 'Пока нет коллекций';

  @override
  String get collectionsNoCollectionsHint =>
      'Нажмите + чтобы создать первую коллекцию и начать\nорганизовывать свою медиатеку.';

  @override
  String get collectionsFailedToLoad => 'Не удалось загрузить коллекции';

  @override
  String collectionsCount(int count) {
    return 'Коллекции ($count)';
  }

  @override
  String get collectionsUncategorized => 'Без категории';

  @override
  String collectionsUncategorizedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтлов',
      few: '$count тайтла',
      one: '1 тайтл',
    );
    return '$_temp0';
  }

  @override
  String get editCollection => 'Редактировать коллекцию';

  @override
  String get collectionsRenamed => 'Коллекция обновлена';

  @override
  String collectionsFailedToRename(String error) {
    return 'Ошибка сохранения: $error';
  }

  @override
  String get collectionsDeleted => 'Коллекция удалена';

  @override
  String collectionsFailedToDelete(String error) {
    return 'Ошибка удаления: $error';
  }

  @override
  String collectionsFailedToCreate(String error) {
    return 'Ошибка создания коллекции: $error';
  }

  @override
  String collectionsImported(String name, int count) {
    return 'Импортирована \"$name\" — $count тайтлов';
  }

  @override
  String get collectionsImporting => 'Импорт коллекции';

  @override
  String get importTargetTitle => 'Импортировать в...';

  @override
  String get importCreateNew => 'Создать новую коллекцию';

  @override
  String get importUseExisting => 'Добавить в существующую';

  @override
  String get importNoCollections => 'Нет доступных коллекций';

  @override
  String get importSelectCollection => 'Выберите коллекцию';

  @override
  String get importErrorLoadingCollections => 'Ошибка загрузки коллекций';

  @override
  String get importStartButton => 'Импортировать';

  @override
  String get importUsername => 'Имя пользователя';

  @override
  String get importUsernameHint => 'например, yourname';

  @override
  String get importMode => 'Режим';

  @override
  String get importModeNewOnly => 'Только новые';

  @override
  String get importModeNewOnlySubtitle =>
      'Пропускать элементы, уже добавленные в коллекцию';

  @override
  String get importModeOverwrite => 'Обновлять существующие';

  @override
  String get importModeOverwriteSubtitle =>
      'Обновить прогресс, статус и даты из источника';

  @override
  String get importNewCollectionName => 'Название коллекции';

  @override
  String importNewCollectionDefault(String source, String username) {
    return 'Импорт $source — $username';
  }

  @override
  String get importFetchingBooks => 'Загрузка библиотеки книг...';

  @override
  String get importAddingItems => 'Импорт записей';

  @override
  String importProcessingItem(String title) {
    return 'Обработка: $title';
  }

  @override
  String importImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count импортировано',
      few: '$count импортировано',
      one: '1 импортирован',
    );
    return '$_temp0';
  }

  @override
  String importUpdatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count обновлено',
      few: '$count обновлено',
      one: '1 обновлён',
    );
    return '$_temp0';
  }

  @override
  String importUserNotFound(String username) {
    return 'Пользователь \"$username\" не найден';
  }

  @override
  String importFailed(String error) {
    return 'Импорт не удался: $error';
  }

  @override
  String get collectionNotFound => 'Коллекция не найдена';

  @override
  String get collectionAddItems => 'Добавить тайтлы';

  @override
  String get collectionSwitchToList => 'Переключить на список';

  @override
  String get collectionSwitchToBoard => 'Переключить на доску';

  @override
  String get collectionUnlockBoard => 'Разблокировать доску';

  @override
  String get collectionLockBoard => 'Заблокировать доску';

  @override
  String get collectionExport => 'Экспорт';

  @override
  String get collectionNoItemsYet => 'Пока нет тайтлов';

  @override
  String get collectionEmpty => 'Пустая коллекция';

  @override
  String get collectionEmptyAddHint =>
      'Добавьте тайтлы, чтобы начать собирать коллекцию.';

  @override
  String get collectionEmptyReadonly => 'В этой коллекции пока нет тайтлов.';

  @override
  String get collectionDeleteEmptyPrompt =>
      'Коллекция теперь пуста. Удалить её?';

  @override
  String get collectionRemoveItemTitle => 'Убрать тайтл?';

  @override
  String collectionRemoveItemMessage(String name) {
    return 'Убрать $name из этой коллекции?';
  }

  @override
  String get collectionMoveToCollection => 'Переместить в коллекцию';

  @override
  String get collectionExportFormat => 'Формат экспорта';

  @override
  String get collectionChooseExportFormat => 'Выберите формат экспорта:';

  @override
  String get collectionExportLight => 'Лёгкий (.xcoll)';

  @override
  String get collectionExportLightDesc => 'Только тайтлы, файл меньше';

  @override
  String get collectionExportFull => 'Полный (.xcollx)';

  @override
  String get collectionExportFullDesc =>
      'С изображениями и доской — работает офлайн';

  @override
  String get collectionExportIncludeUserData => 'Включить личные данные';

  @override
  String get collectionExportIncludeUserDataDesc =>
      'Статус, даты, заметки, прогресс эпизодов';

  @override
  String get customItemCreate => 'Создать свой тайтл';

  @override
  String get title => 'Название';

  @override
  String get customItemTitleHint => 'напр. Моя самодельная игра';

  @override
  String get customItemAltTitle => 'Альтернативное название';

  @override
  String get customItemAltTitleHint => 'Название на оригинальном языке';

  @override
  String get customItemCoverUrl => 'URL обложки';

  @override
  String get year => 'Год';

  @override
  String get genres => 'Жанры';

  @override
  String get customItemGenresHint => 'напр. RPG, Экшен, Головоломка';

  @override
  String get customItemAuthorsHint => 'напр. Хидэо Кодзима, Ёдзи Синкава';

  @override
  String get customItemStudiosHint => 'напр. Madhouse, MAPPA';

  @override
  String get creatorDirector => 'Режиссёр';

  @override
  String get creatorCreator => 'Создатель';

  @override
  String get creatorDeveloper => 'Разработчик';

  @override
  String get creatorPublisher => 'Издатель';

  @override
  String get creatorStudio => 'Студия';

  @override
  String get creatorAuthor => 'Автор';

  @override
  String get platform => 'Платформа';

  @override
  String get customItemPlatformHint => 'напр. PC, SNES, Custom';

  @override
  String get format => 'Формат';

  @override
  String get progress => 'Прогресс';

  @override
  String get customMarkCompleted => 'Отметить пройденным';

  @override
  String get customUnitParts => 'Части';

  @override
  String get customUnitEpisodes => 'Серии';

  @override
  String get customUnitChapters => 'Главы';

  @override
  String get customUnitPages => 'Страницы';

  @override
  String get customUnitVolumes => 'Тома';

  @override
  String get customUnitSeasons => 'Сезоны';

  @override
  String get description => 'Описание';

  @override
  String get customItemDescriptionHint => 'Краткое описание или заметки';

  @override
  String get customItemMyNoteHint => 'Ваша заметка об этом элементе';

  @override
  String get customItemTagsHint => 'Через запятую, напр. Бэклог, Избранное';

  @override
  String get customItemOptionalFields => 'Дополнительные поля';

  @override
  String get customItemEdit => 'Редактировать тайтл';

  @override
  String get customItemFillFromFile => 'Заполнить из файла';

  @override
  String customItemFileMultipleRows(int count) {
    return 'Записей в файле: $count — взята первая';
  }

  @override
  String get customItemFileNoValidRows => 'В файле нет корректных записей';

  @override
  String get customItemAddCover => 'Добавить обложку';

  @override
  String get customItemCoverSource => 'Источник обложки';

  @override
  String get customItemCoverRatio =>
      'Рекомендуемое соотношение: 2:3 (напр. 600×900)';

  @override
  String get customItemCoverFromFile => 'Из файла';

  @override
  String get customItemSearchHint => 'Поиск или свой вариант...';

  @override
  String get customItemUseCustom => 'Использовать свой';

  @override
  String get customItemExternalUrl => 'Внешний URL';

  @override
  String get customItemErrorEmptyTitle => 'Название обязательно';

  @override
  String get customItemDuplicateTitle => 'Карточка с таким названием уже есть';

  @override
  String get customItemCreated => 'Тайтл создан';

  @override
  String get customItemUpdated => 'Тайтл обновлён';

  @override
  String get tagLabel => 'Тег';

  @override
  String get tagsLabel => 'Теги';

  @override
  String get tagCreate => 'Новый тег';

  @override
  String get tagCreateHint => 'Название тега';

  @override
  String tagCreateNamed(String name) {
    return 'Создать «$name»';
  }

  @override
  String get tagRename => 'Переименовать тег';

  @override
  String get tagDelete => 'Удалить тег';

  @override
  String tagDeleteConfirm(String name) {
    return 'Удалить тег «$name»? Тайтлы останутся без тега.';
  }

  @override
  String get tagManage => 'Управление тегами';

  @override
  String get tagSortTooltip => 'Сортировка';

  @override
  String get tagSortManual => 'Вручную';

  @override
  String get tagSortAlphaAsc => 'По алфавиту (А–Я)';

  @override
  String get tagSortAlphaDesc => 'По алфавиту (Я–А)';

  @override
  String get tagAssign => 'Назначить теги';

  @override
  String get tagNone => 'Нет тегов';

  @override
  String get tagTextColor => 'Цвет текста';

  @override
  String get tagFolderNew => 'Новая папка';

  @override
  String get tagFolderRename => 'Переименовать папку';

  @override
  String get tagFolderDelete => 'Удалить папку';

  @override
  String tagFolderDeleteConfirm(String name) {
    return 'Удалить папку «$name»? Теги останутся, но уже без папки.';
  }

  @override
  String get tagFolderMove => 'В папку';

  @override
  String get tagFolderNone => 'Без папки';

  @override
  String get tagCreated => 'Тег создан';

  @override
  String get tagRenamed => 'Тег переименован';

  @override
  String get tagDeleted => 'Тег удалён';

  @override
  String get tagUpdateFailed => 'Не удалось обновить тег';

  @override
  String get refreshItemFromApi => 'Обновить из источника';

  @override
  String get refreshItemSuccess => 'Запись обновлена из источника';

  @override
  String get refreshItemNotFound => 'В источнике этой записи больше нет';

  @override
  String get refreshItemUnsupported =>
      'У кастомных записей нет внешнего источника';

  @override
  String refreshItemFailed(String error) {
    return 'Не удалось обновить: $error';
  }

  @override
  String get renameDialogHint => 'Отображаемое название';

  @override
  String renameOriginalLabel(String name) {
    return 'Оригинал: $name';
  }

  @override
  String get renameResetToOriginal => 'Сбросить до оригинала';

  @override
  String get renameSaved => 'Переименовано';

  @override
  String get tierListExportFailed => 'Не удалось экспортировать изображение';

  @override
  String get browseCollectionsDownloadFailedGeneric =>
      'Не удалось скачать коллекцию';

  @override
  String get tagFilterAll => 'Все теги';

  @override
  String get tagSidebarGroup => 'Группа';

  @override
  String get colorPickerTitle => 'Цвет';

  @override
  String get colorPickerNoColor => 'Без цвета';

  @override
  String get raLinkButton => 'Привязать RetroAchievements';

  @override
  String get raLinkTitle => 'Найти игру в RetroAchievements';

  @override
  String get raLinkSearchHint => 'Поиск по названию...';

  @override
  String raLinkLoading(String platform) {
    return 'Загрузка игр для $platform...';
  }

  @override
  String get raLinkNotFound => 'Совпадений не найдено';

  @override
  String get raLinkSuccess => 'Игра привязана к RetroAchievements';

  @override
  String raLinkAchievements(int count) {
    return '$count достижений';
  }

  @override
  String get raUnlinkButton => 'Отвязать';

  @override
  String get raUnlinkTitle => 'Отвязать RetroAchievements';

  @override
  String get raUnlinkConfirm =>
      'Удалить привязку к RetroAchievements и данные достижений для этой игры?';

  @override
  String get collectionFilterByType => 'Фильтр по типу';

  @override
  String get collectionFilterGames => 'Игры';

  @override
  String get collectionFilterMovies => 'Фильмы';

  @override
  String get collectionFilterTvShows => 'Сериалы';

  @override
  String get collectionFilterVisualNovels => 'Визуальные новеллы';

  @override
  String get collectionFilterBooks => 'Книги';

  @override
  String get searchHint => 'Поиск...';

  @override
  String get sort => 'Сортировка';

  @override
  String get collectionFilterAscending => 'По возрастанию';

  @override
  String get collectionFilterDescending => 'По убыванию';

  @override
  String get collectionFilterFilters => 'Фильтры';

  @override
  String get collectionFilterClearAll => 'Сбросить все';

  @override
  String collectionItemMovedTo(String name, String collection) {
    return '$name перемещён в $collection';
  }

  @override
  String collectionItemAlreadyExists(String name, String collection) {
    return '$name уже есть в $collection';
  }

  @override
  String collectionItemRemoved(String name) {
    return '$name удалён';
  }

  @override
  String get boardTab => 'Доска';

  @override
  String get imageAddedToBoard => 'Изображение добавлено на доску';

  @override
  String get mapAddedToBoard => 'Карта добавлена на доску';

  @override
  String get loading => 'Загрузка...';

  @override
  String get gameNotFound => 'Игра не найдена';

  @override
  String get movieNotFound => 'Фильм не найден';

  @override
  String get tvShowNotFound => 'Сериал не найден';

  @override
  String get animationNotFound => 'Анимация не найдена';

  @override
  String get visualNovelNotFound => 'Визуальная новелла не найдена';

  @override
  String get mangaNotFound => 'Манга не найдена';

  @override
  String get readingProgress => 'Прогресс чтения';

  @override
  String get mangaChapters => 'Главы';

  @override
  String get mangaVolumes => 'Тома';

  @override
  String get mangaMarkCompleted => 'Отметить как прочитано';

  @override
  String get animeProgress => 'Прогресс просмотра';

  @override
  String get animeEpisodes => 'Эпизоды';

  @override
  String get animeMarkCompleted => 'Отметить как просмотрено';

  @override
  String get bookPages => 'Страницы';

  @override
  String get bookIssues => 'Выпуски';

  @override
  String get bookMarkCompleted => 'Отметить как прочитано';

  @override
  String animeNextEpisode(int episode) {
    return 'Эп. $episode скоро выйдет';
  }

  @override
  String get animatedMovie => 'Мультфильм';

  @override
  String get animatedSeries => 'Мультсериал';

  @override
  String runtimeHoursMinutes(int hours, int minutes) {
    return '$hoursч $minutesм';
  }

  @override
  String runtimeHours(int hours) {
    return '$hoursч';
  }

  @override
  String runtimeMinutes(int minutes) {
    return '$minutesм';
  }

  @override
  String totalSeasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сезонов',
      few: '$count сезона',
      one: '1 сезон',
    );
    return '$_temp0';
  }

  @override
  String totalEpisodes(int count) {
    return '$count эп';
  }

  @override
  String seasonName(int number) {
    return 'Сезон $number';
  }

  @override
  String get episodeProgress => 'Прогресс просмотра';

  @override
  String episodesWatchedOf(int watched, int total) {
    return 'Просмотрено $watched/$total';
  }

  @override
  String episodesWatched(int count) {
    return 'Просмотрено: $count';
  }

  @override
  String seasonEpisodesProgress(int watched, int total) {
    return '$watched/$total эпизодов';
  }

  @override
  String get noSeasonData => 'Данные о сезонах недоступны';

  @override
  String get refreshFromTmdb => 'Обновить из TMDB';

  @override
  String get markAllWatched => 'Отметить все';

  @override
  String get markNextWatched => 'Отметить следующий эпизод';

  @override
  String get unmarkAll => 'Снять отметки';

  @override
  String get noEpisodesFound => 'Эпизоды не найдены';

  @override
  String get undo => 'Отменить';

  @override
  String get episodeUnmarkedSnack => 'Отметка серии снята';

  @override
  String get seasonUnmarkedSnack => 'Отметки сезона сняты';

  @override
  String get episodesClearedSnack => 'Отметки серий сняты';

  @override
  String get episodeWatchedDateEdit => 'Дата просмотра';

  @override
  String get episodeWatchedDateSelect => 'Когда посмотрели?';

  @override
  String episodeWatchedDate(String date) {
    return 'просмотрено $date';
  }

  @override
  String get createCollectionTitle => 'Новая коллекция';

  @override
  String get createCollectionNameLabel => 'Название коллекции';

  @override
  String get createCollectionNameHint => 'напр., Классика SNES';

  @override
  String get createCollectionEnterName => 'Введите название';

  @override
  String get createCollectionNameTooShort =>
      'Название должно содержать минимум 2 символа';

  @override
  String get createCollectionHiddenLabel => 'Скрытая коллекция';

  @override
  String get createCollectionHiddenHint =>
      'Без обложек на карточке, элементы не попадают во «Все элементы»';

  @override
  String get collectionHide => 'Скрыть коллекцию';

  @override
  String get collectionUnhide => 'Показывать коллекцию';

  @override
  String get renameCollectionTitle => 'Переименовать коллекцию';

  @override
  String get deleteCollectionTitle => 'Удалить коллекцию?';

  @override
  String deleteCollectionMessage(String name) {
    return 'Вы уверены, что хотите удалить $name?\n\nЭто действие нельзя отменить.';
  }

  @override
  String get canvasAddText => 'Добавить текст';

  @override
  String get canvasAddImage => 'Добавить изображение';

  @override
  String get canvasAddLink => 'Добавить ссылку';

  @override
  String get canvasFindImages => 'Найти изображения...';

  @override
  String get canvasBrowseMaps => 'Обзор карт...';

  @override
  String get canvasConnect => 'Соединить';

  @override
  String get canvasBringToFront => 'На передний план';

  @override
  String get canvasSendToBack => 'На задний план';

  @override
  String get canvasEditConnection => 'Редактировать соединение';

  @override
  String get canvasDeleteConnection => 'Удалить соединение';

  @override
  String get canvasDeleteElement => 'Удалить элемент';

  @override
  String get canvasDeleteElementMessage =>
      'Вы уверены, что хотите удалить этот элемент?';

  @override
  String get canvasAddToBoard => 'Добавить на доску';

  @override
  String get editTextTitle => 'Редактировать текст';

  @override
  String get textContentLabel => 'Содержимое текста';

  @override
  String get fontSizeLabel => 'Размер шрифта';

  @override
  String get fontSizeSmall => 'Маленький';

  @override
  String get fontSizeMedium => 'Средний';

  @override
  String get fontSizeLarge => 'Большой';

  @override
  String get fontSizeTitle => 'Заголовок';

  @override
  String get editImageTitle => 'Редактировать изображение';

  @override
  String get imageFromUrl => 'По URL';

  @override
  String get imageFromFile => 'Из файла';

  @override
  String get imageUrlLabel => 'URL изображения';

  @override
  String get imageUrlHint => 'https://example.com/image.png';

  @override
  String get imageChooseFile => 'Выбрать файл';

  @override
  String get imageChooseAnother => 'Выбрать другой';

  @override
  String get editLinkTitle => 'Редактировать ссылку';

  @override
  String get linkLabelOptional => 'Подпись (необязательно)';

  @override
  String get linkLabelHint => 'Моя ссылка';

  @override
  String get connectionLabelHint => 'напр. зависит от, связано с...';

  @override
  String get connectionStyleLabel => 'Стиль';

  @override
  String get connectionStyleSolid => 'Сплошная';

  @override
  String get connectionStyleDashed => 'Пунктирная';

  @override
  String get connectionStyleArrow => 'Стрелка';

  @override
  String get searchTabTv => 'ТВ';

  @override
  String get searchHintMovies => 'Поиск фильмов...';

  @override
  String get searchHintTv => 'Поиск ТВ...';

  @override
  String get searchHintAnime => 'Поиск аниме...';

  @override
  String get searchHintGames => 'Поиск игр...';

  @override
  String get searchHintVisualNovels => 'Поиск визуальных новелл...';

  @override
  String get searchSourceVisualNovels => 'В. Новеллы';

  @override
  String get searchSourceOpenLibrary => 'OpenLibrary';

  @override
  String get searchSourceFantlab => 'Fantlab';

  @override
  String get searchSourceComics => 'Комиксы';

  @override
  String get searchHintManga => 'Поиск манги...';

  @override
  String get searchHintBooks => 'Поиск книг...';

  @override
  String get searchHintComics => 'Поиск комиксов...';

  @override
  String get searchSourceMusic => 'Музыка';

  @override
  String get searchHintMusic => 'Поиск альбомов...';

  @override
  String get musicFilterAlbumsDefault => 'Альбомы';

  @override
  String get musicFilterAllTypes => 'Все типы';

  @override
  String get musicFilterTypeEp => 'EP';

  @override
  String get musicFilterTypeSingle => 'Сингл';

  @override
  String get musicFilterTypeBroadcast => 'Трансляция';

  @override
  String get musicFilterTypeOther => 'Другое';

  @override
  String get musicFilterEdition => 'Издания';

  @override
  String get musicFilterStudioOnly => 'Только студийные';

  @override
  String get musicSheetEditions => 'Издания';

  @override
  String get musicSheetTracks => 'Треки';

  @override
  String musicSheetDisc(int number) {
    return 'Диск $number';
  }

  @override
  String get musicSheetEditionsUnavailable => 'Издания недоступны';

  @override
  String musicTracksCount(int count) {
    return '$count трек(ов)';
  }

  @override
  String get musicTrackerNoTracks => 'Нет списка треков';

  @override
  String get musicDiscoverFreshReleases => 'Новые релизы';

  @override
  String get musicSearchArtist => 'Исполнитель';

  @override
  String get language => 'Язык';

  @override
  String get bookFilterSearchBy => 'Искать по';

  @override
  String get type => 'Тип';

  @override
  String get bookSearchAuthor => 'Автор';

  @override
  String get bookSearchSubject => 'Тема';

  @override
  String get bookSimilarTitle => 'Похожие книги';

  @override
  String get bookMoreByAuthorTitle => 'Ещё от автора';

  @override
  String get bookTitleCopied => 'Название скопировано';

  @override
  String get editionPickerTitle => 'Выбрать издание';

  @override
  String get editionPickerEmpty => 'Изданий нет';

  @override
  String get fantlabTypeNovel => 'Роман';

  @override
  String get fantlabTypeNovella => 'Повесть';

  @override
  String get fantlabTypeShortStory => 'Рассказ';

  @override
  String get fantlabTypeCycle => 'Цикл';

  @override
  String get searchSelectPlatform => 'Выбрать платформу';

  @override
  String get searchAddToCollection => 'Добавить в коллекцию';

  @override
  String searchAddedToCollection(String name) {
    return '$name добавлен в коллекцию';
  }

  @override
  String searchAddedToNamed(String name, String collection) {
    return '$name добавлен в $collection';
  }

  @override
  String searchAlreadyInCollection(String name) {
    return '$name уже в коллекции';
  }

  @override
  String searchAlreadyInNamed(String name, String collection) {
    return '$name уже в $collection';
  }

  @override
  String searchAddedToCollections(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count коллекций',
      few: '$count коллекции',
      one: '1 коллекцию',
    );
    return '$name добавлен в $_temp0';
  }

  @override
  String searchAlreadyInCollections(String name) {
    return '$name уже во всех выбранных коллекциях';
  }

  @override
  String get goToSettings => 'Перейти в настройки';

  @override
  String get searchMinCharsHint => 'Введите минимум 2 символа и нажмите Enter';

  @override
  String get searchNoResults => 'Ничего не найдено';

  @override
  String get searchWhatToFind => 'Что ищем';

  @override
  String get searchSortNeedsSingleSource =>
      'Сортировка доступна при одном источнике';

  @override
  String get searchSortUnavailableInSearch =>
      'Этот источник не сортирует результаты поиска';

  @override
  String get searchSourcesLabel => 'Источники';

  @override
  String get searchTextOnlyHint => 'Только текстовый поиск';

  @override
  String get searchSourceNoResponse => 'не ответил';

  @override
  String get searchCommonFilters => 'Общие';

  @override
  String get searchShowAll => 'все';

  @override
  String get searchNarrowedBySource => 'сужено фильтром источника';

  @override
  String get searchSourceLacksValue => 'не поддерживает выбранное значение';

  @override
  String searchNothingFoundFor(String query) {
    return 'Ничего не найдено по запросу «$query»';
  }

  @override
  String get searchNoInternet => 'Нет подключения к интернету';

  @override
  String get searchFailed => 'Ошибка поиска';

  @override
  String get searchCheckConnection =>
      'Проверьте подключение к интернету и попробуйте снова.';

  @override
  String get copyErrorDetails => 'Скопировать детали ошибки';

  @override
  String get errorDetailsCopied => 'Детали ошибки скопированы';

  @override
  String get errorDetailsTitle => 'Детали ошибки';

  @override
  String get errorDetailsShow => 'Подробнее';

  @override
  String get showMore => 'Ещё…';

  @override
  String get showLess => 'Свернуть';

  @override
  String get platformFilterTitle => 'Выбор платформ';

  @override
  String get platformFilterClearAll => 'Очистить всё';

  @override
  String get platformFilterSearchHint => 'Поиск платформ...';

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String platformFilterCount(int count) {
    return 'Платформ: $count';
  }

  @override
  String get platformFilterShowAll => 'Показать все';

  @override
  String platformFilterApply(int count) {
    return 'Применить ($count)';
  }

  @override
  String get platformFilterNone => 'Платформы не найдены';

  @override
  String get platformFilterTryDifferent => 'Попробуйте другой запрос';

  @override
  String get wishlistHideResolved => 'Скрыть выполненные';

  @override
  String get wishlistShowResolved => 'Показать выполненные';

  @override
  String get wishlistClearResolved => 'Удалить выполненные';

  @override
  String get wishlistEmpty => 'Список желаний пуст';

  @override
  String get wishlistEmptyHint =>
      'Нажмите + чтобы добавить что-нибудь на потом';

  @override
  String get wishlistDeleteItem => 'Удалить тайтл';

  @override
  String wishlistDeletePrompt(String name) {
    return 'Удалить \"$name\" из списка желаний?';
  }

  @override
  String wishlistClearResolvedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count выполненных тайтлов?',
      few: 'Удалить $count выполненных тайтла?',
      one: 'Удалить 1 выполненный тайтл?',
    );
    return '$_temp0';
  }

  @override
  String get wishlistMarkResolved => 'Выполнено';

  @override
  String get wishlistUnresolve => 'Вернуть';

  @override
  String get wishlistTitleHint => 'Игра, фильм или сериал...';

  @override
  String get wishlistTitleMinChars => 'Минимум 2 символа';

  @override
  String get wishlistTypeOptional => 'Тип (необязательно)';

  @override
  String get any => 'Любой';

  @override
  String get wishlistNoteOptional => 'Заметка (необязательно)';

  @override
  String get wishlistNoteHint => 'Платформа, год, кто рекомендовал...';

  @override
  String get wishlistTagOptional => 'Тег (опционально)';

  @override
  String get wishlistTagHint =>
      'Группировка записей — например, по импорту или источнику';

  @override
  String get wishlistTagUntagged => 'Без тега';

  @override
  String get wishlistTagFilterLabel => 'Список';

  @override
  String get wishlistTagManage => 'Управление тегом';

  @override
  String get wishlistTagDelete => 'Удалить тег и все записи';

  @override
  String wishlistTagDeleteConfirm(String tag, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return 'Удалить тег «$tag» и $_temp0?';
  }

  @override
  String wishlistBulkActionsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count найдено',
      many: '$count найдено',
      few: '$count найдено',
      one: '$count найдена',
    );
    return '$_temp0';
  }

  @override
  String get wishlistBulkApplyTag => 'Назначить тег видимым';

  @override
  String wishlistBulkApplyTagHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Назначить тег $count видимым записям:',
      many: 'Назначить тег $count видимым записям:',
      few: 'Назначить тег $count видимым записям:',
      one: 'Назначить тег $count видимой записи:',
    );
    return '$_temp0';
  }

  @override
  String get wishlistBulkRemoveTag => 'Снять тег с видимых';

  @override
  String get wishlistBulkDelete => 'Удалить видимые';

  @override
  String wishlistBulkDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count видимых записей?',
      many: 'Удалить $count видимых записей?',
      few: 'Удалить $count видимые записи?',
      one: 'Удалить $count видимую запись?',
    );
    return '$_temp0';
  }

  @override
  String get apply => 'Применить';

  @override
  String get welcomeStepWelcome => 'Добро пожаловать';

  @override
  String get welcomeStepReady => 'Готово!';

  @override
  String get welcomeNameTitle => 'Как вас зовут?';

  @override
  String get welcomeNameSubtitle =>
      'Это имя будет указано как автор ваших коллекций';

  @override
  String get welcomeChangeLaterHint => 'Можно изменить позже в Настройках';

  @override
  String get welcomeLanguageTitle => 'Выберите язык';

  @override
  String get welcomeLanguageSubtitle => 'Язык интерфейса приложения';

  @override
  String get welcomeTitle => 'Добро пожаловать в Tonkatsu Box';

  @override
  String get welcomeSubtitle =>
      'Организуйте коллекции игр, фильмов,\nсериалов, аниме, новелл, манги и книг';

  @override
  String get welcomeWhatYouCanDo => 'Что вы можете делать';

  @override
  String get welcomeFeatureCollections =>
      'Создавайте коллекции по платформе, жанру или любой теме';

  @override
  String get welcomeFeatureSearch =>
      'Ищите игры, фильмы, сериалы, аниме, новеллы, мангу и книги через API';

  @override
  String get welcomeFeatureTracking =>
      'Отслеживайте прогресс, оценивайте 1-10, добавляйте заметки';

  @override
  String get welcomeFeatureBoards => 'Визуальные доски с иллюстрациями';

  @override
  String get welcomeFeatureExport =>
      'Экспорт и импорт — делитесь коллекциями с друзьями';

  @override
  String get welcomeWorksWithoutKeys => 'Работает без ключей API';

  @override
  String get welcomeChipImport => 'Импорт .xcoll';

  @override
  String get welcomeChipCanvas => 'Доски';

  @override
  String get welcomeChipRatings => 'Оценки и заметки';

  @override
  String get welcomeApiKeysHint =>
      'Ключи API нужны только для поиска новых игр, фильмов и сериалов. Вы можете импортировать коллекции и работать с ними офлайн.';

  @override
  String get welcomeChipGames => 'Игры (IGDB)';

  @override
  String get welcomeChipMovies => 'Фильмы (TMDB)';

  @override
  String get welcomeChipTvShows => 'Сериалы (TMDB)';

  @override
  String get welcomeChipAnime => 'Аниме (TMDB)';

  @override
  String get welcomeChipVisualNovels => 'Новеллы (VNDB)';

  @override
  String get welcomeChipManga => 'Манга (AniList)';

  @override
  String get welcomeApiTitle => 'Получение ключей API';

  @override
  String get welcomeApiFreeHint => 'Бесплатная регистрация, займёт 2-3 минуты';

  @override
  String get welcomeApiIgdbTag => 'IGDB';

  @override
  String get welcomeApiIgdbDesc => 'Поиск игр';

  @override
  String get welcomeApiRequired => 'ОБЯЗАТЕЛЬНО';

  @override
  String get welcomeApiTmdbTag => 'TMDB';

  @override
  String get welcomeApiTmdbDesc => 'Фильмы, сериалы и аниме';

  @override
  String get welcomeApiTvdbDesc => 'Фильмы и сериалы, свои эпизоды';

  @override
  String get welcomeApiComicVineDesc => 'Комиксы и графические романы';

  @override
  String get welcomeApiGoogleBooksDesc => 'Глобальный каталог книг Google';

  @override
  String get welcomeApiHardcoverDesc =>
      'Книжный каталог сообщества, нужен персональный токен';

  @override
  String get welcomeApiRecommended => 'РЕКОМЕНДУЕТСЯ';

  @override
  String get welcomeApiSgdbTag => 'SGDB';

  @override
  String get welcomeApiSgdbDesc => 'Иллюстрации для досок';

  @override
  String get welcomeApiOptional => 'НЕОБЯЗАТЕЛЬНО';

  @override
  String get welcomeApiBuiltInKey => 'ВСТРОЕННЫЙ КЛЮЧ';

  @override
  String get welcomeApiOwnKeyHint =>
      'Можно добавить свой ключ позже в Настройках для лучшей производительности';

  @override
  String get welcomeApiEnterKeysHint =>
      'Введите ключи в Настройки → Учётные данные';

  @override
  String get welcomeApiRateLimitHint =>
      'Встроенные ключи общие для всех пользователей и имеют лимиты запросов. Для лучшего опыта используйте свои ключи — это бесплатно и займёт пару минут.';

  @override
  String get welcomeHowTitle => 'Как это работает';

  @override
  String get welcomeHowAppStructure => 'Структура приложения';

  @override
  String get welcomeHowMainDesc =>
      'Все тайтлы из всех коллекций в одном месте. Фильтрация по типу, сортировка по оценке.';

  @override
  String get welcomeHowCollectionsDesc =>
      'Ваши коллекции. Создавайте, организуйте, управляйте. Сетка или список.';

  @override
  String get welcomeHowTierListsDesc =>
      'Ранжируйте и сравнивайте тайтлы из коллекций с помощью настраиваемых тир-листов.';

  @override
  String get welcomeHowWishlistDesc =>
      'Быстрый список того, что хотите посмотреть позже. API не нужен.';

  @override
  String get welcomeHowSearchDesc =>
      'Поиск игр, фильмов, сериалов, новелл и манги через API. Добавляйте в любую коллекцию.';

  @override
  String get welcomeHowSettingsDesc =>
      'Ключи API, кэш, экспорт/импорт БД, отладочные инструменты.';

  @override
  String get welcomeHowPersonalizationDesc =>
      'Ваш вкус в одном месте: облако любимых жанров и рекомендации на основе ваших оценок.';

  @override
  String get welcomeHowQuickStart => 'Быстрый старт';

  @override
  String get welcomeHowStep1 =>
      'Откройте Настройки → Учётные данные, введите ключи API';

  @override
  String get welcomeHowStep2 =>
      'Нажмите «Проверить подключение», дождитесь синхронизации';

  @override
  String get welcomeHowStep3 => 'Перейдите в Коллекции → + Новая коллекция';

  @override
  String get welcomeHowStep4 =>
      'Назовите её, затем Добавить → Поиск → Добавить';

  @override
  String get welcomeHowStep5 =>
      'Оценивайте, отслеживайте прогресс, пишите заметки — готово!';

  @override
  String get welcomeHowSharing => 'Обмен';

  @override
  String get welcomeHowSharingDesc1 => 'Экспортируйте коллекции в формате ';

  @override
  String get welcomeHowSharingDesc2 => ' (лёгкий, только метаданные) или ';

  @override
  String get welcomeHowSharingDesc3 =>
      ' (полный, с изображениями и доской — работает офлайн). Импортируйте у друзей — API не нужен!';

  @override
  String get welcomeReadyTitle => 'Всё готово!';

  @override
  String get welcomeReadyMessage =>
      'Перейдите в Настройки → Учётные данные, чтобы ввести ключи API, или начните с импорта коллекции.';

  @override
  String get welcomeReadySkip => 'Пропустить — разберусь сам';

  @override
  String get welcomeReadyReturnHint =>
      'Вы всегда можете вернуться сюда из Настроек';

  @override
  String get welcomeStepSources => 'Источники';

  @override
  String get welcomeStepTour => 'Тур';

  @override
  String get welcomeChipBooks => 'Книги (OpenLibrary, Fantlab)';

  @override
  String get welcomeSourcesTitle => 'Откуда берутся данные';

  @override
  String get welcomeSourcesSubtitle =>
      'Эти источники питают поиск по всему приложению. Большинство работает сразу — лишь пара просит бесплатный ключ.';

  @override
  String get welcomeSourcesNoKeyNeeded => 'БЕЗ КЛЮЧА';

  @override
  String get welcomeSourcesKeySaved => 'Ключ сохранён';

  @override
  String get welcomeSourcesGetKey => 'Получить ключ';

  @override
  String get welcomeSourcesKeyOptionalHint =>
      'Необязательно — свой ключ повышает лимиты. Поиск работает и без него.';

  @override
  String get welcomeSourcesTvdbKeyHint =>
      'Обязателен — без ключа поиск в TheTVDB отключён.';

  @override
  String get welcomeSourcesHardcoverTokenHint =>
      'Обязателен — без него поиск и импорт не работают. Токены сбрасываются каждое 1 января.';

  @override
  String get welcomeSourceDescTmdb => 'Фильмы, сериалы и анимация.';

  @override
  String get welcomeSourceDescTvMaze => 'Сериалы.';

  @override
  String get welcomeSourceDescTvdb => 'Фильмы и сериалы, со своими эпизодами.';

  @override
  String get welcomeSourceDescIgdb => 'Видеоигры на любой платформе.';

  @override
  String get welcomeSourceDescAniList => 'Аниме и манга с подробными данными.';

  @override
  String get welcomeSourceDescMangaBaka => 'Манга, манхва, маньхуа и ранобэ.';

  @override
  String get welcomeSourceDescMangaDex =>
      'Крупный каталог манги с локализованными названиями и счётчиком глав.';

  @override
  String get welcomeSourceDescKitsu =>
      'Независимый каталог манги с рейтингами и обложками.';

  @override
  String get welcomeSourceDescVndb => 'База данных визуальных новелл.';

  @override
  String get welcomeSourceDescOpenLibrary =>
      'Открытый каталог из миллионов книг.';

  @override
  String get welcomeSourceDescFantlab =>
      'Подробный каталог книг с оценками, наградами и циклами.';

  @override
  String get welcomeSourceDescComicVine =>
      'Обширный каталог комиксов и графических романов.';

  @override
  String get welcomeSourceDescGoogleBooks =>
      'Миллионы изданий из книжного каталога Google: поиск по названию, автору или ISBN.';

  @override
  String get welcomeSourceDescHardcover =>
      'Книжный каталог сообщества: серии, жанры, настроения и оценки. Нужен бесплатный персональный токен.';

  @override
  String get welcomeTourTitle => 'Знакомство с меню';

  @override
  String get welcomeTourSubtitle =>
      'Короткий тур по основной навигации — жмите «Далее», чтобы пройти его.';

  @override
  String get welcomeTourStart => 'Начать';

  @override
  String get welcomeHowReleasesDesc =>
      'Новые эпизоды и релизы отслеживаемых сериалов и игр.';

  @override
  String updateAvailable(String version) {
    return 'Доступно обновление: v$version';
  }

  @override
  String updateCurrent(String version) {
    return 'Текущая: v$version';
  }

  @override
  String get updateWarningTitle => 'Перед обновлением';

  @override
  String get updateWarningBody =>
      'Приложение в активной разработке. Обновления могут включать миграции базы данных, которые изменяют формат данных.\n\nПожалуйста, создайте бэкап перед обновлением (Настройки → Бэкап). Так вы сможете восстановить данные, если что-то пойдёт не так.';

  @override
  String get updateWarningProceed => 'Перейти к релизу';

  @override
  String get chooseCollection => 'Выбрать коллекцию';

  @override
  String get withoutCollection => 'Без коллекции';

  @override
  String get detailMyRating => 'Мой рейтинг';

  @override
  String detailRatingValue(String rating) {
    return '$rating/10';
  }

  @override
  String get detailActivityProgress => 'Активность и прогресс';

  @override
  String get detailAuthorReview => 'Рецензия автора';

  @override
  String get detailEditAuthorReview => 'Редактировать рецензию';

  @override
  String get detailWriteReviewHint => 'Напишите вашу рецензию...';

  @override
  String get detailReviewVisibility =>
      'Видна другим при обмене. Ваша рецензия на этот тайтл.';

  @override
  String get detailNoReviewEditable =>
      'Рецензии пока нет. Нажмите «Редактировать», чтобы добавить.';

  @override
  String get detailNoReviewReadonly => 'Автор не оставил рецензию.';

  @override
  String get detailMyNotes => 'Мои заметки';

  @override
  String get detailEditMyNotes => 'Редактировать заметки';

  @override
  String get detailWriteNotesHint => 'Напишите ваши личные заметки...';

  @override
  String get detailNoNotesYet =>
      'Заметок пока нет. Нажмите «Редактировать», чтобы добавить.';

  @override
  String get detailNoNotesReadonly => 'Автор не оставил заметок.';

  @override
  String get unknownGame => 'Неизвестная игра';

  @override
  String get unknownMovie => 'Неизвестный фильм';

  @override
  String get unknownTvShow => 'Неизвестный сериал';

  @override
  String get unknownAnimation => 'Неизвестная анимация';

  @override
  String get unknownVisualNovel => 'Неизвестная визуальная новелла';

  @override
  String get unknownManga => 'Неизвестная манга';

  @override
  String get unknownCustom => 'Неизвестный тайтл';

  @override
  String get unknownPlatform => 'Неизвестная платформа';

  @override
  String get defaultAuthor => 'Пользователь';

  @override
  String errorPrefix(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get allItemsRatingAsc => 'Оценка ↑';

  @override
  String get allItemsRatingDesc => 'Оценка ↓';

  @override
  String get allItemsNoItems => 'Пока нет тайтлов';

  @override
  String get allItemsNoMatch => 'Нет тайтлов по фильтру';

  @override
  String get allItemsAddViaCollections =>
      'Перейдите в Коллекции → создайте коллекцию → добавьте\nтайтлы через Поиск. Они появятся здесь автоматически.';

  @override
  String get allItemsFailedToLoad => 'Не удалось загрузить тайтлы';

  @override
  String get allPlatforms => 'Все платформы';

  @override
  String get allItemsFilterPlatformsTitle => 'Фильтр по платформе';

  @override
  String get debugIgdbMedia => 'IGDB Медиа';

  @override
  String get debugGamepad => 'Геймпад';

  @override
  String get debugClearLogs => 'Очистить логи';

  @override
  String get debugRawEvents => 'Сырые события (Gamepads.events)';

  @override
  String get debugServiceEvents => 'Обработанные события (фильтрованные)';

  @override
  String debugEventsCount(int count) {
    return 'Событий: $count';
  }

  @override
  String get debugPressButton => 'Нажмите любую кнопку\nна геймпаде...';

  @override
  String get debugExportLog => 'Экспорт лога в файл';

  @override
  String debugLogExported(String path) {
    return 'Лог сохранён в $path';
  }

  @override
  String get debugLogEmpty => 'Нет событий для экспорта';

  @override
  String get settingsGamepadDebug => 'Отладка геймпада';

  @override
  String get debugSearchGames => 'Поиск игр';

  @override
  String get debugEnterGameName => 'Название игры';

  @override
  String get debugEnterGameNameHint => 'Введите название игры для поиска';

  @override
  String get debugGameId => 'ID игры';

  @override
  String get debugEnterGameId => 'Введите SteamGridDB ID игры';

  @override
  String debugLoadTab(String tabName) {
    return 'Загрузить $tabName';
  }

  @override
  String debugEnterGameIdHint(String tabName) {
    return 'Введите ID игры и нажмите «Загрузить $tabName»';
  }

  @override
  String get debugNoImagesFound => 'Изображения не найдены';

  @override
  String collectionTileStats(int count, String percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтлов',
      few: '$count тайтла',
      one: '1 тайтл',
    );
    return '$_temp0 · $percent завершено';
  }

  @override
  String get collectionTileError => 'Ошибка загрузки статистики';

  @override
  String get activityDatesTitle => 'Даты активности';

  @override
  String get activityDatesAdded => 'Добавлено';

  @override
  String get activityDatesStarted => 'Начато';

  @override
  String get activityDatesCompleted => 'Завершено';

  @override
  String get activityDatesSelectStart => 'Выберите дату начала';

  @override
  String get activityDatesSelectCompletion => 'Выберите дату завершения';

  @override
  String get settingsDateFormat => 'Формат даты';

  @override
  String get settingsDateFormatSubtitle => 'Как отображаются даты в приложении';

  @override
  String get settingsAnimeMangaTitleLanguage => 'Язык названий аниме и манги';

  @override
  String get settingsAnimeMangaTitleLanguageSubtitle =>
      'Какое название показывать для аниме и манги';

  @override
  String get settingsAnimeMangaTitleLanguageRomaji => 'Romaji';

  @override
  String get settingsAnimeMangaTitleLanguageEnglish => 'English';

  @override
  String get settingsAnimeMangaTitleLanguageNative => 'Native';

  @override
  String get dualDatePickerNoDate => 'Без даты';

  @override
  String get dualDatePickerBothDates => 'Начал и закончил в этот день';

  @override
  String get dualDatePickerErrorEmpty => 'Введите дату';

  @override
  String get dualDatePickerErrorFormat => 'Формат: yyyy-MM-dd';

  @override
  String get dualDatePickerErrorRange => 'Дата вне диапазона';

  @override
  String activityDatesCompletionTime(String duration) {
    return 'Пройдено за $duration';
  }

  @override
  String get timeSpentTitle => 'Потрачено времени';

  @override
  String get timeSpentAdd => 'Добавить время';

  @override
  String get timeSpentEdit => 'Изменить время';

  @override
  String get timeSpentHours => 'Часы';

  @override
  String get timeSpentMinutes => 'Минуты';

  @override
  String get durationLessThanDay => 'менее дня';

  @override
  String get durationOneDay => '1 день';

  @override
  String durationDays(int count) {
    return '$count дней';
  }

  @override
  String durationWeeks(int count) {
    return '$count нед.';
  }

  @override
  String durationMonths(int count) {
    return '$count мес.';
  }

  @override
  String durationYears(String count) {
    return '$count лет';
  }

  @override
  String get canvasFailedToLoad => 'Не удалось загрузить доску';

  @override
  String get canvasBoardEmpty => 'Доска пуста';

  @override
  String get canvasBoardEmptyHint => 'Сначала добавьте тайтлы в коллекцию';

  @override
  String get canvasCenterView => 'Центрировать вид';

  @override
  String get canvasResetPositions => 'Сбросить позиции';

  @override
  String get canvasVgmapsBrowser => 'Браузер VGMaps';

  @override
  String get canvasSteamGridDbImages => 'Изображения SteamGridDB';

  @override
  String get steamGridDbPanelTitle => 'SteamGridDB';

  @override
  String get closePanel => 'Закрыть панель';

  @override
  String get steamGridDbSearchHint => 'Поиск игры...';

  @override
  String get steamGridDbNoApiKey =>
      'Ключ SteamGridDB API не задан. Настройте его в Настройках.';

  @override
  String get steamGridDbBackToSearch => 'Назад к поиску';

  @override
  String get steamGridDbGrids => 'Обложки';

  @override
  String get steamGridDbHeroes => 'Баннеры';

  @override
  String get steamGridDbLogos => 'Логотипы';

  @override
  String get steamGridDbIcons => 'Иконки';

  @override
  String get steamGridDbSearchFirst => 'Сначала найдите игру';

  @override
  String get vgmapsBack => 'Назад';

  @override
  String get vgmapsForward => 'Вперёд';

  @override
  String get vgmapsHome => 'Домой';

  @override
  String get vgmapsReload => 'Обновить';

  @override
  String get vgmapsCaptureImage => 'Сохранить изображение карты';

  @override
  String get vgmapsSearchHint => 'Поиск игры на VGMaps...';

  @override
  String get vgmapsDismiss => 'Закрыть';

  @override
  String vgmapsFailedInit(String error) {
    return 'Не удалось инициализировать WebView: $error';
  }

  @override
  String get recommendationsTitle => 'Рекомендации';

  @override
  String get reviewsTitle => 'Отзывы';

  @override
  String reviewsShowAll(int count) {
    return 'Все $count отзывов';
  }

  @override
  String get reviewsReadMore => 'Читать далее';

  @override
  String get reviewsInEnglish => 'Отзывы на английском';

  @override
  String get settingsShowRecommendationsSubtitle =>
      'Похожие фильмы и сериалы на странице деталей';

  @override
  String get settingsHideEmptyMediaTypeChevrons =>
      'Скрывать пустые фильтры типов';

  @override
  String get settingsHideEmptyMediaTypeChevronsSubtitle =>
      'Скрывать шевроны типов медиа (Игры, Фильмы и т.д.), если в коллекции нет таких записей';

  @override
  String get settingsAlwaysShowSubcategories =>
      'Всегда показывать подкатегории';

  @override
  String get settingsAlwaysShowSubcategoriesSubtitle =>
      'Показывать фильтры подкатегорий (платформы игр, типы аниме и манги) без предварительного выбора типа медиа';

  @override
  String get settingsShowAllCardTags => 'Все теги на карточке';

  @override
  String get settingsShowAllCardTagsSubtitle =>
      'Показывать на постере все теги, а не первый и счётчик +N';

  @override
  String get settingsShowPlatformOverlay => 'Обложки платформ';

  @override
  String get settingsShowPlatformOverlaySubtitle =>
      'Оверлей платформы на постерах игр (PS5, Switch и т.д.)';

  @override
  String get settingsShowBlurayOverlay => 'Обложки Blu-ray';

  @override
  String get settingsShowBlurayOverlaySubtitle =>
      'Оверлей Blu-ray на постерах фильмов и сериалов';

  @override
  String get settingsRichCollections => 'Персонализация коллекций';

  @override
  String get settingsRichCollectionsSubtitle =>
      'Обложка и описание вместо мозаики';

  @override
  String get settingsRichHeroStyle => 'Стиль баннера коллекции';

  @override
  String get settingsRichHeroStyleSubtitle =>
      'Как выглядит шапка персонализированной коллекции';

  @override
  String get settingsRichHeroStyleClassic => 'Классический';

  @override
  String get settingsRichHeroStyleComic => 'Комикс';

  @override
  String get settingsRichHeroStyleStickers => 'Альбом с наклейками';

  @override
  String get settingsRichHeroStyleBrutalist => 'Брутализм';

  @override
  String get settingsRichHeroStyleSlats => 'Полосы';

  @override
  String get settingsCardScale => 'Размер обложек';

  @override
  String get settingsCardScaleSubtitle => 'Размер карточек в сетках коллекций';

  @override
  String get settingsTextScale => 'Размер текста';

  @override
  String get settingsTextScaleSubtitle =>
      'Размер текста интерфейса поверх системной настройки';

  @override
  String get settingsUiScale => 'Масштаб интерфейса';

  @override
  String get settingsUiScaleSubtitle =>
      'Увеличивает всё приложение, как в браузере. Ctrl+колесо или Ctrl+плюс / минус, Ctrl+0 сбрасывает';

  @override
  String get collectionEditHeroImage => 'Обложка';

  @override
  String get collectionEditHeroImageHint =>
      'Рекомендуется 2560×1080 (21:9). Главный объект справа — слева его закроет заголовок, снизу края растворятся в фоне';

  @override
  String get collectionEditHeroPick => 'Выбрать картинку';

  @override
  String get collectionEditHeroReplace => 'Заменить';

  @override
  String get collectionEditHeroRemove => 'Убрать';

  @override
  String get collectionEditDescriptionHint => 'Короткий текст поверх обложки';

  @override
  String get collectionEditDialogTitle => 'Настройки коллекции';

  @override
  String get settingsDiscordRpc => 'Discord Rich Presence';

  @override
  String get settingsDiscordRpcSubtitle =>
      'Показывать текущий тайтл в статусе Discord';

  @override
  String get settingsDiscordRaSync => 'Синхронизация RetroAchievements';

  @override
  String get settingsDiscordRaSyncSubtitle =>
      'Показывать активность RetroAchievements в Discord';

  @override
  String get uncategorizedBanner =>
      'Добавьте в коллекцию, чтобы открыть Доску и отслеживание серий';

  @override
  String get uncategorizedDeprecationNotice =>
      'Эта системная коллекция скоро будет удалена. Создайте свою коллекцию и перенесите в неё все элементы отсюда.';

  @override
  String get uncategorizedDeprecationBadge => 'Будет удалена';

  @override
  String get browseFilterGenre => 'Жанр';

  @override
  String get browseFilterLength => 'Длительность';

  @override
  String get vndbLengthVeryShort => 'Очень короткая';

  @override
  String get vndbLengthShort => 'Короткая';

  @override
  String get vndbLengthMedium => 'Средняя';

  @override
  String get vndbLengthLong => 'Длинная';

  @override
  String get vndbLengthVeryLong => 'Очень длинная';

  @override
  String get browseFilterAnimeAdaptation => 'Аниме-адаптация';

  @override
  String get vndbHasAnimeAdaptation => 'Есть адаптация';

  @override
  String get tagPickerTitle => 'Выбор тэгов';

  @override
  String get tagPickerSearchHint => 'Поиск по тэгам';

  @override
  String get tagPickerShowSpoilers => 'Показать спойлерные';

  @override
  String get tagPickerShowAdult => 'Показать 18+';

  @override
  String get tagPickerRefresh => 'Обновить каталог';

  @override
  String get tagPickerEmpty => 'Тэги не найдены';

  @override
  String get studioLabel => 'Студия';

  @override
  String get studioPickerTitle => 'Выбор студии';

  @override
  String get studioPickerSearchHint => 'Поиск студий';

  @override
  String get studioPickerTypeToSearch => 'Введите название студии';

  @override
  String get studioPickerEmpty => 'Студии не найдены';

  @override
  String get studioFilterExclusiveHint =>
      'Пока выбрана студия, остальные фильтры и текст поиска не действуют';

  @override
  String filterBlockedBy(String filter) {
    return 'Недоступно, пока задан фильтр «$filter»';
  }

  @override
  String get clearAll => 'Очистить всё';

  @override
  String get browseFilterSeason => 'Сезон';

  @override
  String get browseFilterGameMode => 'Режим';

  @override
  String get browseFilterMinRating => 'Мин. рейтинг';

  @override
  String get browseFilterMinVotes => 'Мин. голосов';

  @override
  String get seasonWinter => 'Зима';

  @override
  String get seasonSpring => 'Весна';

  @override
  String get seasonSummer => 'Лето';

  @override
  String get seasonFall => 'Осень';

  @override
  String get animeFormatTv => 'TV';

  @override
  String get animeFormatMovie => 'Фильм';

  @override
  String get animeFormatOva => 'OVA';

  @override
  String get animeFormatOna => 'ONA';

  @override
  String get animeFormatSpecial => 'Спешл';

  @override
  String get animeFormatTvShort => 'TV Short';

  @override
  String get mangaStatusPublishing => 'Выходит';

  @override
  String get mangaStatusFinished => 'Завершена';

  @override
  String get mangaStatusNotYetPublished => 'Скоро';

  @override
  String get mangaStatusCancelled => 'Отменена';

  @override
  String get mangaStatusHiatus => 'Перерыв';

  @override
  String get gameModeSinglePlayer => 'Одиночная';

  @override
  String get gameModeMultiplayer => 'Мультиплеер';

  @override
  String get gameModeCoOperative => 'Кооператив';

  @override
  String get gameModeSplitScreen => 'Split screen';

  @override
  String get gameModeMmo => 'MMO';

  @override
  String get gameModeBattleRoyale => 'Battle Royale';

  @override
  String get languageEnglish => 'Английский';

  @override
  String get languageJapanese => 'Японский';

  @override
  String get languageKorean => 'Корейский';

  @override
  String get languageChinese => 'Китайский';

  @override
  String get languageFrench => 'Французский';

  @override
  String get languageSpanish => 'Испанский';

  @override
  String get languageGerman => 'Немецкий';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageItalian => 'Итальянский';

  @override
  String get languagePortuguese => 'Португальский';

  @override
  String get mangaFormatManhwa => 'Манхва';

  @override
  String get mangaFormatManhua => 'Маньхуа';

  @override
  String get mangaFormatOneShot => 'Ваншот';

  @override
  String get mangaFormatNovel => 'Роман';

  @override
  String get mangaFormatLightNovel => 'Ранобэ';

  @override
  String get browseFilterContentRating => 'Рейтинг контента';

  @override
  String get browseFilterDemographic => 'Демография';

  @override
  String get contentRatingSafe => 'Безопасный';

  @override
  String get contentRatingSuggestive => 'Намёки';

  @override
  String get contentRatingErotica => 'Эротика';

  @override
  String get contentRatingPornographic => 'Порнография';

  @override
  String get browseSortRelevance => 'Релевантность';

  @override
  String get browseSortPopular => 'Популярные';

  @override
  String get browseSortTopRated => 'Лучшие';

  @override
  String get browseSortNewest => 'Новинки';

  @override
  String get browseSortMostVoted => 'По голосам';

  @override
  String get browseSortMostRead => 'По прочтениям';

  @override
  String get browseSortTrending => 'В тренде';

  @override
  String get browseSortNameAsc => 'Название (А–Я)';

  @override
  String get browseSortNameDesc => 'Название (Я–А)';

  @override
  String get browseSortRecentlyUpdated => 'Недавно обновлённые';

  @override
  String get browseSortRecentlyAdded => 'Недавно добавленные';

  @override
  String get browseAnimeTypeSeries => 'Сериалы';

  @override
  String get browseAnimeTypeMovies => 'Фильмы';

  @override
  String get browseEmptyFilters => 'Выберите фильтр или выполните поиск';

  @override
  String get browseBackToBrowse => 'Назад к обзору';

  @override
  String get browseSortDisabledHint =>
      'Сортировка недоступна при текстовом поиске';

  @override
  String get animeStatusAiring => 'Выходит';

  @override
  String get animeStatusFinished => 'Завершено';

  @override
  String get animeStatusNotYetAired => 'Ещё не вышло';

  @override
  String get animeStatusCancelled => 'Отменено';

  @override
  String get typeToFilterHint => 'Фильтр...';

  @override
  String get appBarSearchHint => 'Начните печатать для поиска';

  @override
  String get appBarMetaSearchHint =>
      'Жанр, автор, студия… запятая = и, / = или';

  @override
  String get searchModeTooltip => 'Режим поиска';

  @override
  String get searchModeTitle => 'По названию';

  @override
  String get searchModeMeta => 'По описанию';

  @override
  String get insertLink => 'Вставить ссылку';

  @override
  String get linkText => 'Текст';

  @override
  String get linkHint => 'Гайд';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get markdownBold => 'Жирный';

  @override
  String get markdownItalic => 'Курсив';

  @override
  String get insert => 'Вставить';

  @override
  String get navTierLists => 'Тир-листы';

  @override
  String get tierListCreate => 'Новый тир-лист';

  @override
  String get tierListCreateFromCollection => 'Создать тир-лист';

  @override
  String get tierListNameHint => 'Название тир-листа';

  @override
  String get tierListScopeAll => 'Все тайтлы';

  @override
  String get tierListScopeCollection => 'Из коллекции';

  @override
  String tierListFromCollection(String name) {
    return 'Из: $name';
  }

  @override
  String tierListRankedCount(int count) {
    return '$count распределено';
  }

  @override
  String get tierListTitle => 'Тир-лист';

  @override
  String get tierListUnranked => 'Без тира';

  @override
  String get exportAsImage => 'Экспорт как изображение';

  @override
  String get tierListImageSaved => 'Тир-лист сохранён как изображение';

  @override
  String get tierListRename => 'Переименовать тир';

  @override
  String get tierListChangeColor => 'Изменить цвет';

  @override
  String get tierListMoveUp => 'Переместить выше';

  @override
  String get tierListMoveDown => 'Переместить ниже';

  @override
  String get tierListDeleteTier => 'Удалить тир';

  @override
  String get tierListAddTier => 'Добавить тир';

  @override
  String get tierListClearConfirm =>
      'Убрать все тайтлы из тиров? Они вернутся в «Без тира».';

  @override
  String get tierListDeleteConfirm => 'Удалить этот тир-лист?';

  @override
  String get tierListEmpty => 'Пока нет тир-листов';

  @override
  String get tierListEmptyHint =>
      'Нажмите + чтобы создать тир-лист и ранжировать\nтайтлы из ваших коллекций.';

  @override
  String get tierListAllRanked => 'Все тайтлы распределены!';

  @override
  String get tierListErrorEmptyName => 'Введите название тир-листа';

  @override
  String get tierListErrorNoCollection => 'Выберите коллекцию';

  @override
  String get collectionPickerFilter => 'Фильтр коллекций...';

  @override
  String get collectionPickerAlreadyAdded => '✓ Добавлено';

  @override
  String collectionPickerAlreadyInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Уже в $count коллекциях',
      few: 'Уже в $count коллекциях',
      one: 'Уже в $count коллекции',
    );
    return '$_temp0';
  }

  @override
  String get settingsSteamImport => 'Библиотека Steam';

  @override
  String get settingsSteamImportSubtitle => 'Импорт игр через Steam Web API';

  @override
  String get settingsIgdbImport => 'Список IGDB';

  @override
  String get settingsIgdbImportSubtitle =>
      'Импорт списка игр, выгруженного из IGDB (CSV)';

  @override
  String get igdbImportTitle => 'Импорт списка IGDB';

  @override
  String get igdbImportDescription =>
      'Выберите CSV-список, выгруженный из IGDB. Игры сопоставляются по их IGDB id; всё, чего в IGDB больше нет, попадает в вишлист.';

  @override
  String get igdbImportSelectCsvFile => 'Выбрать CSV-файл';

  @override
  String get igdbImportSelectCsvExport => 'Выберите CSV-выгрузку IGDB';

  @override
  String get igdbImportStatusLabel => 'Статус для импортируемых игр';

  @override
  String get igdbImportPlatformSelect => 'Выберите платформу';

  @override
  String get importIgdbRequired =>
      'Требуется подключение к IGDB. Сначала настройте API-ключи в Настройки → Учётные данные.';

  @override
  String get importing => 'Импорт…';

  @override
  String get igdbReasonNotFound => 'Не найдено в IGDB';

  @override
  String get steamImportTitle => 'Импорт библиотеки Steam';

  @override
  String get importIgdbMatchNote => 'Игры будут найдены в базе IGDB';

  @override
  String get steamImportApiKey => 'API ключ Steam';

  @override
  String get steamImportApiKeyHint =>
      'Бесплатный ключ: steamcommunity.com/dev/apikey';

  @override
  String get steamImportSteamId => 'Steam ID (64-бит)';

  @override
  String get steamImportSteamIdHint => 'Найти: steamidfinder.com';

  @override
  String get steamImportPublicWarning => 'Профиль Steam должен быть публичным';

  @override
  String get steamImportButton => 'Импортировать';

  @override
  String get steamImportFetchingLibrary => 'Загрузка библиотеки Steam...';

  @override
  String get steamImportMatching => 'Поиск игр в IGDB...';

  @override
  String steamImportLookingUp(String name) {
    return 'Ищем: $name';
  }

  @override
  String steamImportImported(int count) {
    return 'Импортировано: $count';
  }

  @override
  String steamImportWishlisted(int count) {
    return 'В вишлист: $count';
  }

  @override
  String importCustomSkipped(int count) {
    return 'Пропущено своих карточек: $count';
  }

  @override
  String steamImportUpdated(int count) {
    return 'Обновлено: $count';
  }

  @override
  String get importComplete => 'Импорт завершён!';

  @override
  String steamImportGamesImported(int count) {
    return 'Импортировано $count игр';
  }

  @override
  String steamImportWishlistedInIgdb(int count) {
    return '$count добавлено в вишлист';
  }

  @override
  String steamImportUpdatedDuplicates(int count) {
    return '$count обновлено (существующие)';
  }

  @override
  String get steamImportPlayedStatus => 'Сыгранные игры отмечены «В процессе»';

  @override
  String get steamImportPlaytimeComment =>
      'Время в игре сохранено в комментариях';

  @override
  String get openCollection => 'Открыть коллекцию';

  @override
  String get steamImportRememberCredentials => 'Запомнить данные';

  @override
  String get collectionListSortCreatedDate => 'Дата создания';

  @override
  String get collectionListSortAlphabeticalAZ => 'А → Я';

  @override
  String get collectionListSortAlphabeticalZA => 'Я → А';

  @override
  String get boardListSortType => 'Тип';

  @override
  String get boardListSortTierListsFirst => 'Сначала тир-листы';

  @override
  String get boardListSortMoodGridsFirst => 'Сначала mood-сетки';

  @override
  String boardListSortedBy(String label) {
    return 'Сортировка: $label';
  }

  @override
  String get collectionListViewGrid => 'Сетка';

  @override
  String get collectionListViewList => 'Список';

  @override
  String get collectionListViewTable => 'Таблица';

  @override
  String get collectionTableExternalRating => 'Внешний';

  @override
  String get collectionCopyToCollection => 'Копировать в коллекцию';

  @override
  String get duplicateAsCustom => 'Дублировать как свой тайтл';

  @override
  String get coverOverrideChange => 'Сменить обложку';

  @override
  String get coverOverrideReset => 'Вернуть оригинальную обложку';

  @override
  String get coverOverrideSaveFailed => 'Не удалось сохранить обложку';

  @override
  String get coverOverrideSetFromGallery => 'Сделать обложкой';

  @override
  String get coverPickerLoadFailed => 'Не удалось загрузить обложки';

  @override
  String get coverPickerEmpty => 'Обложек не нашлось';

  @override
  String get coverSourceIgdb => 'IGDB';

  @override
  String collectionItemCopiedTo(Object collection, Object name) {
    return '$name скопирован в $collection';
  }

  @override
  String collectionItemAlreadyInTarget(Object collection, Object name) {
    return '$name уже есть в $collection';
  }

  @override
  String get openInCollection => 'Открыть в коллекции';

  @override
  String get importResultTitle => 'Результаты импорта';

  @override
  String importResultComplete(String source) {
    return 'Импорт $source завершён!';
  }

  @override
  String importResultFailed(String source) {
    return 'Импорт $source не удался';
  }

  @override
  String get importResultImported => 'Импортировано';

  @override
  String get importResultWishlisted => 'В список желаний';

  @override
  String get importResultUpdated => 'Обновлено';

  @override
  String importResultErrors(int count) {
    return 'Ошибки ($count)';
  }

  @override
  String get importResultErrorsCopied => 'Ошибки скопированы';

  @override
  String importResultSkipped(int count) {
    return '$count пропущено';
  }

  @override
  String get importResultOpenCollection => 'Открыть коллекцию';

  @override
  String get importResultWishlistHint =>
      'Тайтлы, не найденные в базе данных, сохранены в Список желаний.';

  @override
  String get importResultSourceCollectionFile => 'Файл коллекции';

  @override
  String get settingsBrowseCollections => 'Каталог коллекций';

  @override
  String get settingsBrowseCollectionsSubtitle => 'Скачать готовые коллекции';

  @override
  String browseCollectionsSummary(int count, int items) {
    return '$count коллекций, $items тайтлов';
  }

  @override
  String get browseCollectionsSearch => 'Поиск коллекций...';

  @override
  String get browseCollectionsAllCategories => 'Все категории';

  @override
  String browseCollectionsItems(int count) {
    return '$count тайтлов';
  }

  @override
  String get browseCollectionsFormatLight => 'Лёгкий (нужны API-ключи)';

  @override
  String get browseCollectionsFormatFull => 'Полный (офлайн)';

  @override
  String get browseCollectionsDownloading => 'Загрузка...';

  @override
  String browseCollectionsImportSuccess(String name) {
    return 'Коллекция импортирована: $name';
  }

  @override
  String get browseCollectionsEmpty => 'Коллекции не найдены';

  @override
  String get browseCollectionsLoadError => 'Не удалось загрузить каталог';

  @override
  String get browseCollectionsImportTarget => 'Импортировать в';

  @override
  String get browseCollectionsNewCollection => 'Новую коллекцию';

  @override
  String get browseCollectionsExistingCollection => 'Существующую коллекцию';

  @override
  String get noCollectionsYet => 'Коллекций пока нет';

  @override
  String get settingsRaImport => 'RetroAchievements';

  @override
  String get settingsRaImportSubtitle => 'Импорт игр из RetroAchievements';

  @override
  String get raImportTitle => 'Импорт RetroAchievements';

  @override
  String get raGetApiKey =>
      'Получите ключ на retroachievements.org/controlpanel.php';

  @override
  String get raImportOptionWishlist => 'Добавить ненайденные в Список желаний';

  @override
  String get raImportFetchingLibrary => 'Загрузка библиотеки RA...';

  @override
  String get raImportSearchingIgdb => 'Поиск игр на IGDB...';

  @override
  String raImportMatching(String title) {
    return 'Сопоставление: $title';
  }

  @override
  String raImportAdded(int count) {
    return 'Добавлено: $count';
  }

  @override
  String raImportUpdated(int count) {
    return 'Обновлено: $count';
  }

  @override
  String raImportToWishlist(int count) {
    return 'В вишлист: $count';
  }

  @override
  String raConnectionFailed(String error) {
    return 'Ошибка подключения: $error';
  }

  @override
  String raProfilePoints(int points) {
    return '$points очков';
  }

  @override
  String raProfileMemberSince(String date) {
    return 'Участник с $date';
  }

  @override
  String get raRefresh => 'Обновить достижения';

  @override
  String get raOpenOnRa => 'Открыть на RA ↗';

  @override
  String get raHardcore => 'Хардкор';

  @override
  String get raCompletion => 'Прохождение';

  @override
  String get raRecentUnlocks => 'Недавние разблокировки';

  @override
  String get raUpNext => 'Следующие';

  @override
  String raViewAll(int count) {
    return 'Все $count достижений →';
  }

  @override
  String get raMastered => 'Mastered';

  @override
  String get raHardcoreMastered => 'Hardcore Mastered';

  @override
  String get raBeaten => 'Beaten';

  @override
  String get raBeatenSoftcore => 'Beaten Softcore';

  @override
  String get raHardcoreBeaten => 'Hardcore Beaten';

  @override
  String get raYesterday => 'Вчера';

  @override
  String raDaysAgo(int days) {
    return '$daysд назад';
  }

  @override
  String get raPoints => 'очк';

  @override
  String get raAchievements => 'ач';

  @override
  String get raMissable => 'MISSABLE';

  @override
  String get raFilterEarned => 'Получено';

  @override
  String get raFilterLocked => 'Закрыто';

  @override
  String get raFilterMissable => 'Missable';

  @override
  String get raFilterProgression => 'Сюжет';

  @override
  String get raFilterWinCondition => 'Для прохождения';

  @override
  String get raBeatenProgress => 'Прогресс прохождения';

  @override
  String get raStatsAchievements => 'достижений';

  @override
  String get raStatsWorth => 'на';

  @override
  String get raStatsPoints => 'очков';

  @override
  String get raStatsUnlocked => 'Получено';

  @override
  String get copyAsText => 'Копировать как текст…';

  @override
  String copiedToClipboard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скопировано $count тайтлов',
      few: 'Скопировано $count тайтла',
      one: 'Скопирован 1 тайтл',
    );
    return '$_temp0';
  }

  @override
  String get template => 'Шаблон';

  @override
  String get textExportTokens => 'Токены';

  @override
  String get textExportSortBy => 'Сортировка';

  @override
  String get textExportSortCurrent => 'Текущий порядок';

  @override
  String get textExportSortName => 'Название А→Я';

  @override
  String get textExportSortYear => 'Год ↓';

  @override
  String get textExportSortAdded => 'Дата добавления ↓';

  @override
  String get textExportEmptyTemplate => 'Шаблон пустой';

  @override
  String get filtersClear => 'Сбросить';

  @override
  String get collectionTableColumns => 'Колонки';

  @override
  String get tableFilterHint => 'Все правила действуют одновременно (И).';

  @override
  String get tableFilterAddRule => 'Добавить правило';

  @override
  String get tableFilterCondContains => 'Содержит';

  @override
  String get tableFilterCondEquals => 'Равно';

  @override
  String get tableFilterCondStartsWith => 'Начинается с';

  @override
  String get tableFilterCondEndsWith => 'Заканчивается на';

  @override
  String get tableFilterCondAtLeast => 'Не меньше (≥)';

  @override
  String get tableFilterCondAtMost => 'Не больше (≤)';

  @override
  String get profiles => 'Профили приложения';

  @override
  String currentProfile(String name) {
    return 'Текущий: $name';
  }

  @override
  String get switchProfile => 'Сменить профиль';

  @override
  String get addProfile => 'Добавить профиль';

  @override
  String get createProfile => 'Создать профиль';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get deleteProfile => 'Удалить профиль';

  @override
  String deleteProfileConfirm(String name) {
    return 'Удалить профиль $name? Все коллекции, вишлист и настройки будут удалены. Это действие нельзя отменить.';
  }

  @override
  String get cannotDeleteLastProfile => 'Нельзя удалить последний профиль';

  @override
  String get profileName => 'Имя';

  @override
  String get whoIsPlayingToday => 'Кто сегодня играет?';

  @override
  String get dontAskAgain => 'Не спрашивать снова';

  @override
  String profileStats(int collections, int items) {
    String _temp0 = intl.Intl.pluralLogic(
      collections,
      locale: localeName,
      other: '$collections коллекций',
      few: '$collections коллекции',
      one: '1 коллекция',
    );
    String _temp1 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: '$items тайтлов',
      few: '$items тайтла',
      one: '1 тайтл',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get switchingProfile => 'Переключение профиля…';

  @override
  String get appWillRestart =>
      'Приложение перезапустится для применения изменений.';

  @override
  String get profileCreated => 'Профиль создан';

  @override
  String get profileDeleted => 'Профиль удалён';

  @override
  String get settingsIntegrations => 'Интеграции';

  @override
  String get settingsTabProfile => 'Профиль';

  @override
  String get settingsTabData => 'Данные';

  @override
  String get settingsAppearanceThemeLanguage => 'Тема и язык';

  @override
  String get settingsAppearanceLibrary => 'Библиотека';

  @override
  String get settingsAppearanceScale => 'Масштаб';

  @override
  String get settingsKodiSubtitle => 'Синхронизация просмотров с Kodi';

  @override
  String get settingsOn => 'Вкл.';

  @override
  String get kodiConnectionTitle => 'Подключение';

  @override
  String get kodiConnectionSubtitle =>
      'Kodi HTTP JSON-RPC (Настройки → Службы → Управление)';

  @override
  String get kodiHost => 'Хост';

  @override
  String get kodiPort => 'Порт';

  @override
  String get kodiPassword => 'Пароль';

  @override
  String get kodiPasswordHint => 'Введите пароль';

  @override
  String get kodiTestConnection => 'Проверить подключение';

  @override
  String get kodiConnecting => 'Подключение…';

  @override
  String get kodiPingFailed => 'Ping не прошёл — неожиданный ответ';

  @override
  String kodiConnectedTo(String version, String name) {
    return 'Kodi $version «$name»';
  }

  @override
  String get kodiSyncTitle => 'Синхронизация';

  @override
  String get kodiTargetCollectionSubtitle => 'Все фильмы из Kodi попадут сюда';

  @override
  String get kodiTargetNotSelected => 'Не выбрана';

  @override
  String kodiTargetDeletedLabel(int id) {
    return 'Удалена (#$id)';
  }

  @override
  String get kodiEnableSync => 'Включить синхронизацию Kodi';

  @override
  String get kodiEnableSyncActiveSubtitle =>
      'Работает, пока запущено приложение';

  @override
  String get kodiEnableSyncDisabledSubtitle =>
      'Сначала выберите целевую коллекцию';

  @override
  String get kodiSyncInterval => 'Интервал синхронизации';

  @override
  String get kodiCreateSubCollections =>
      'Создавать подколлекции из наборов Kodi';

  @override
  String get kodiCreateSubCollectionsSubtitle =>
      'Например, «Harry Potter Collection (kodi)»';

  @override
  String get kodiImportRatings => 'Импортировать оценки из Kodi';

  @override
  String get kodiImportRatingsSubtitle => 'Переносить userrating Kodi (1–10)';

  @override
  String get kodiCollectionLibraryName => 'Библиотека Kodi';

  @override
  String kodiCollectionCreated(String name) {
    return 'Создана «$name»';
  }

  @override
  String get kodiTargetDeletedSnack =>
      'Целевая коллекция удалена — синхронизация остановлена';

  @override
  String get kodiSyncStatus => 'Статус синхронизации';

  @override
  String get kodiSyncRunning => 'Активна';

  @override
  String get kodiSyncStopped => 'Остановлена';

  @override
  String get kodiLastSyncNever => 'Никогда';

  @override
  String get kodiClearLastSync => 'Сбросить метку последней синхронизации';

  @override
  String get kodiClearLastSyncSubtitle =>
      'При следующей синхронизации подтянутся все просмотренные';

  @override
  String get kodiLastSyncCleared => 'Метка последней синхронизации сброшена';

  @override
  String kodiRequestLog(int count) {
    return 'Лог запросов ($count)';
  }

  @override
  String get kodiCopyLog => 'Скопировать лог';

  @override
  String get kodiLogCopied => 'Лог скопирован';

  @override
  String get kodiClearLog => 'Очистить лог';

  @override
  String get kodiNoRequests => 'Запросов пока нет';

  @override
  String get kodiRawJsonRpc => 'Сырой JSON-RPC';

  @override
  String get kodiMethod => 'Метод';

  @override
  String get kodiParams => 'Параметры (JSON)';

  @override
  String get kodiSend => 'Отправить';

  @override
  String get kodiCopyToClipboard => 'Скопировать в буфер';

  @override
  String get kodiCopiedToClipboard => 'Скопировано в буфер';

  @override
  String get kodiParamsNotObject =>
      'Ошибка: параметры должны быть JSON-объектом';

  @override
  String kodiJsonParseError(String message) {
    return 'Ошибка JSON: $message';
  }

  @override
  String kodiRawError(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get settingsMalImport => 'MyAnimeList';

  @override
  String get settingsMalImportSubtitle => 'Импорт списков аниме и манги из XML';

  @override
  String get malImportTitle => 'Импорт MyAnimeList';

  @override
  String get malImportSubtitle => 'Аниме и манга будут сматчены с AniList';

  @override
  String get malImportPickFiles => 'Добавить XML-файл';

  @override
  String get malImportFilesHint =>
      'Выгрузите XML на myanimelist.net/panel.php?go=export';

  @override
  String get importAnimeList => 'Список аниме';

  @override
  String get importMangaList => 'Список манги';

  @override
  String malImportEntriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записей',
      few: '$count записи',
      one: '1 запись',
    );
    return '$_temp0';
  }

  @override
  String get malImportReadingFiles => 'Чтение файлов...';

  @override
  String get malImportResolvingAnime => 'Резолвинг аниме на AniList';

  @override
  String get malImportResolvingManga => 'Резолвинг манги на AniList';

  @override
  String malImportWishlisted(int count) {
    return 'В вишлист: $count';
  }

  @override
  String get malImportOverwriteExisting => 'Перезаписывать существующие';

  @override
  String get malImportOverwriteExistingHint =>
      'Если выключено — записи, уже добавленные в коллекцию, не трогаются: ваш статус, оценка, прогресс, даты и заметки сохраняются. Новые записи всё равно импортируются.';

  @override
  String malImportFailedLookup(int count) {
    return 'Пропущено: $count (AniList недоступен)';
  }

  @override
  String malImportRateLimitWait(int seconds, int attempt, int max) {
    return 'Лимит AniList достигнут — ждём $seconds сек (попытка $attempt/$max)';
  }

  @override
  String malImportInvalidFile(String error) {
    return 'Не удалось распарсить XML: $error';
  }

  @override
  String malImportFilePicked(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записей',
      few: '$count записи',
      one: '1 запись',
    );
    return 'Выбрано: $kind ($_temp0)';
  }

  @override
  String get settingsAniListImport => 'AniList';

  @override
  String get settingsAniListImportSubtitle =>
      'Импорт списков аниме и манги по публичному имени';

  @override
  String get settingsHardcoverImportSubtitle =>
      'Импорт библиотеки книг с hardcover.app по имени пользователя';

  @override
  String get hardcoverImportTitle => 'Импорт Hardcover';

  @override
  String get hardcoverImportSubtitle =>
      'Загружает библиотеку пользователя с hardcover.app — публичную часть у других, свою целиком';

  @override
  String get hardcoverImportTokenMissing =>
      'Токен Hardcover API не задан. Добавьте его в Настройки → API-ключи.';

  @override
  String get aniListImportTitle => 'Импорт из AniList';

  @override
  String get aniListImportSubtitle =>
      'Тянет публичные списки с anilist.co — авторизация не нужна';

  @override
  String get aniListImportUsername => 'Имя пользователя AniList';

  @override
  String get aniListImportInclude => 'Что импортировать';

  @override
  String get aniListImportModeOverwriteSubtitle =>
      'Обновить прогресс, статус и даты из AniList';

  @override
  String aniListImportNewCollectionDefault(String username) {
    return 'AniList Import — $username';
  }

  @override
  String get aniListImportFetchingAnime => 'Получаем список аниме...';

  @override
  String get aniListImportFetchingManga => 'Получаем список манги...';

  @override
  String aniListImportUserNotFound(String username) {
    return 'Пользователь AniList «$username» не найден';
  }

  @override
  String aniListImportPrivateProfile(String username) {
    return 'Профиль AniList «$username» приватный';
  }

  @override
  String get settingsCustomCardsImport => 'Кастомные карточки';

  @override
  String get settingsCustomCardsImportSubtitle =>
      'Импорт карточек из JSON или CSV файла';

  @override
  String get customImportTitle => 'Импорт кастомных карточек';

  @override
  String get customImportDescription =>
      'Загрузите JSON или CSV, подготовленный вашим скриптом или парсером. Каждая строка становится своей карточкой, а при включённом поиске в источниках - настоящей. Скачайте шаблон, чтобы увидеть все поддерживаемые поля и значения.';

  @override
  String get customImportSelectFile => 'Выбрать JSON/CSV файл';

  @override
  String get customImportCsvTemplate => 'Шаблон CSV';

  @override
  String get customImportJsonTemplate => 'Шаблон JSON';

  @override
  String get customImportTemplateSaved => 'Шаблон сохранён';

  @override
  String get customImportPreviewButton => 'Предпросмотр и импорт';

  @override
  String get customImportPreviewTitle => 'Предпросмотр импорта';

  @override
  String customImportSummary(int valid, int errors, int duplicates) {
    return 'Распознано $valid · Ошибок $errors · Дублей $duplicates';
  }

  @override
  String get customImportSelectNone => 'Снять все';

  @override
  String customImportSelectedCount(int selected, int total) {
    return 'Выбрано $selected из $total';
  }

  @override
  String get customImportDuplicate => 'Дубль — уже есть в коллекции';

  @override
  String customImportRowLabel(int index) {
    return 'Строка $index';
  }

  @override
  String get customImportStart => 'Импортировать отмеченные';

  @override
  String get customImportImporting => 'Импорт кастомных карточек...';

  @override
  String get customImportErrorEmptyFile => 'Файл пуст';

  @override
  String get customImportErrorInvalidJson =>
      'Битый JSON — файл не удалось разобрать';

  @override
  String get customImportErrorMissingColumns =>
      'В CSV должны быть колонки \"title\" и \"type\"';

  @override
  String get customImportIssueNotAnObject => 'Не JSON-объект';

  @override
  String get customImportIssueMissingTitle => 'Нет \"title\"';

  @override
  String get customImportIssueMissingType => 'Нет \"type\"';

  @override
  String customImportIssueUnknownType(String value) {
    return 'Неизвестный тип: $value';
  }

  @override
  String customImportIssueInvalidNumber(String field, String value) {
    return 'Неверное значение в \"$field\": $value';
  }

  @override
  String customImportIssueUnknownStatus(String value) {
    return 'Неизвестный статус: $value';
  }

  @override
  String customImportIssueUnknownFormat(String value) {
    return 'Неизвестный формат: $value';
  }

  @override
  String get customImportIssueFormatNotApplicable =>
      '\"format\" только для манги и аниме';

  @override
  String get customImportIssueInvalidCover =>
      '\"cover\" должен быть http(s) URL';

  @override
  String customImportIssueInvalidDate(String field, String value) {
    return 'Неверная дата в \"$field\": $value (нужен формат YYYY-MM-DD)';
  }

  @override
  String customImportIssueInvalidBool(String value) {
    return '\"favorite\" должен быть true/false: $value';
  }

  @override
  String get moodGridCreate => 'Создать mood-сетку';

  @override
  String get moodGridCreateTitle => 'Новая mood-сетка';

  @override
  String get moodGridPresetAboutMe => 'About Me: Tonkatsu Box';

  @override
  String get moodGridPresetAboutMeSubtitle =>
      '1×5 — любимая игра, фильм, сериал, аниме, манга';

  @override
  String get moodGridPresetBlank => 'Пустая';

  @override
  String get moodGridPresetBlankSubtitle => 'Пустая сетка нужного размера';

  @override
  String get moodGridRows => 'Строк';

  @override
  String get moodGridBadge => 'Mood-сетка';

  @override
  String get moodGridDeleteTitle => 'Удалить сетку?';

  @override
  String get moodGridDeleteMessage =>
      'Сетка будет удалена. Действие нельзя отменить.';

  @override
  String get moodGridAddRow => 'Добавить строку';

  @override
  String get moodGridRemoveRow => 'Убрать строку';

  @override
  String get moodGridAddCol => 'Добавить колонку';

  @override
  String get moodGridRemoveCol => 'Убрать колонку';

  @override
  String get moodGridShrinkTitle => 'Уменьшить сетку?';

  @override
  String get moodGridShrinkMessage =>
      'Ячейки за пределами новых размеров будут удалены.';

  @override
  String get moodGridShrinkConfirm => 'Уменьшить';

  @override
  String get moodGridEditLabel => 'Изменить подпись';

  @override
  String get moodGridLabelHint => 'Название категории';

  @override
  String get moodGridPickItem => 'Выбрать элемент';

  @override
  String get moodGridReplaceItem => 'Заменить элемент';

  @override
  String get moodGridClearItem => 'Убрать элемент';

  @override
  String get moodGridCaptionTemplate => 'Подписи строк';

  @override
  String get moodGridCaptionTemplateHint =>
      'Шаблон применяется к каждой ячейке. Доступные токены: name, year, genre, rating.';

  @override
  String get moodGridCellLabelTemplate => 'Подписи ячеек';

  @override
  String get moodGridCellSize => 'Размер';

  @override
  String get collection => 'Коллекция';

  @override
  String get moodGridPickerAllCollections => 'Все коллекции';

  @override
  String get moodGridPickerSearchHint => 'Поиск по названию';

  @override
  String get moodGridPickerEmpty => 'Нет элементов';

  @override
  String get screenScraperSection => 'ScreenScraper API';

  @override
  String get screenScraperSourceDesc =>
      'Метаданные игр + медиа (обложки, скриншоты, арт)';

  @override
  String get screenScraperDevCredsHint =>
      'Креды разработчика (devid / devpassword). Сервер подписывает ими каждый запрос; без них ScreenScraper отказывает.';

  @override
  String get screenScraperDevIdLabel => 'devid';

  @override
  String get screenScraperDevIdPlaceholder => 'ID разработчика ScreenScraper';

  @override
  String get screenScraperDevPasswordLabel => 'devpassword';

  @override
  String get screenScraperDevPasswordPlaceholder =>
      'Пароль разработчика ScreenScraper';

  @override
  String get screenScraperUserCredsHint =>
      'Пользовательские креды (ssid / sspassword). Квота персональная.';

  @override
  String get screenScraperSsidLabel => 'ssid';

  @override
  String get screenScraperSsidPlaceholder => 'Ваш логин ScreenScraper';

  @override
  String get screenScraperSspasswordLabel => 'sspassword';

  @override
  String get screenScraperSspasswordPlaceholder => 'Ваш пароль ScreenScraper';

  @override
  String get screenScraperCheckQuota => 'Проверить квоту';

  @override
  String get screenScraperRequestsToday => 'Запросов сегодня';

  @override
  String get screenScraperPerMinLimit => 'Лимит в минуту';

  @override
  String get screenScraperParallelThreads => 'Параллельные потоки';

  @override
  String get screenScraperAccountLevel => 'Уровень аккаунта';

  @override
  String get screenScraperGalleryTitle => 'Медиа ScreenScraper';

  @override
  String get screenScraperScreenshotsTitle => 'Скриншоты';

  @override
  String get screenScraperLoading => 'Загружаем медиа ScreenScraper…';

  @override
  String screenScraperError(String message) {
    return 'Ошибка ScreenScraper: $message';
  }

  @override
  String get screenScraperMediaBox => 'Обложка';

  @override
  String get screenScraperMediaBoxBack => 'Обложка (зад)';

  @override
  String get screenScraperMediaBox3D => 'Обложка 3D';

  @override
  String get screenScraperMediaWheel => 'Логотип';

  @override
  String get screenScraperMediaMarquee => 'Маркиза';

  @override
  String get screenScraperMediaTitle => 'Заставка';

  @override
  String get screenScraperMediaScreenshot => 'Скриншот';

  @override
  String get screenScraperMediaFanart => 'Фан-арт';

  @override
  String get screenScraperMediaMix => 'Микс';

  @override
  String get genreCloudTitle => 'Облако жанров';

  @override
  String get showcaseTitle => 'Витрина';

  @override
  String get showcaseHint => 'Что выходит сейчас и что смотрят';

  @override
  String get showcaseGroupAiring => 'Сейчас выходит';

  @override
  String get showcaseGroupPopular => 'Популярное';

  @override
  String get showcaseAnimeThisSeason => 'Аниме этого сезона';

  @override
  String get showcaseAnimeNextSeason => 'Аниме следующего сезона';

  @override
  String get showcaseNowPlaying => 'Сейчас в кино';

  @override
  String get showcaseUpcomingMovies => 'Скоро в кино';

  @override
  String get showcaseTvEpisodesThisWeek => 'Новые серии на неделе';

  @override
  String get showcaseUpcomingGames => 'Ближайшие релизы игр';

  @override
  String get showcaseTrendingMovies => 'Фильмы в тренде';

  @override
  String get showcaseTrendingTvShows => 'Сериалы в тренде';

  @override
  String get showcasePopularAnime => 'Популярное аниме';

  @override
  String get showcaseSettingsTitle => 'Настроить витрину';

  @override
  String get showcaseSettingsHint => 'Выберите, какие ряды показывать';

  @override
  String get showcaseResetDefault => 'По умолчанию';

  @override
  String get showcaseAlreadyInCollection => 'Уже в коллекции';

  @override
  String get showcaseShowWithBadge => 'Показывать с отметкой';

  @override
  String get showcaseHideCompletely => 'Скрывать';

  @override
  String get showcaseRowError => 'Не удалось загрузить ряд';

  @override
  String showcaseRetryIn(int seconds) {
    return 'Лимит запросов, повтор через $seconds с';
  }

  @override
  String get showcaseAllRowsHidden =>
      'Все ряды скрыты. Включите нужные в настройках витрины.';

  @override
  String showcaseEpisodeShort(int number) {
    return 'Серия $number';
  }

  @override
  String showcaseSeasonEpisodeShort(int season, int episode) {
    return 'S${season}E$episode';
  }

  @override
  String showcaseCountdownIn(String countdown) {
    return 'через $countdown';
  }

  @override
  String showcaseCountdownDaysHours(int days, int hours) {
    return '$daysд $hoursч';
  }

  @override
  String showcaseCountdownHoursMinutes(int hours, int minutes) {
    return '$hoursч $minutesм';
  }

  @override
  String showcaseCountdownMinutes(int minutes) {
    return '$minutesм';
  }

  @override
  String showcaseCountdownDays(int days) {
    return '$daysд';
  }

  @override
  String get showcaseOutNow => 'Уже вышло';

  @override
  String get showcasePremiere => 'Премьера';

  @override
  String get showcaseRelease => 'Релиз';

  @override
  String showcaseEpisodesCount(int count) {
    return '$count сер.';
  }

  @override
  String get showcaseViewList => 'Список';

  @override
  String get showcaseViewByDay => 'По датам';

  @override
  String get showcaseViewByWeekday => 'По дням недели';

  @override
  String get showcaseViewByWeek => 'По неделям';

  @override
  String get showcaseDateTba => 'Дата не объявлена';

  @override
  String showcaseShowAll(int count) {
    return 'Показать все ($count)';
  }

  @override
  String get personalizationTitle => 'Персонализация';

  @override
  String get personalizationStatsHint => 'Ваша библиотека в цифрах';

  @override
  String get personalizationRecommendationsHint =>
      'По тому, что вы прошли, досмотрели и оценили';

  @override
  String get likesTitle => 'Лайки, заметки, повторы';

  @override
  String get personalizationLikesHint =>
      'Отмеченные серии и главы, пересмотренные тайтлы';

  @override
  String get likesEmptyTitle => 'Пока ничего не отмечено';

  @override
  String get likesEmptyBody =>
      'Поставьте сердечко на серию или напишите заметку в трекере тайтла, и они появятся здесь.';

  @override
  String get likesNoMatches => 'Под фильтр ничего не попало';

  @override
  String likesTrackWithDisc(int track, int disc) {
    return 'Трек $track · Диск $disc';
  }

  @override
  String likesMarkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отметки',
      many: '$count отметок',
      few: '$count отметки',
      one: '1 отметка',
    );
    return '$_temp0';
  }

  @override
  String get likesSectionRewatch => 'Повторы';

  @override
  String get likesSectionMarks => 'Лайки и заметки';

  @override
  String get likesRewatchFilter => 'С повторами';

  @override
  String likesRewatchTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повтора',
      many: '$count повторов',
      few: '$count повтора',
      one: '1 повтор',
    );
    return '$_temp0';
  }

  @override
  String get genreCloudEmpty => 'Пока нет жанров';

  @override
  String get genreCloudEmptyHint =>
      'Добавьте элементы с жанрами, чтобы построить облако';

  @override
  String get genreCloudExportImage => 'Сохранить картинкой';

  @override
  String get genreCloudExportFailed => 'Не удалось сохранить картинку';

  @override
  String get genreCloudResetView => 'Сбросить вид';

  @override
  String genreCloudHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'скрыто $count (не поместились)',
      many: 'скрыто $count (не поместились)',
      few: 'скрыто $count (не поместились)',
      one: 'скрыто $count (не поместилось)',
    );
    return '$_temp0';
  }

  @override
  String get facetPlatform => 'Платформы';

  @override
  String get facetDecade => 'Десятилетия';

  @override
  String get recommendationsEmpty => 'Пока нет рекомендаций';

  @override
  String get recommendationsEmptyHint =>
      'Заверши и оцени фильмы или сериалы, чтобы получить персональные подборки';

  @override
  String get recommendationsNoCandidates => 'Ничего не нашлось';

  @override
  String get recommendationsNoCandidatesHint =>
      'Не удалось ничего подобрать прямо сейчас. Попробуй позже';

  @override
  String get recommendationsNoApiKey => 'Нужен ключ TMDB API';

  @override
  String get recommendationsNoApiKeyHint =>
      'Добавь ключ TMDB API в настройках, чтобы получать рекомендации';

  @override
  String get recommendationsBecauseLabel => 'Потому что тебе понравилось';

  @override
  String recommendationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подборок',
      many: '$count подборок',
      few: '$count подборки',
      one: '$count подборка',
    );
    return '$_temp0';
  }

  @override
  String get itemMarkLike => 'Нравится';

  @override
  String get itemMarkNote => 'Заметка';

  @override
  String get seasonRate => 'Оценить сезон';

  @override
  String get seasonRatingLabel => 'Оценка сезона';

  @override
  String get itemMarkNoteHint => 'Напишите заметку…';

  @override
  String get itemMarkSectionTitle => 'Заметки и лайки';

  @override
  String get itemMarkAdd => 'Добавить пометку';

  @override
  String get itemMarkEmpty => 'Пометок пока нет';

  @override
  String get itemMarkNumber => 'Номер';

  @override
  String get itemMarkNumberHint => 'например, 12';

  @override
  String get itemMarkNumberHelper => 'Обязательно для сохранения';

  @override
  String get itemMarkCustomType => 'Свой тип';

  @override
  String get itemMarkFilterLiked => 'Лайкнутые';

  @override
  String get itemMarkFilterCommented => 'С заметками';

  @override
  String itemMarkUnitLabel(String type, int number) {
    return '$type $number';
  }

  @override
  String itemMarkEpisodeShort(int season, int episode) {
    return 'S$season·E$episode';
  }

  @override
  String get unitEpisode => 'Серия';

  @override
  String get unitSeason => 'Сезон';

  @override
  String get unitChapter => 'Глава';

  @override
  String get unitVolume => 'Том';

  @override
  String get unitPage => 'Страница';

  @override
  String get unitPart => 'Часть';

  @override
  String get unitTrack => 'Трек';

  @override
  String get unitIssue => 'Выпуск';

  @override
  String get progressStoppedAt => 'Остановился на';

  @override
  String get cardLinkCopy => 'Скопировать ссылку на карточку';

  @override
  String get cardLinkCopied => 'Ссылка на карточку скопирована';

  @override
  String get cardLinkNotFound => 'Карточка не найдена';

  @override
  String get cardLinkSearchTitle => 'Ссылка на карточку';

  @override
  String get cardLinkSearchHint => 'Поиск карточек';

  @override
  String get shortcutsDialogTitle => 'Клавиатурные сочетания';

  @override
  String get shortcutsGroupNavigation => 'Навигация';

  @override
  String get shortcutSwitchTab => 'Переключить таб';

  @override
  String get shortcutNextTab => 'Следующий таб';

  @override
  String get shortcutPreviousTab => 'Предыдущий таб';

  @override
  String get shortcutThisHelp => 'Эта справка';

  @override
  String get shortcutZoomIn => 'Увеличить масштаб';

  @override
  String get shortcutZoomOut => 'Уменьшить масштаб';

  @override
  String get shortcutZoomReset => 'Сбросить масштаб';

  @override
  String get shortcutCreateCollection => 'Создать коллекцию';

  @override
  String get shortcutImportCollection => 'Импорт коллекции';

  @override
  String get shortcutToggleView => 'Переключить вид';

  @override
  String get shortcutDeleteCollection => 'Удалить коллекцию';

  @override
  String get shortcutRenameCollection => 'Переименовать коллекцию';

  @override
  String get shortcutAddItems => 'Добавить элементы';

  @override
  String get shortcutExportCollection => 'Экспорт коллекции';

  @override
  String get shortcutImportIntoCollection => 'Импорт в коллекцию';

  @override
  String get shortcutToggleBoard => 'Переключить Board/Canvas';

  @override
  String get shortcutDeleteItem => 'Удалить элемент';

  @override
  String get shortcutMoveItem => 'Переместить элемент';

  @override
  String get shortcutsGroupItemDetail => 'Деталь элемента';

  @override
  String get shortcutLockCanvas => 'Lock/Unlock канвас';

  @override
  String get shortcutMoveToCollection => 'Переместить в коллекцию';

  @override
  String get shortcutSetRating => 'Установить рейтинг';

  @override
  String get shortcutResetRating => 'Сбросить рейтинг';

  @override
  String get shortcutsGroupTierLists => 'Тир-листы';

  @override
  String get shortcutCreateTierList => 'Создать тир-лист';

  @override
  String get shortcutOpenTierList => 'Открыть тир-лист';

  @override
  String get shortcutDeleteTierList => 'Удалить тир-лист';

  @override
  String get shortcutsGroupTierList => 'Тир-лист';

  @override
  String get shortcutAddItem => 'Добавить элемент';

  @override
  String get shortcutToggleCompleted => 'Показать/скрыть выполненные';

  @override
  String get shortcutClearCompleted => 'Очистить выполненные';

  @override
  String get shortcutFocusSearchField => 'Фокус в поле поиска';

  @override
  String get debugKeyEvents => 'Кнопки (key events)';

  @override
  String get settingsGamepadDebugSubtitle => 'Снять коды кнопок контроллера';

  @override
  String get statsTabTitle => 'Статистика';

  @override
  String get statsPeriodAllTime => 'Всё время';

  @override
  String statsLede(String items) {
    return 'Всего $items элементов в вашей коллекции';
  }

  @override
  String get statsMetricMoviesWatched => 'фильмов просмотрено';

  @override
  String get statsMetricMangaChapters => 'глав манги';

  @override
  String get statsMetricBookPages => 'страниц книг';

  @override
  String get statsMetricTracks => 'треков прослушано';

  @override
  String get statsMetricEpisodes => 'эпизодов';

  @override
  String get statsMetricHours => 'просмотрено и наиграно';

  @override
  String get statsMetricAvgRating => 'средняя оценка';

  @override
  String get statsMetricReplays => 'повторов';

  @override
  String get statsMetricLikedUnits => 'лайкнутых эпизодов';

  @override
  String statsHoursBreakdown(String manual, String tracker, String estimated) {
    return 'часы: вручную $manual · трекеры $tracker · оценка $estimated';
  }

  @override
  String get statsMonthsTitle => 'Год по месяцам';

  @override
  String get statsMonthsTitleAllTime => 'Этот год по месяцам';

  @override
  String get statsMonthsHint => 'обложка — лучший тайтл месяца по вашей оценке';

  @override
  String get statsPeakLabel => 'пик';

  @override
  String statsMonthCounts(int items, int episodes) {
    return '$items доб. · $episodes эп.';
  }

  @override
  String get statsVersusTitle => 'Лучшее и худшее';

  @override
  String get statsVersusHint => 'по вашим оценкам';

  @override
  String get statsBest => 'Лучшее';

  @override
  String get statsWorst => 'Худшее';

  @override
  String statsPlatformsSummary(String hours, int games) {
    return '$hours · $games игр';
  }

  @override
  String get statsPlatformNone => 'Без платформы';

  @override
  String statsPlatformsShowAll(int count) {
    return 'Показать все ($count)';
  }

  @override
  String get statsPlatformsCollapse => 'Свернуть';

  @override
  String get statsHoursUnit => 'ч';

  @override
  String get statsTypesTitle => 'По типам медиа';

  @override
  String get statsTypesHint => 'живая разбивка по статусам для каждого типа';

  @override
  String statsCompletedPercent(int percent) {
    return '$percent% завершено';
  }

  @override
  String get statsPlatformMostPlayed => 'больше всего наиграно';

  @override
  String get statsFormatsHint => 'формат — из данных источника';

  @override
  String get statsSubgenresTitle => 'Сабжанры и теги';

  @override
  String get statsSubgenresHint => 'теги источника показаны по типам';

  @override
  String get statsCrowdTitle => 'Я против всех';

  @override
  String get statsCrowdHint =>
      'где моя оценка сильнее всего расходится с источником';

  @override
  String get statsCrowdHigher => 'Я оцениваю выше';

  @override
  String get statsCrowdLower => 'Я оцениваю ниже';

  @override
  String get statsCrowdMyRating => 'моя оценка';

  @override
  String get statsCrowdSource => 'источник';

  @override
  String get statsTopTitle => 'Топ по оценке';

  @override
  String statsTopHint(int count) {
    return '$count лучших';
  }

  @override
  String get statsEmptyTitle => 'Статистики пока нет';

  @override
  String get statsEmptyBody =>
      'Добавьте элементы в библиотеку — и здесь появятся цифры.';

  @override
  String get statsExportTitle => 'Экспорт карточки';

  @override
  String get statsExportFailed => 'Не удалось сохранить изображение';

  @override
  String statsShareTitleYear(int year) {
    return 'Мой $year';
  }

  @override
  String get statsShareTitleAllTime => 'Моя библиотека';

  @override
  String statsShareLede(String items, String completed, String rating) {
    return '$items элементов · $completed завершено · $rating средняя';
  }

  @override
  String statsShareBest(String title, String rating) {
    return '$title · $rating — лучшее за период';
  }

  @override
  String get simklImportTitle => 'Импорт из Simkl';

  @override
  String get settingsSimklImportSubtitle =>
      'Фильмы, сериалы и аниме из аккаунта Simkl';

  @override
  String get simklImportSubtitle =>
      'Подключите аккаунт Simkl по короткому коду — фильмы, сериалы и аниме приедут одним импортом, вместе с историей просмотра серий';

  @override
  String get simklClientIdLabel => 'Ключ приложения Simkl (client_id)';

  @override
  String get simklGetClientId => 'Получить client_id на simkl.com';

  @override
  String get simklRememberClientId => 'Запомнить ключ приложения';

  @override
  String get simklGetPin => 'Получить код';

  @override
  String get simklGetNewPin => 'Получить новый код';

  @override
  String get simklPinPrompt => 'Введите этот код на simkl.com/pin:';

  @override
  String get simklPinCopied => 'Код скопирован';

  @override
  String get simklOpenPinPage => 'Открыть simkl.com/pin';

  @override
  String get simklWaitingConfirmation => 'Ждём подтверждения…';

  @override
  String get simklPinExpired => 'Срок действия кода истёк.';

  @override
  String simklConnectedAs(String name) {
    return 'Подключён аккаунт: $name';
  }

  @override
  String get simklCheckingAccount => 'Проверяем аккаунт…';

  @override
  String get simklRememberToken => 'Оставаться подключённым на этом устройстве';

  @override
  String get simklRememberTokenSubtitle =>
      'Токен доступа сохранится в настройках; без галки код попросят снова';

  @override
  String get simklDisconnect => 'Отключить';

  @override
  String get simklImportFetching => 'Получаем библиотеку Simkl…';

  @override
  String get simklImportFetchingDetails => 'Получаем карточки…';

  @override
  String get simklImportWatchHistory => 'Восстанавливаем историю просмотров…';

  @override
  String simklImportNewCollectionDefault(String name) {
    return 'Simkl: $name';
  }

  @override
  String get simklImportModeOverwriteSubtitle =>
      'Обновить статус, оценку и заметку у существующих';

  @override
  String get simklClientIdRequired =>
      'Для импорта нужен ключ приложения Simkl — укажите client_id';

  @override
  String simklImportRateLimitWait(int seconds, int attempt, int max) {
    return 'Достигнут лимит запросов — ждём $seconds сек (попытка $attempt/$max)';
  }

  @override
  String get searchSourcePodcasts => 'Подкасты';

  @override
  String get searchHintPodcasts => 'Поиск подкастов...';

  @override
  String get podcastSheetEpisodes => 'Эпизоды';

  @override
  String get podcastSheetNoEpisodes => 'Список эпизодов недоступен';

  @override
  String podcastEpisodesCount(int count) {
    return '$count эпизодов';
  }

  @override
  String get credentialsPodcastIndexSection => 'Podcast Index API';

  @override
  String get credentialsEnterPodcastIndexKey =>
      'Введите API-ключ Podcast Index';

  @override
  String get credentialsEnterPodcastIndexSecret =>
      'Введите API-секрет Podcast Index';

  @override
  String get credentialsPodcastIndexKeyValid =>
      'Ключи Podcast Index действительны';

  @override
  String get credentialsPodcastIndexKeyInvalid =>
      'Podcast Index отклонил ключи. Проверьте пару и системные часы';

  @override
  String get welcomeApiPodcastIndexDesc =>
      'Поиск подкастов и трекинг эпизодов. Бесплатная пара ключей с api.podcastindex.org.';

  @override
  String get welcomeSourceDescMusicBrainz =>
      'Открытая музыкальная энциклопедия: альбомы, исполнители, издания. Ключ не нужен.';

  @override
  String get welcomeSourceDescPodcastIndex =>
      'Открытый каталог подкастов с трекингом по эпизодам. Бесплатная пара ключей.';

  @override
  String get creditsPodcastIndexAttribution =>
      'Данные о подкастах — Podcast Index.';

  @override
  String get credentialsApiSecret => 'API-секрет';

  @override
  String get markAllListened => 'Отметить всё прослушанным';

  @override
  String get importStageReading => 'Чтение файла...';

  @override
  String get importStageFetchingGames => 'Загрузка данных игр...';

  @override
  String get importStageFetchingMovies => 'Загрузка данных фильмов...';

  @override
  String get importStageFetchingTvShows => 'Загрузка данных сериалов...';

  @override
  String get importStageFetchingVisualNovels =>
      'Загрузка данных визуальных новелл...';

  @override
  String get importStageFetchingManga => 'Загрузка данных манги...';

  @override
  String get importStageFetchingAnime => 'Загрузка данных аниме...';

  @override
  String get importStageFetchingBooks => 'Загрузка данных книг...';

  @override
  String get importStageCachingMedia => 'Кэширование медиа...';

  @override
  String get importStageCreatingCollection => 'Создание коллекции...';

  @override
  String get importStageResolvingTitles => 'Поиск в источниках...';

  @override
  String get importStageAddingItems => 'Добавление элементов...';

  @override
  String get importStageImportingCanvas => 'Импорт доски...';

  @override
  String get importStageRestoringMedia => 'Восстановление данных медиа...';

  @override
  String get importStageImportingImages => 'Восстановление изображений...';

  @override
  String get importStageCompleted => 'Импорт завершён';

  @override
  String importBreadcrumb(String title, String source) {
    return '$title → $source';
  }

  @override
  String importTallies(int found, int custom, int ambiguous) {
    return 'Найдено $found · Своих карточек $custom · Неоднозначно $ambiguous';
  }

  @override
  String get importStageFetchingAudio => 'Загрузка данных аудио...';

  @override
  String refreshTallies(int updated, int notFound, int failed, int skipped) {
    return 'Обновлено $updated · Не найдено $notFound · Ошибок $failed · Пропущено $skipped';
  }

  @override
  String bulkRefreshConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обновить $count элементов из источников?',
      many: 'Обновить $count элементов из источников?',
      few: 'Обновить $count элемента из источников?',
      one: 'Обновить 1 элемент из источника?',
    );
    return '$_temp0';
  }

  @override
  String bulkRefreshSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У $count элементов нет источника, они будут пропущены.',
      many: 'У $count элементов нет источника, они будут пропущены.',
      few: 'У $count элементов нет источника, они будут пропущены.',
      one: 'У 1 элемента нет источника, он будет пропущен.',
    );
    return '$_temp0';
  }

  @override
  String get bulkRefreshStart => 'Обновить';

  @override
  String get bulkRefreshProblems => 'Не обновлены';

  @override
  String get stop => 'Остановить';

  @override
  String get customImportResolveTitle => 'Искать карточки в источниках';

  @override
  String get customImportResolveHint =>
      'Каждая строка ищется по названию в источниках своего типа (TMDB, IGDB, Kitsu и другие). Ровно одно совпадение становится настоящей карточкой, иначе создаётся своя. Строки custom и audio не ищутся.';

  @override
  String get importResultUnresolved =>
      'Нашлось несколько записей, оставлены своими карточками';

  @override
  String get importResultUnresolvedCopied => 'Названия скопированы';

  @override
  String get collectionImportPickSource => 'Импорт в коллекцию';

  @override
  String get collectionImportFromFile => 'Из файла коллекции';

  @override
  String collectionImportLastRun(String date) {
    return 'Последний запуск $date';
  }

  @override
  String collectionImportRerunTitle(String source) {
    return 'Повторить импорт из $source?';
  }

  @override
  String collectionImportRerunMessage(String source, String collection) {
    return 'Новые записи из $source добавятся в «$collection» с теми же настройками, что и в прошлый раз.';
  }

  @override
  String get collectionImportRun => 'Запустить';

  @override
  String collectionImportSynced(String source, int count) {
    return '$source синхронизирован: новых $count';
  }

  @override
  String get completeEpisodesTitle => 'Не все серии просмотрены';

  @override
  String get completeEpisodesBody =>
      'Остались неотмеченные серии. Что с ними сделать?';

  @override
  String get completeEpisodesMarkRest =>
      'Отметить оставшиеся сегодняшней датой';

  @override
  String get completeEpisodesKeep => 'Завершить, серии не отмечать';

  @override
  String get clearEpisodesTitle => 'Снять отметки серий?';

  @override
  String get clearEpisodesBody =>
      'Есть серии, отмеченные просмотренными. Их даты учитываются в статистике.';

  @override
  String get clearEpisodesRemove => 'Снять отметки';

  @override
  String get clearEpisodesKeep => 'Оставить отметки';
}
