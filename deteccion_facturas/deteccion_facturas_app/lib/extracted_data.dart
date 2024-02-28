import 'dart:convert';
import 'dart:io';

import 'package:deteccion_facturas_app/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_file/open_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:collection/collection.dart';
import 'package:excel/excel.dart' as xls;
import 'package:path_provider/path_provider.dart';

class ExtractedData extends StatefulWidget {
  const ExtractedData({super.key, required this.image, required this.response});
  final File image;
  final Map<String, dynamic> response;

  @override
  State<ExtractedData> createState() => _ExtractedDataState();
}

class _ExtractedDataState extends State<ExtractedData> {
  bool? isWide;
  bool isDisabled = true;
  int count = 0;
  TextEditingController nitController = TextEditingController();
  TextEditingController numController = TextEditingController();
  TextEditingController cufController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController ciController = TextEditingController();
  TextEditingController totController = TextEditingController();
  TextEditingController fisController = TextEditingController();
  TextEditingController codController = TextEditingController();
  String recovered = '';
  @override
  void initState() {
    checkWide(widget.image);
    checkList();
    if (widget.response.containsKey('NIT')) {
      nitController.text = widget.response['NIT'].toString();
    }
    if (widget.response.containsKey('NO')) {
      numController.text = widget.response['NO'].toString();
    }
    if (widget.response.containsKey('CUF')) {
      cufController.text = widget.response['CUF'].toString();
    }
    if (widget.response.containsKey('DATE')) {
      dateController.text = widget.response['DATE'].toString();
    }
    if (widget.response.containsKey('NAME')) {
      nameController.text = widget.response['NAME'].toString();
    }
    if (widget.response.containsKey('CI')) {
      ciController.text = widget.response['CI'].toString();
    }
    if (widget.response.containsKey('TOT')) {
      totController.text = widget.response['TOT'].toString();
    }
    if (widget.response.containsKey('FIS')) {
      fisController.text = widget.response['FIS'].toString();
    }
    if (widget.response.containsKey('COD')) {
      codController.text = widget.response['COD'].toString();
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Styles.myColors['dark_red'],
        title: Center(
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('Extraccion de Datos',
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
      body: isWide == null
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
              child: ListView(children: [
              Center(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 25, horizontal: 15),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: isWide! ? 375 : 280,
                            height: isWide! ? 280 : 375,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                color: Styles.myColors['red']),
                          ),
                          Container(
                            width: isWide! ? 375 : 280,
                            height: isWide! ? 280 : 375,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                    color: Styles.myColors['dark_red']!,
                                    width: 3)),
                            child: Image.file(widget.image),
                          )
                        ],
                      ),
                      const SizedBox(height: 25),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 0, horizontal: 30),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 270,
                              child: Text(
                                'Datos extraidos',
                                style: TextStyle(
                                    color: Styles.myColors['dark_red'],
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Montserrat'),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: 270,
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      width: 1,
                                      color: Styles.myColors['dark_red']!)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 20),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Numero de NIT',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: nitController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: nitController,
                                      onChanged: (text) {
                                        widget.response['NIT'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Numero de Factura',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: numController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: numController,
                                      onChanged: (text) {
                                        widget.response['NO'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Código de Autorización',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: cufController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: cufController,
                                      onChanged: (text) {
                                        widget.response['CUF'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Nombre del comprador',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: nameController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: nameController,
                                      onChanged: (text) {
                                        widget.response['NAME'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Fecha de Facturación',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: dateController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: dateController,
                                      onChanged: (text) {
                                        widget.response['DATE'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'CI/NIT del Comprador',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: ciController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: ciController,
                                      onChanged: (text) {
                                        widget.response['CI'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Importe total',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: totController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: totController,
                                      onChanged: (text) {
                                        widget.response['TOT'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Importe de credito fiscal',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: fisController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: fisController,
                                      onChanged: (text) {
                                        widget.response['FIS'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Código de Control',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Montserrat',
                                              color:
                                                  Styles.myColors['dark_red']),
                                        ),
                                        IconButton(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 5),
                                            constraints: const BoxConstraints(),
                                            style: const ButtonStyle(
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: codController.text));
                                            },
                                            icon: Icon(
                                              Icons.copy,
                                              color:
                                                  Styles.myColors['dark_red'],
                                              size: 20,
                                            ))
                                      ],
                                    ),
                                    TextField(
                                      controller: codController,
                                      onChanged: (text) {
                                        widget.response['COD'] = text;
                                      },
                                      decoration: InputDecoration(
                                          isDense: true,
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: Styles
                                                      .myColors['dark_red']!)),
                                          filled: true,
                                          fillColor:
                                              Styles.myColors['light_red'],
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 5, horizontal: 10)),
                                    ),
                                    const SizedBox(height: 20),
                                    ElevatedButton(
                                        onPressed: () {
                                          addFactura();
                                        },
                                        style: ElevatedButton.styleFrom(
                                            disabledBackgroundColor:
                                                Styles.myColors['darkened_red'],
                                            elevation: 5,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4)),
                                            backgroundColor:
                                                Styles.myColors['dark_red']),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.table_rows_outlined,
                                              size: 20,
                                              color: Styles.myColors['white'],
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              'Agregar a tabla',
                                              style: TextStyle(
                                                  color:
                                                      Styles.myColors['white'],
                                                  fontFamily: 'Montserrat',
                                                  fontSize: 17),
                                            )
                                          ],
                                        )),
                                    const SizedBox(height: 10),
                                    ElevatedButton(
                                        onPressed: isDisabled
                                            ? null
                                            : () {
                                                saveList();
                                              },
                                        style: ElevatedButton.styleFrom(
                                            disabledBackgroundColor:
                                                Styles.myColors['darkened_red'],
                                            elevation: isDisabled ? 0 : 5,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4)),
                                            backgroundColor:
                                                Styles.myColors['dark_red']),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.save,
                                              color: isDisabled
                                                  ? Styles.myColors['gray']
                                                  : Styles.myColors['white'],
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              'Guardar lista ($count)',
                                              style: TextStyle(
                                                  color: isDisabled
                                                      ? Styles.myColors['gray']
                                                      : Styles
                                                          .myColors['white'],
                                                  fontFamily: 'Montserrat',
                                                  fontSize: 17),
                                            )
                                          ],
                                        )),
                                    const SizedBox(height: 10),
                                    Text(recovered)
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ])),
    );
  }

  checkWide(File image) async {
    var decodedImage = await decodeImageFromList(image.readAsBytesSync());
    setState(() {
      if (decodedImage.width > decodedImage.height) {
        isWide = true;
      } else {
        isWide = false;
      }
    });
  }

  checkList() async {
    SharedPreferences saved = await SharedPreferences.getInstance();
    List<String>? facturas = saved.getStringList('facturas');
    if (facturas != null) {
      setState(() {
        isDisabled = false;
        count = facturas.length;
      });
    }
  }

  Future<void> addFactura() async {
    SharedPreferences saved = await SharedPreferences.getInstance();
    String factura = json.encode(widget.response);
    List<String>? facturas = saved.getStringList('facturas');
    if (facturas != null) {
      List<dynamic> facturasList =
          facturas.map((string) => json.decode(string)).toList();
      if (!facturasList.any((item) =>
          const DeepCollectionEquality().equals(item, json.decode(factura)))) {
        facturasList.add(factura);
        List<String> newFacturas =
            facturasList.map((map) => json.encode(map)).toList();

        saved.setStringList('facturas', newFacturas);
      } else {
        showToast('Factura ya agregada');
      }
    } else {
      List<String> newFacturas = [];
      newFacturas.add(factura);
      saved.setStringList('facturas', newFacturas);
    }
    checkList();
  }

  Future<void> saveList() async {
    SharedPreferences saved = await SharedPreferences.getInstance();
    List<String>? facturas = saved.getStringList('facturas');
    List<dynamic> facturasList =
        facturas!.map((string) => json.decode(string)).toList();
    var excel = xls.Excel.createExcel();
    var sheet = excel['Sheet1'];
    sheet.appendRow([
      'Nº',
      'NIT Proveedor',
      'Nº Factura',
      'N° Autorización / CUF',
      'Fecha Emisión',
      'Importe Total',
      'Código Control'
    ]);
    int i = 0;
    for (var factura in facturasList) {
      if (i > 0) {
        factura = jsonDecode(factura);
      }
      sheet.appendRow([
        i,
        factura['NIT'] ?? '',
        factura['NO'] ?? '',
        factura['CUF'] ?? '',
        factura['DATE'] ?? '',
        factura['FIS'] ?? factura['TOT'] ?? '',
        factura['COD'] ?? ''
      ]);
      i++;
    }
    Directory? downloadsFolder = await getDownloadsDirectory();
    String filename = '${downloadsFolder?.path}/plantilla.xlsx';

    File existingFile = File(filename);
    if (existingFile.existsSync()) {
      existingFile.deleteSync();
    }

    List<int>? encoded = excel.encode();
    File(filename)
      ..createSync(recursive: true)
      ..writeAsBytesSync(encoded!);
    showToast('Archivo guardado');
    OpenFile.open(filename);
  }

  showToast(text) {
    Fluttertoast.showToast(
      msg: text,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}
