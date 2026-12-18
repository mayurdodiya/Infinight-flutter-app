import 'dart:io';

void main() async {
  final file = File('lib/HomeScreens/profile_page.dart');
  final lines = await file.readAsLines();

  // Remove _saveChanges (113-121)
  // Remove _pickProfileImage (228-323)
  
  // Find _saveChanges
  int saveIdx = lines.indexWhere((l) => l.contains("void _saveChanges() {"));
  if (saveIdx != -1) {
    int endSaveIdx = saveIdx;
    while (!lines[endSaveIdx].contains("} // end _saveChanges") && !lines[endSaveIdx].startsWith("  }")) {
      endSaveIdx++;
      if (endSaveIdx - saveIdx > 20) { // max 20 lines
        break;
      }
    }
    lines.removeRange(saveIdx, endSaveIdx + 1);
  }

  // Find _pickProfileImage
  int pickIdx = lines.indexWhere((l) => l.contains("Future<void> _pickProfileImage() async {"));
  if (pickIdx != -1) {
    int endPickIdx = pickIdx;
    int braceCount = 0;
    bool started = false;
    for (int i = pickIdx; i < lines.length; i++) {
      if (lines[i].contains("{")) {
         started = true;
         braceCount += '{'.allMatches(lines[i]).length;
      }
      if (lines[i].contains("}")) {
         braceCount -= '}'.allMatches(lines[i]).length;
      }
      if (started && braceCount == 0) {
         endPickIdx = i;
         break;
      }
    }
    lines.removeRange(pickIdx, endPickIdx + 1);
  }

  await file.writeAsString(lines.join('\n'));
  print('Removed unused functions.');
}
