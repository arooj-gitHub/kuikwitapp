import 'dart:io';

void main() async {
  final assetDir = Directory('assets');
  final libDir = Directory('lib');
  final pubspecFile = File('pubspec.yaml');

  if (!assetDir.existsSync()) {
    print('assets directory not found');
    return;
  }

  // Get all files in assets
  final assetFiles = assetDir.listSync(recursive: true).whereType<File>().toList();
  
  // Read all dart files
  final dartFiles = libDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')).toList();
  
  final fileContents = <String>[];
  for (final file in dartFiles) {
    fileContents.add(await file.readAsString());
  }
  
  if (pubspecFile.existsSync()) {
    fileContents.add(await pubspecFile.readAsString());
  }

  int unusedCount = 0;
  int savedBytes = 0;
  for (final assetFile in assetFiles) {
    final assetName = assetFile.path.split(Platform.pathSeparator).last;
    
    if (assetName == '.DS_Store') continue;
    if (assetName == 'kuikwit-app-firebase.json') continue;
    if (assetName == 'app_logo.png') continue;
    if (assetName.endsWith('.ttf') || assetName.endsWith('.otf')) continue; // Font files are configured in pubspec usually 

    bool isUsed = false;
    for (final content in fileContents) {
      if (content.contains(assetName)) {
        isUsed = true;
        break;
      }
    }

    if (!isUsed) {
      int size = assetFile.lengthSync();
      savedBytes += size;
      print('Deleting Unused: ${assetFile.path} ($size bytes)');
      assetFile.deleteSync();
      unusedCount++;
    }
  }

  print('Removed $unusedCount unused assets.');
  print('Saved ${(savedBytes / 1024 / 1024).toStringAsFixed(2)} MB.');
}
