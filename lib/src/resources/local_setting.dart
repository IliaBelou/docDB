import 'package:shared_preferences/shared_preferences.dart';

Map<String, String> keys = {
  'documentTableTags': 'documentTableTags',
  'eventTableTags': 'eventTableTags',
};

class LocalSetting {
  const LocalSetting();

  // Obtain shared preferences.

  Future<SharedPreferences> getPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs;
  }

  void saveSelectedDocumentTableTags(List<String> tags) async {
    SharedPreferences prefs = await getPrefs();
    await prefs.setStringList(keys['documentTableTags'] ?? '', tags);
  }

  Future<List<String>?> loadSelectedDocumentTableTags() async {
    SharedPreferences prefs = await getPrefs();
    return prefs.getStringList(keys['documentTableTags'] ?? '');
  }

  void saveSelectedEventTableTags(List<String> tags) async {
    SharedPreferences prefs = await getPrefs();
    await prefs.setStringList(keys['eventTableTags'] ?? '', tags);
  }

  Future<List<String>?> loadSelectedEventTableTags() async {
    SharedPreferences prefs = await getPrefs();
    return prefs.getStringList(keys['eventTableTags'] ?? '');
  }
}
