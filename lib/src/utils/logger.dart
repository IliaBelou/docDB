import 'package:logging/logging.dart';
import 'dart:async';

// создаем глобальный экземпляр логгера
final Logger logger = Logger('docDbLogger');

// создаем поток контроля над логированием
//StreamSubscription<LogRecord> loggingSubscription;

// создаем метод для настройки потока логирования
void setupLogging() {
  // задаем минимальный уровень логирования
  Logger.root.level = Level.ALL;

  // создаем обработчик логов, который записывает их в файл
  // final FileLoggingHandler fileHandler =
      // FileLoggingHandler('myapp.log', mode: FileMode.append);

  // подключаем обработчик к корневому логгеру
  // Logger.root.addHandler(fileHandler);

  // создаем поток для контроля за записью логов
  //loggingSubscription =
  //    Logger.root.onRecord.listen((LogRecord record) => print(record));
}



