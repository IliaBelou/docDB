import '/src/models/event.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '/src/global.dart';
import 'package:intl/src/intl/date_format.dart';

class EventProvider {
  Future<List<Event>> getEvents(
      {String? byInfoContainsString = '',
      DateTime? byDateAfter,
      DateTime? byDateBefore,
      int? maxEventsInRequest}) async {
    try {
      int maxEventsInRequestQuery = maxEventsInRequest ?? 100;
      String byDateAfterString = DateFormat(config.dateAndTimeFormat)
          .format(byDateAfter ?? DateTime(2023, 1, 1, 1, 1));
      String byDateBeforeString = DateFormat(config.dateAndTimeFormat)
          .format(byDateBefore ?? DateTime.now());
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      String whereQuery =
          ''' where event_model.info like '$byInfoContainsString%'  
      AND event_model.create_date >= DATETIME('$byDateAfterString')
      AND event_model.create_date < DATETIME('$byDateBeforeString')
      Limit $maxEventsInRequestQuery
      ''';
      String rawQuery = '''SELECT *
              FROM event_model
              $whereQuery ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return List.generate(maps.length, (i) {
        return Event.fromMap(maps[i]);
      });
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }
}