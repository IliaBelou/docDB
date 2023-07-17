import 'dart:io';
import 'package:path/path.dart' as path;

class FileRepository {
  FileRepository({required this.pathToRepository});
  String pathToRepository;

  Future<void> changePathToRepository(String newPathToRepository) async  {
    pathToRepository = newPathToRepository;
  }

  Future<String> addFile(String? pathToFile, String? version) async {
    if ((pathToFile == null) | (version == null)) {
      return 'path or version not provided';
    }
    // Получаем имя файла с расширением из полного пути к файлу.
    String separator, separatorWithQuoting;
    if (Platform.isWindows) {
      separator = r'\';
      separatorWithQuoting = '\\';
    } else {
      separator = r'/';
      separatorWithQuoting = '/';
    }
    final fileNameWithExtension = (pathToFile ?? '').split(separator).last;

    // Получаем имя файла без расширения.
    final fileName = fileNameWithExtension.split('.').first;

    // Проверяем, есть ли папка с именем как fileName в директории pathToRepository.
    final directory = Directory(
        '$pathToRepository${fileNameWithExtension.replaceFirstMapped('.', (match) => '_')}');
    if (!await directory.exists()) {
      // Если папки не существует, создаем ее.
      await directory.create(recursive: true);
    }

    // Копируем файл в папку и переименовываем как fileName + version.
    final newFileName =
        '$fileName$version.${fileNameWithExtension.split('.').last}';
    final newPathToFile = '${directory.path}$separatorWithQuoting$newFileName';
    await File(pathToFile ?? '').copy(newPathToFile);

    // Возвращаем новое имя файла.
    return newPathToFile.replaceFirst(pathToRepository, '');
  }

  Future<void> deleteDocument(String documentName) async {
    String separator, separatorWithQuoting;
    if (Platform.isWindows) {
      separator = r'\';
      separatorWithQuoting = '\\';
    } else {
      separator = r'/';
      separatorWithQuoting = '/';
    }
    final documentFolderName =
        '${documentName.split('.').first}_${documentName.split('.').last}';
    final directory = Directory('$pathToRepository$documentFolderName');
    String trashFoldername = '.trash';
    if (await directory.exists()) {
      //TODO: написать кроссплатформенный вариант
      if (Platform.isWindows) {
        var result = await Process.run(
          'cmd',
          [
            '/c',
            'move',
            '$pathToRepository$documentFolderName',
            '$pathToRepository$trashFoldername${Platform.pathSeparator}$documentFolderName'
          ],
          runInShell: true,
        );
      } else {
        await directory.delete(recursive: true);
      }
      print('Directory $documentFolderName deleted');
    } else {
      print('Directory $documentFolderName not found');
    }
  }

  String getFileRepoPath() {
    return pathToRepository;
  }
}
