import 'dart:io';

import 'package:api_crud_task/home_page.dart';
import 'package:api_crud_task/services/api_services.dart';
import 'package:flutter/material.dart';

class ScreenPage extends StatefulWidget {
  const ScreenPage({super.key});

  @override
  State<ScreenPage> createState() => _ScreenPageState();
}

class LabTestModel {
  final String testName;
  final String testCode;
  final String description;
  final int specimen;
  final int container;
  final String method;
  final String instrument;
  final String orderOfDraw;
  final String additive;
  final String instruction;
  final int volume;
  final int price;
  final int minRange;
  final int maxRange;
  final List<File> images;

  final List<String> subTests;
  final List<List<String>> options;

  LabTestModel({
    required this.testName,
    required this.testCode,
    required this.description,
    required this.specimen,
    required this.container,
    required this.method,
    required this.instrument,
    required this.orderOfDraw,
    required this.additive,
    required this.instruction,
    required this.volume,
    required this.price,
    required this.minRange,
    required this.maxRange,
    required this.subTests,
    required this.options,
    required this.images,
  });
}

class _ScreenPageState extends State<ScreenPage> {
  List<LabTestModel> labTests = [];
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    fetchLabTests();
  }

  Future<void> fetchLabTests() async {
    try {
      final data = await ApiService.getLabTests();

      setState(() {
        labTests = data.map((e) {
          return LabTestModel(
            testName: e.testName,
            testCode: e.testCode,
            description: e.description,
            specimen: e.specimenType,
            container: e.container,
            method: e.method,
            instrument: e.instrument,
            orderOfDraw: e.orderOfDraw,
            additive: e.additive,
            instruction: e.instruction,
            volume: int.tryParse(e.volumeMl) ?? 0,
            price: e.price,
            minRange: 0,
            maxRange: 0,
            subTests: e.subTests.map((s) => s.subTestName).toList(),
            options: e.subTests.map((s) => s.subChild.split(',')).toList(),
            images: [],
          );
        }).toList();

        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: Text(
          "Add Task Details",
          style: TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: labTests.length,
                    itemBuilder: (context, index) {
                      final item = labTests[index];

                      return Card(
                        elevation: 10,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                            padding: EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Test Name : ${item.testName}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Text("Test Code : ${item.testCode}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Text("Description : ${item.description}"),
                              Divider(thickness: 2),
                              Text("Specimen Type : ${item.specimen}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Text("Container : ${item.container}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Text("Volume : ${item.volume} ml", style: TextStyle(fontWeight: FontWeight.w500),),
                              Divider(thickness: 2),
                              Text("Method : ${item.method}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Text("Instrument / Bench : ${item.instrument}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Text("Order : ${item.orderOfDraw}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Divider(thickness: 2),
                              Text("Additive: ${item.additive}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Text("Instruction: ${item.instruction}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Divider(thickness: 2),
                              Text("Price: ₹${item.price}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Text("Range: ${item.minRange} - ${item.maxRange}", style: TextStyle(fontWeight: FontWeight.w500),),
                              Divider(thickness: 2),

                              ...List.generate(item.subTests.length, (i) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("• ${item.subTests[i]}"),

                                    ...item.options[i].map((opt) =>
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text("- $opt"),
                                        ))
                                  ],
                                );
                              }),

                              SizedBox(height: 10),

                              if (item.images.isNotEmpty)
                                SizedBox(
                                  height: 100,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: item.images.length,
                                    itemBuilder: (context, imgIndex) {
                                      return Container(
                                        margin: EdgeInsets.only(right: 10),
                                        width: 100,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.file(
                                            item.images[imgIndex],
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),



                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
          ),
      ),
      bottomNavigationBar: Container(
        height: 100,
        width: double.infinity,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 15,
              offset: Offset(0, -4)
            )
          ]
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30)
            )
          ),
          onPressed: () async {
            final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => HomePage()));
            if (result != null) {
              setState(() {
                labTests.add(result);
              });
            }
          },
          child: Text(
            "Add Lab Test",
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w500, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
