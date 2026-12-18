import 'dart:io';

void main() async {
  final file = File('lib/HomeScreens/profile_page.dart');
  final content = await file.readAsString();
  final lines = content.split(RegExp(r'\r?\n|\\n'));

  int startVars = -1;
  int endVars = -1;
  int startBuild = -1;
  int endClass = -1;

  for (int i = 0; i < lines.length; i++) {
    if (lines[i].contains("int selectedTabIndex = 0;") && startVars == -1) startVars = i;
    if (lines[i].contains("void _toggleFollow() {") && endVars == -1) endVars = i - 1;
    if (lines[i].contains("Widget build(BuildContext context) {") && startBuild == -1) startBuild = i - 1;
    if (lines[i].contains("class PostDetailDialog extends StatefulWidget {") && endClass == -1) endClass = i - 3;
  }

  // Fallbacks if splitting by \\n made it hard to find, but we can also just split by exact strings.
  if (startVars == -1) {
     print("Error finding line numbers, regenerating from raw content.");
     // We will try string replace instead of line numbers since it's one line now.
     final replaced = content
       .replaceAll(r'\n', '\n') // fix the escaped newlines first
       .replaceAll(r'\\n', '\n');
       
     await file.writeAsString(replaced);
     return;
  }
}
