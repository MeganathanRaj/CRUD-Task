import 'dart:io';

import 'package:api_crud_task/home_page.dart';
import 'package:api_crud_task/services/api_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ScreenPage extends StatefulWidget {
  const ScreenPage({super.key});

  @override
  State<ScreenPage> createState() => _ScreenPageState();
}

class LabTestModel {
  final int id;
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
    required this.id,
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
          // ✅ Safely handle missing or null reference ranges
          int minR = 0;
          int maxR = 0;
          if (e.referenceRange.isNotEmpty && e.referenceRange.contains('-')) {
            final range = e.referenceRange.split('-');
            minR = int.tryParse(range[0]) ?? 0;
            maxR = int.tryParse(range[1]) ?? 0;
          }

          return LabTestModel(
            id: e.id,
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
            minRange: minR,
            maxRange: maxR,
            subTests: e.subTests.map((s) => s.subTestName).toList(),
            // ✅ Safely handle null/empty subChild values without crashing
            options: e.subTests.map((s) {
              if (s.subChild.isEmpty) return <String>[];
              return s.subChild.split(',');
            }).toList(),
            images: [],
          );
        }).toList();

        isLoading = false;
      });
    } catch (e) {
      print("Error fetching lab tests: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  String getSpecimen(int val) {
    switch (val) {
      case 1:
        return "Blood";
      case 2:
        return "Tissue";
      case 3:
        return "Sputum";
      default:
        return "Unknown";
    }
  }

  String getContainer(int val) {
    switch (val) {
      case 1:
        return "Tube";
      case 2:
        return "Bottle";
      case 3:
        return "Box";
      default:
        return "Unknown";
    }
  }

  void showOptions(LabTestModel item) {
    HapticFeedback.vibrate();

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 160,
          child: Column(
            children: [
              /// EDIT
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text("Edit"),
                onTap: () async {
                  Navigator.pop(context);

                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomePage(
                        isEdit: true,
                        labTest: item,
                      ),
                    ),
                  );

                  if (result == true) {
                    fetchLabTests();
                  }
                },
              ),

              /// DELETE
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Delete"),
                onTap: () async {
                  Navigator.pop(context);

                  // bool success = await ApiService.deleteLabTest(item.id);

                  // if (success) {
                  //   fetchLabTests();
                  //   ScaffoldMessenger.of(context).showSnackBar(
                  //     const SnackBar(content: Text("Deleted")),
                  //   );
                  // }
                  bool success = await ApiService.deleteLabTest(item.id);

                  if (success) {
                    fetchLabTests(); // refresh list
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Lab Test Deleted Successfully")),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Delete Failed")),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text(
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
          padding: const EdgeInsets.all(20),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: labTests.length,
                  itemBuilder: (context, index) {
                    final item = labTests[index];

                    return GestureDetector(
                      onLongPress: (){
                        showOptions(item);
                      },
                      child: Card(
                        elevation: 10,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Test Name : ${item.testName}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "Test Code : ${item.testCode}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text("Description : ${item.description}"),
                              const Divider(thickness: 2),
                      
                              // ✅ Used your getter methods here!
                              Text(
                                "Specimen Type : ${getSpecimen(item.specimen)}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "Container : ${getContainer(item.container)}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                      
                              Text(
                                "Volume : ${item.volume} ml",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const Divider(thickness: 2),
                              Text(
                                "Method : ${item.method}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "Instrument / Bench : ${item.instrument}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "Order : ${item.orderOfDraw}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const Divider(thickness: 2),
                              Text(
                                "Additive: ${item.additive}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "Instruction: ${item.instruction}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const Divider(thickness: 2),
                              Text(
                                "Price: ₹${item.price}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "Range: ${item.minRange} - ${item.maxRange}",
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const Divider(thickness: 2),
                      
                              ...List.generate(item.subTests.length, (i) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("• ${item.subTests[i]}"),
                                    ...item.options[i].map(
                                          (opt) => Padding(
                                        padding: const EdgeInsets.only(left: 15),
                                        child: Text("- $opt"),
                                      ),
                                    ),
                                  ],
                                );
                              }),
                      
                              const SizedBox(height: 10),
                      
                              if (item.images.isNotEmpty)
                                SizedBox(
                                  height: 100,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: item.images.length,
                                    itemBuilder: (context, imgIndex) {
                                      return Container(
                                        margin: const EdgeInsets.only(right: 10),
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
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        height: 100,
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 15,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );

            if (result == true) {
              setState(() {
                isLoading = true;
              });
              await fetchLabTests();
            }
          },
          child: const Text(
            "Add Lab Test",
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}