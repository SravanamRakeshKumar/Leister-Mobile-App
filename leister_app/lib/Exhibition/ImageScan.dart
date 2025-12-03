//
// import 'dart:io';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:image_picker/image_picker.dart';
// import 'package:http_parser/http_parser.dart';
//
// import 'Add_Exhibition_Lead_FAB.dart';
//
// class Imagescan extends StatefulWidget {
//   final String exhibitionId;
//
//   const Imagescan({Key? key, required this.exhibitionId}) : super(key: key);
//
//   @override
//   _ScanScreenState createState() => _ScanScreenState();
// }
//
// class _ScanScreenState extends State<Imagescan> {
//   final ImagePicker _picker = ImagePicker();
//   bool _isLoading = false;
//
//   File? _frontImage;
//   File? _backImage;
//
//   Map<String, dynamic>? _frontStructuredData;
//   Map<String, dynamic>? _backStructuredData;
//
//   String? _frontRawData;
//   String? _backRawData;
//
//   Future<void> _pickImage(bool isFront, ImageSource source) async {
//     final pickedFile = await _picker.pickImage(source: source);
//     if (pickedFile != null) {
//       File imageFile = File(pickedFile.path);
//       setState(() {
//         if (isFront) {
//           _frontImage = imageFile;
//         } else {
//           _backImage = imageFile;
//         }
//       });
//       await _uploadImage(imageFile, isFront);
//     }
//   }
//
//   Future<void> _uploadImage(File image, bool isFront) async {
//     setState(() => _isLoading = true);
//     try {
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse('https://sales.leisterindia.com/python/ocr'),
//       );
//
//       request.files.add(await http.MultipartFile.fromPath(
//         'file',
//         image.path,
//         filename: 'scan.jpg',
//         contentType: MediaType('image', 'jpeg'),
//       ));
//
//       var streamedResponse = await request.send();
//       var response = await http.Response.fromStream(streamedResponse);
//
//       if (response.statusCode == 200) {
//         final jsonResponse = jsonDecode(response.body);
//         final rawText = jsonResponse['raw_data'];
//         final structured = jsonResponse['structured_data'];
//
//         setState(() {
//           if (isFront) {
//             _frontStructuredData = structured;
//             _frontRawData = rawText;
//           } else {
//             _backStructuredData = structured;
//             _backRawData = rawText;
//           }
//         });
//       } else {
//         print("\u274c Failed: \${response.statusCode} - \${response.reasonPhrase}");
//       }
//     } catch (e) {
//       print("\u274c Error: \$e");
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Map<String, dynamic> _mergeStructuredData(
//       Map<String, dynamic>? front, Map<String, dynamic>? back) {
//     final combined = <String, dynamic>{};
//
//     if (front != null) {
//       front.forEach((key, value) {
//         if (value != null && value.toString().trim().isNotEmpty) {
//           combined[key] = value;
//         }
//       });
//     }
//
//     if (back != null) {
//       back.forEach((key, value) {
//         if ((combined[key] == null || combined[key].toString().trim().isEmpty) &&
//             value != null &&
//             value.toString().trim().isNotEmpty) {
//           combined[key] = value;
//         }
//       });
//     }
//
//     return combined;
//   }
//
//   Widget _buildStructuredCard(File image, String? rawText, Map<String, dynamic> data, String title) {
//     return Card(
//       elevation: 4,
//       margin: EdgeInsets.symmetric(vertical: 10),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("$title Side", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//             SizedBox(height: 10),
//             ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: Image.file(image, height: 180, fit: BoxFit.cover),
//             ),
//             SizedBox(height: 10),
//             Text("Raw OCR Text:", style: TextStyle(fontWeight: FontWeight.bold)),
//             SizedBox(height: 5),
//             SelectableText(rawText ?? "No text found", style: TextStyle(fontSize: 14)),
//             SizedBox(height: 10),
//             Text("Structured Data:", style: TextStyle(fontWeight: FontWeight.bold)),
//             SizedBox(height: 5),
//             ...data.entries.map((e) => Text("${e.key}: ${e.value ?? ''}")),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool hasData = _frontStructuredData != null || _backStructuredData != null;
//
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Color(0xffB40028),
//         title: Text(
//           'Scan Business Card',
//           style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
//         ),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           color: Colors.white,
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Wrap(
//               spacing: 10,
//               runSpacing: 10,
//               alignment: WrapAlignment.center,
//               children: [
//                 ElevatedButton.icon(
//                   onPressed: () => _pickImage(true, ImageSource.gallery),
//                   icon: Icon(Icons.photo),
//                   label: Text("Front Gallery"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: () => _pickImage(false, ImageSource.gallery),
//                   icon: Icon(Icons.photo_library),
//                   label: Text("Back Gallery"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: () => _pickImage(true, ImageSource.camera),
//                   icon: Icon(Icons.camera_alt),
//                   label: Text("Front Camera"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: () => _pickImage(false, ImageSource.camera),
//                   icon: Icon(Icons.camera),
//                   label: Text("Back Camera"),
//                 ),
//               ],
//             ),
//             SizedBox(height: 20),
//             if (_frontStructuredData != null && _frontImage != null)
//               _buildStructuredCard(_frontImage!, _frontRawData, _frontStructuredData!, "Front"),
//             if (_backStructuredData != null && _backImage != null)
//               _buildStructuredCard(_backImage!, _backRawData, _backStructuredData!, "Back"),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: hasData
//                   ? () {
//                 final combinedData = _mergeStructuredData(
//                   _frontStructuredData,
//                   _backStructuredData,
//                 );
//
//                 Navigator.pushAndRemoveUntil(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => ExhibitionFab(
//                       scannedText: (_frontRawData ?? '') + "\n" + (_backRawData ?? ''),
//                       exhibitionId: widget.exhibitionId,
//                       structuredData: combinedData,
//                     ),
//                   ),
//                       (route) => false,
//                 );
//               }
//                   : null,
//               child: Text("Next"),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: Size(double.infinity, 50),
//                 backgroundColor: hasData ? Color(0xffB40028) : Colors.grey,
//                 foregroundColor: Colors.white,
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';
import 'package:leister_app/Exhibition/ExhibitionDetails.dart';
import 'Add_Exhibition_Lead_FAB.dart';

class Imagescan extends StatefulWidget {
  final String exhibitionId;

  const Imagescan({Key? key, required this.exhibitionId}) : super(key: key);

  @override
  _ScanScreenState createState() => _ScanScreenState();
}

class _ScanScreenState extends State<Imagescan> {
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  File? _frontImage;
  File? _backImage;

  Map<String, dynamic>? _frontStructuredData;
  Map<String, dynamic>? _backStructuredData;

  String? _frontRawData;
  String? _backRawData;

  Future<void> _pickImage(bool isFront, ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 75,
        maxHeight: 1200,
        maxWidth: 1200,
      );

      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);

        final fileSize = await imageFile.length();
        print("📸 Picked image path: ${imageFile.path}");
        print("📏 Image size: $fileSize bytes");

        if (fileSize == 0) {
          print("⚠️ Image file is empty.");
          return;
        }

        setState(() {
          if (isFront) {
            _frontImage = imageFile;
          } else {
            _backImage = imageFile;
          }
        });

        await _uploadImage(imageFile, isFront);
      } else {
        print("⚠️ No image selected.");
      }
    } catch (e) {
      print("❌ Error picking image: $e");
    }
  }

  // Future<void> _uploadImage(File image, bool isFront) async {
  //   setState(() => _isLoading = true);
  //   try {
  //     var request = http.MultipartRequest(
  //       'POST',
  //       Uri.parse('https://sales.leisterindia.com/python/ocr'),
  //     );
  //
  //     request.files.add(await http.MultipartFile.fromPath(
  //       'file',
  //       image.path,
  //       filename: 'scan.jpg',
  //       contentType: MediaType('image', 'jpeg'),
  //     ));
  //
  //     var streamedResponse = await request.send();
  //     var response = await http.Response.fromStream(streamedResponse);
  //
  //     if (response.statusCode == 200) {
  //       final jsonResponse = jsonDecode(response.body);
  //       final rawText = jsonResponse['raw_data'];
  //       final structured = jsonResponse['structured_data'];
  //
  //       setState(() {
  //         if (isFront) {
  //           _frontStructuredData = structured;
  //           _frontRawData = rawText;
  //         } else {
  //           _backStructuredData = structured;
  //           _backRawData = rawText;
  //         }
  //       });
  //
  //       print("✅ OCR success for ${isFront ? "front" : "back"} image");
  //     } else {
  //       print("❌ Failed: ${response.statusCode} - ${response.reasonPhrase}");
  //     }
  //   } catch (e) {
  //     print("❌ Upload error: $e");
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }
  void showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _uploadImage(File image, bool isFront) async {
    setState(() => _isLoading = true);

    try {
      print("📤 Uploading image: ${image.path}");

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://sales.leisterindia.com/python/ocr'),
      );

      request.files.add(await http.MultipartFile.fromPath(
        'file',
        image.path,
        filename: 'scan.jpg',
        contentType: MediaType('image', 'jpeg'),
      ));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("📥 Response Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final rawText = jsonResponse['raw_data'] ?? '';
        final structured = jsonResponse['structured_data'] ?? {};
        final source = jsonResponse['source'] ?? 'unknown';

        print("✅ OCR Response Source: $source");
        print("🧾 Raw Text:\n$rawText");

        structured.forEach((key, value) {
          print("   $key: $value");
        });

        // ✅ UI notification based on source
        if (source == "qr") {
          showSnackbar("✅ QR code scanned successfully!");
        } else if (source == "ocr") {
          showSnackbar("🔍 Image scanned using OCR. No QR code detected.");
        } else {
          showSnackbar("⚠️ Unknown scan source.");
        }

        setState(() {
          if (isFront) {
            _frontStructuredData = structured;
            _frontRawData = rawText;
          } else {
            _backStructuredData = structured;
            _backRawData = rawText;
          }
        });

      } else {
        print("❌ Upload failed: ${response.statusCode}");
        showSnackbar("❌ Upload failed. Try again later.");
      }
    } catch (e) {
      print("⚠️ Upload error: $e");
      showSnackbar("⚠️ Something went wrong during upload.");
    } finally {
      setState(() => _isLoading = false);
    }
  }



  Map<String, dynamic> _mergeStructuredData(
      Map<String, dynamic>? front, Map<String, dynamic>? back) {
    final combined = <String, dynamic>{};

    if (front != null) {
      front.forEach((key, value) {
        if (value != null && value.toString().trim().isNotEmpty) {
          combined[key] = value;
        }
      });
    }

    if (back != null) {
      back.forEach((key, value) {
        if ((combined[key] == null || combined[key].toString().trim().isEmpty) &&
            value != null &&
            value.toString().trim().isNotEmpty) {
          combined[key] = value;
        }
      });
    }

    return combined;
  }

  Widget _buildStructuredCard(
      File image, String? rawText, Map<String, dynamic> data, String title) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("$title Side", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(image, height: 180, fit: BoxFit.cover),
            ),
            SizedBox(height: 10),
            Text("Raw OCR Text:", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            SelectableText(rawText ?? "No text found", style: TextStyle(fontSize: 14)),
            SizedBox(height: 10),
            Text("Structured Data:", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            ...data.entries.map((e) => Text("${e.key}: ${e.value ?? ''}")),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final bool hasData = _frontStructuredData != null || _backStructuredData != null;
    return WillPopScope(
        onWillPop: () async {
          // Navigator.pop(context);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ExhibitionDetails(
                exhibitionId: widget.exhibitionId,
              ),
            ),
          );
          return false;
        },
    child:  Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xffB40028),
        title: Text(
          'Scan Business Card',
          style: TextStyle(
            fontSize: 22,
            color: Colors.white,
            fontFamily: 'Poppins',
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          color: Colors.white,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ExhibitionDetails(
                  exhibitionId: widget.exhibitionId,
                ),
              ),
            );
          },
        ),
      ),

      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickImage(true, ImageSource.gallery),
                  icon: Icon(Icons.photo),
                  label: Text("Front Gallery"),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(false, ImageSource.gallery),
                  icon: Icon(Icons.photo_library),
                  label: Text("Back Gallery"),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(true, ImageSource.camera),
                  icon: Icon(Icons.camera_alt),
                  label: Text("Front Camera"),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(false, ImageSource.camera),
                  icon: Icon(Icons.camera),
                  label: Text("Back Camera"),
                ),
              ],
            ),
            SizedBox(height: 20),
            if (_frontStructuredData != null && _frontImage != null)
              _buildStructuredCard(_frontImage!, _frontRawData, _frontStructuredData!, "Front"),
            if (_backStructuredData != null && _backImage != null)
              _buildStructuredCard(_backImage!, _backRawData, _backStructuredData!, "Back"),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: hasData
                  ? () {
                final combinedData = _mergeStructuredData(
                  _frontStructuredData,
                  _backStructuredData,
                );

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>  ExhibitionFab(
                      scannedText: (_frontRawData ?? '') + "\n" + (_backRawData ?? ''),
                      exhibitionId: widget.exhibitionId,
                      structuredData: combinedData,
                    ),
                  ),
                );
              }
                  : null,
              child: Text("Next"),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: hasData ? Color(0xffB40028) : Colors.grey,
                foregroundColor: Colors.white,
              ),
            )
          ],
        ),
      ),
    ),
    );
  }
}