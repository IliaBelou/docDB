import 'package:shared_preferences/shared_preferences.dart';

Map<String, String> keys = {
  'documentTableTags': 'documentTableTags',
  'eventTableTags': 'eventTableTags',
  'sortParametersDocumentTableAscending':'sortParametersDocumentTableAscending',
  'sortParametersDocumentTableColumnIndex':'sortParametersDocumentTableColumnIndex',
  'sortParametersEventTableAscending':'sortParametersEventTableAscending',
  'sortParametersEventTableColumnIndex':'sortParametersEventTableColumnIndex',
};

class SortParameters {
  SortParameters(this.ascending,this.columnIndex);
  bool ascending ;
  int columnIndex ;
}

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

  void saveSortParametersDocumentTable(SortParameters sortParameters) async {
    SharedPreferences prefs = await getPrefs();
    await prefs.setBool(keys['sortParametersDocumentTableAscending'] ?? "",sortParameters.ascending);
    await prefs.setInt(keys['sortParametersDocumentTableColumnIndex'] ?? "",sortParameters.columnIndex);
  }

  Future<SortParameters> loadSortParametersDocumentTable() async {
    SharedPreferences prefs = await getPrefs();
    SortParameters sortParameters = SortParameters(false,0);
    try {
    sortParameters.ascending = prefs.getBool(keys['sortParametersDocumentTableAscending'] ?? "") ?? false;
    sortParameters.columnIndex = (prefs.getInt(keys['sortParametersDocumentTableColumnIndex'] ?? "") ?? 0) ;
     return sortParameters;
    } catch (e) {
      return SortParameters(false, 0);
    }
   
  }

  void saveSelectedEventTableTags(List<String> tags) async {
    SharedPreferences prefs = await getPrefs();
    await prefs.setStringList(keys['eventTableTags'] ?? '', tags);
  }

  Future<List<String>?> loadSelectedEventTableTags() async {
    SharedPreferences prefs = await getPrefs();
    return prefs.getStringList(keys['eventTableTags'] ?? '');
  }

  void saveSortParametersEventTable(SortParameters sortParameters) async {
    SharedPreferences prefs = await getPrefs();
    await prefs.setBool(keys['sortParametersEventTableAscending'] ?? "",sortParameters.ascending);
    await prefs.setInt(keys['sortParametersEventTableColumnIndex'] ?? "",sortParameters.columnIndex);
  }

  Future<SortParameters> loadSortParametersEventTable() async {
    SharedPreferences prefs = await getPrefs();
    SortParameters sortParameters = SortParameters(false,0);
     try {
    sortParameters.ascending = prefs.getBool(keys['sortParametersEventTableAscending'] ?? "") ?? false;
    sortParameters.columnIndex = (prefs.getInt(keys['sortParametersEventTableColumnIndex'] ?? "") ?? 0) ;
    return sortParameters;
     } catch(e) {
      return SortParameters(false, 0);
     }
  }

}
