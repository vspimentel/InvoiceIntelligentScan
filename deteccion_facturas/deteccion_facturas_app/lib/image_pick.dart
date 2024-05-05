import 'dart:io';
import 'dart:convert';

import 'package:deteccion_facturas_app/extracted_data.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import 'common.dart';

class ImagePick extends StatefulWidget {
  const ImagePick({super.key});
  @override
  State<ImagePick> createState() => _ImagePickState();
}

class _ImagePickState extends State<ImagePick> {
  File? image;
  bool isDisabled = true;
  int? error;
  Map<String, dynamic>? responseMap;
  String urlString = 'https://xlf0fgzd-5000.brs.devtunnels.ms/';
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Styles.myColors['dark_red'],
        title: Center(
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('Extracción de Datos',
                style: TextStyle(
                    fontFamily: 'Montserrat',
                    color: Styles.myColors['white'],
                    fontSize: 16)),
            const SizedBox(width: 35),
            IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.settings,
                  color: Styles.myColors['white'],
                ))
          ]),
        ),
      ),
      body: isLoading
          ? Center(
              child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: Styles.myColors['dark_red'],
                ),
                const SizedBox(height: 15),
                Text(
                  'Extrayendo datos...',
                  style: TextStyle(
                      color: Styles.myColors['dark_red'],
                      fontSize: 18,
                      fontFamily: 'Montserrat'),
                )
              ],
            ))
          : Center(
              child: ListView(
                children: [
                  Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 100, horizontal: 40),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              image != null
                                  ? Container(
                                      width: 280,
                                      height: 375,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(13),
                                          color: Styles.myColors['red']),
                                    )
                                  : const SizedBox(),
                              image != null
                                  ? Container(
                                      width: 280,
                                      height: 375,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(13),
                                          border: Border.all(
                                              color:
                                                  Styles.myColors['dark_red']!,
                                              width: 3)),
                                      child: Image.file(image!),
                                    )
                                  : const SizedBox(),
                              image == null
                                  ? DottedBorder(
                                      borderType: BorderType.RRect,
                                      color: Styles.myColors['dark_red']!,
                                      strokeWidth: 3,
                                      dashPattern: const [10, 10],
                                      radius: const Radius.circular(13),
                                      child: SizedBox(
                                        width: 280,
                                        height: 370,
                                        child: Center(
                                            child: Column(
                                          children: [
                                            const SizedBox(height: 100),
                                            SvgPicture.asset(
                                              'assets/images/image.svg',
                                              width: 120,
                                              colorFilter: ColorFilter.mode(
                                                  Styles.myColors['gray']!,
                                                  BlendMode.srcIn),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              'Agregue una imagen',
                                              style: TextStyle(
                                                  color:
                                                      Styles.myColors['gray'],
                                                  fontFamily: 'Montserrat',
                                                  fontSize: 19),
                                            )
                                          ],
                                        )),
                                      ),
                                    )
                                  : const SizedBox(),
                              Positioned(
                                  right: 15,
                                  bottom: 15,
                                  child: Container(
                                    width: 110,
                                    height: 41,
                                    decoration: BoxDecoration(
                                      color: Styles.myColors['dark_red'],
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color.fromRGBO(
                                              0, 0, 0, 0.25), // Shadow color
                                          offset: Offset(0, 4), // Offset (x, y)
                                          blurRadius: 4, // Blur radius
                                          spreadRadius: 0, // Spread radius
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          IconButton(
                                              onPressed: () {
                                                takePicture();
                                              },
                                              icon: Icon(Icons.camera_alt,
                                                  color: Styles
                                                      .myColors['white'])),
                                          Container(
                                            width: 1,
                                            height: 41,
                                            color: Styles.myColors['white'],
                                          ),
                                          IconButton(
                                              onPressed: () {
                                                pickFromGallery();
                                              },
                                              icon: Icon(
                                                  Icons.image_search_outlined,
                                                  color: Styles
                                                      .myColors['white'])),
                                        ]),
                                  )),
                            ],
                          ),
                          const SizedBox(height: 55),
                          ElevatedButton(
                              onPressed: isDisabled
                                  ? null
                                  : () async {
                                      await requestPredictions(image!, context);
                                    },
                              style: ElevatedButton.styleFrom(
                                  disabledBackgroundColor:
                                      Styles.myColors['darkened_red'],
                                  elevation: isDisabled ? 0 : 5,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4)),
                                  backgroundColor: Styles.myColors['dark_red']),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.document_scanner_outlined,
                                    color: isDisabled
                                        ? Styles.myColors['gray']
                                        : Styles.myColors['white'],
                                  ),
                                  const SizedBox(width: 15),
                                  Text(
                                    'Extraer datos',
                                    style: TextStyle(
                                        color: isDisabled
                                            ? Styles.myColors['gray']
                                            : Styles.myColors['white'],
                                        fontFamily: 'Montserrat',
                                        fontSize: 19),
                                  )
                                ],
                              ))
                        ],
                      ))
                ],
              ),
            ),
    );
  }

  void pickFromGallery() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    setState(() {
      image = File(pickedImage!.path);
      isDisabled = false;
    });
  }

  void takePicture() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.camera);
    setState(() {
      image = File(pickedImage!.path);
      isDisabled = false;
    });
  }

  Future<void> requestPredictions(File image, BuildContext context) async {
    setState(() {
      isLoading = true;
      responseMap = null;
    });
    final url = Uri.parse(urlString);
    final request = http.MultipartRequest('POST', url);
    request.files.add(await http.MultipartFile.fromPath('image', image.path));
    final client = http.Client();
    final response =
        await client.send(request).timeout(const Duration(days: 1));
    if (response.statusCode == 200) {
      final body = await response.stream.bytesToString();
      final Map<String, dynamic> data = json.decode(body);
      setState(() {
        responseMap = data;
      });
    } else {
      setState(() {
        responseMap = {'error': response.statusCode};
      });
    }
    // ignore: use_build_context_synchronously
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return ExtractedData(image: image, response: responseMap!);
        },
      ),
    );
    isLoading = false;
  }
}
