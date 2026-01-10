import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gallery_saver/gallery_saver.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: YAppsEditor(),
  ));
}

class YAppsEditor extends StatefulWidget {
  @override
  _YAppsEditorState createState() => _YAppsEditorState();
}

class _YAppsEditorState extends State<YAppsEditor> {
  File? _image;
  final picker = ImagePicker();
  ScreenshotController _screenshotController = ScreenshotController();

  // ဖုန်း Gallery ထဲက ပုံယူတဲ့ function
  Future getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // ပုံကို Gallery ထဲ ပြန်သိမ်းတဲ့ function
  void _saveImage() async {
    if (_image == null) return;
    
    final image = await _screenshotController.capture();
    if (image != null) {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = await File('${directory.path}/yapps_edit_${DateTime.now().millisecondsSinceEpoch}.png').create();
      await imagePath.writeAsBytes(image);
      
      // Gallery ထဲ တကယ်သိမ်းခြင်း
      await GallerySaver.saveImage(imagePath.path);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gallery ထဲသို့ ပုံသိမ်းဆည်းပြီးပါပြီ! ✨")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("YApps PicsArt Pro", style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.grey[900],
        actions: [
          if (_image != null)
            IconButton(icon: Icon(Icons.download_rounded, color: Colors.cyanAccent), onPressed: _saveImage),
        ],
      ),
      body: Center(
        child: _image == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image_search, size: 100, color: Colors.grey),
                  SChallenge(height: 20),
                  Text("ပြုပြင်ရန် ပုံတစ်ပုံ ရွေးချယ်ပါ", style: TextStyle(color: Colors.grey)),
                ],
              )
            : Screenshot(
                controller: _screenshotController,
                child: Container(
                  padding: EdgeInsets.all(10),
                  child: Image.file(_image!),
                ),
              ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.grey[900],
        child: Container(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionButton(Icons.photo_library, "Add Photo", getImage),
              _buildActionButton(Icons.text_fields, "Text", () {}),
              _buildActionButton(Icons.auto_fix_high, "Effects", () {}),
              _buildActionButton(Icons.brush, "Draw", () {}),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.white54)),
        ],
      ),
    );
  }
}
