import '/src/models/event.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '/src/global.dart';
import 'package:intl/src/intl/date_format.dart';
import '/src/models/company.dart';

class EventProvider {
  Future<List<Event>> getEvents(
      {String? byInfoContainsString = '',
      DateTime? byDateAfter,
      DateTime? byDateBefore,
      int? maxEventsInRequest,
      List<String>? byTags = const [],
      String? byEventNotCheckedByUser = ''}) async {
    try {
      int maxEventsInRequestQuery = maxEventsInRequest ?? 1000;
      String byDateAfterString = DateFormat(config.dateAndTimeFormat)
          .format(byDateAfter ?? DateTime(2023, 1, 1, 1, 1));
      String byDateBeforeString = DateFormat(config.dateAndTimeFormat)
          .format(byDateBefore ?? DateTime.now());
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      //Конструктор SQL запроса
      //Спец тэги, логика которых отличается от стандартных.
      String specialTagShowViewed = 'Показывать прочитанные';
      List<String> byTagsWithoutSpecialTag = List.from((byTags == null) ? []:byTags);
      String tagsWhereQuery = "";
      String notCheckedByUserWhereQuery =
          'AND (event_model.viewedBy NOT LIKE \'%$byEventNotCheckedByUser%\' OR event_model.viewedBy IS NULL)';
      String tagsInEventTypesQuery = "";
      if (byTags != null) {
        if (byTags.isNotEmpty) {
          if (byTags.contains(specialTagShowViewed)) {
            notCheckedByUserWhereQuery = '';
            byTagsWithoutSpecialTag.remove(specialTagShowViewed);
          }
        }
      }
      if (byTagsWithoutSpecialTag != null) {
        if (byTagsWithoutSpecialTag.isNotEmpty) {
          tagsWhereQuery = "AND ( ";
          String tagsList = "";
          for (var element in byTagsWithoutSpecialTag) {
            tagsList = '$tagsList OR (event_model.info like (\'%$element%\')) OR (event_model.event_Type = \'$element\') ';
          }
          tagsList = tagsList.replaceFirst(r'OR', '');
          tagsWhereQuery = '$tagsWhereQuery $tagsList )';
        }
      }
      String whereQuery;
      if (byInfoContainsString == null) {
        whereQuery = ''' where   
event_model.create_date >= DATETIME('$byDateAfterString')
      AND event_model.create_date < DATETIME('$byDateBeforeString')
      $notCheckedByUserWhereQuery
      ${(byTags == null) ? "" : (byTags.isEmpty ? "" : '$tagsWhereQuery')} 
      Limit $maxEventsInRequestQuery
      ''';
      } else {
        whereQuery = ''' where event_model.info like '%$byInfoContainsString%'  
      AND event_model.create_date >= DATETIME('$byDateAfterString')
      AND event_model.create_date < DATETIME('$byDateBeforeString')
      $notCheckedByUserWhereQuery
      Limit $maxEventsInRequestQuery
      ''';
      }

      String rawQuery = '''SELECT *
              FROM event_model
              $whereQuery ''';
      //Запрос в базу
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

  // Проверить существование события в базе
  Future<bool> checkEventExist(String eventInfo) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery =
          'SELECT EXISTS(SELECT * FROM event_model m  WHERE info = \'$eventInfo\') As value  ';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return (maps[0]['value'] == 1);
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  // Проверить существование тэга в базе
  Future<bool> checkEventFilterExist(String eventFilter) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery =
          'SELECT EXISTS(SELECT * FROM tag t  WHERE tag_value = \'$eventFilter\' AND tag_table = \'event\') As value  ';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return (maps[0]['value'] == 1);
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<Event> getEvent({String? eventInfo = '',int? eventId = 0}) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      if (eventId != null && eventInfo != null) {
        eventInfo = null;
      }
      var rawQuery = '''SELECT *
              FROM event_model
              ${(eventId == null) ? '' : (eventId == 0) ? '' : 'Where event_id = $eventId' }
              ${(eventInfo == null) ? '' : (eventInfo == '') ? '' : 'Where info = \'$eventInfo\'' } ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return List.generate(maps.length, (i) {
        return Event.fromMap(maps[i]);
      }).first;
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<List<Company>> getCompanies({
    String? byCompanyContainsString = '',
  }) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      String whereQuery =
          ''' where company_name like '$byCompanyContainsString%'  
      ''';
      String rawQuery;
      if (byCompanyContainsString == null) {
        rawQuery = '''SELECT *
              FROM company''';
      } else {
        rawQuery = '''SELECT *
              FROM company
              $whereQuery ''';
      }
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return List.generate(maps.length, (i) {
        return Company.fromMap(maps[i]);
      });
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<List<EventType>> getEventTypes({
    String? byEventTypeContainsString = '',
  }) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      String whereQuery =
          ''' where eventname like '$byEventTypeContainsString%'  
      ''';
      String rawQuery;
      if (byEventTypeContainsString == null) {
        rawQuery = '''SELECT *
              FROM eventtype''';
      } else {
        rawQuery = '''SELECT *
              FROM eventtype
              $whereQuery ''';
      }
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return List.generate(maps.length, (i) {
        return EventType.fromMap(maps[i]);
      });
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<void> deleteEvent(int eventId) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery = '''DELETE FROM event
WHERE event_id = $eventId
''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<void> updateEvent(Event newEventValue) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery = '''UPDATE event
        SET create_date = '${newEventValue.createDate}',
        eventtype_id = (SELECT eventtype_id FROM eventtype where  eventname = '${newEventValue.eventType}' ),
        creator_employee_id = (SELECT employee_id FROM employee where  Employee_name = '${newEventValue.creatorEmployeeName}' ),
        info = '${newEventValue.info}',
        doc_Name = '${newEventValue.attachedDocumentName}',
        doc_version = '${newEventValue.attachedDocumentVersion}',
        next_event_list = '${newEventValue.nextEvent}' ,
        prev_event_list = '${newEventValue.prevEvent}' ,
        company_id =  (SELECT company_id FROM company where  company_name = '${newEventValue.companyName}' ),
        viewedBy = '${newEventValue.viewedByEmployee}'
        where event_id = ${newEventValue.eventId} ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<void> addEvent(Event event) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      var rawQuery = '''INSERT into event (
                create_date,
                eventtype_id,
                creator_employee_id,
                info,
                doc_name,
                doc_version,
                next_event_list,
                prev_event_list,
                company_id,
                notation
            )
        Values (
                '${event.createDate}',
        (
                    SELECT eventtype_id
                    FROM eventtype
                    where eventname = '${event.eventType}'
                ),
                (
                    SELECT employee_id
                    FROM employee
                    where Employee_name = '${event.creatorEmployeeName}'
                ),
                '${event.info}',
                '${event.attachedDocumentName}',
                '${event.attachedDocumentVersion}',
                '',
                '${event.prevEvent}',
                (
                    SELECT company_id
                    FROM company
                    where company_name = '${event.companyName}'
                ),
                '${event.notation}'
            )''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }
  
 Future<List<Event>> getDependenciesTree(String eventInfo) async {
   try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      var rawQuery = '''WITH RECURSIVE EventHierarchy AS (
            SELECT *
            FROM event_model
            WHERE info = '$eventInfo'
            UNION
            SELECT em.*
            FROM event_model em
                JOIN EventHierarchy eh ON (
                    em.info LIKE (';' || eh.prev_event || '%')
                    OR eh.prev_event LIKE ('%' || em.info || '%')
                )
            UNION
            SELECT em.*
            FROM event_model em
                JOIN EventHierarchy eh ON (
                    em.info LIKE (';' || eh.next_event || '%')
                    OR eh.next_event LIKE ('%' || em.info || '%')
                )
        )
        SELECT *
        FROM EventHierarchy''';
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

  Future<List<String>> getEventTags() async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      var rawQuery =
          ''' Select tag_value From tag where tag_table = 'event' ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return maps
          .map((map) => map.values.map((value) => value.toString()).toList())
          .expand((list) => list)
          .toList();
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  // Добавить тэг
  Future<void> addEventFilter(String documentFilter) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      var rawQuery = '''INSERT into tag (
        tag_value,
        tag_table
    )
Values (
         '$documentFilter', 'event') ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }
}
