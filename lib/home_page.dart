import 'dart:io';
import 'package:api_crud_task/screen.dart';
import 'package:api_crud_task/services/api_services.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:developer' as developer;

class HomePage extends StatefulWidget {
  final bool isEdit;
  final LabTestModel? labTest;
  const HomePage({super.key, this.isEdit = false, this.labTest});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController testNameController = TextEditingController();
  final TextEditingController testCodeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController additiveController = TextEditingController();
  final TextEditingController methodController = TextEditingController();
  final TextEditingController instructController = TextEditingController();
  List<TextEditingController> categoryController = [TextEditingController()];
  List<List<TextEditingController>> optionControllers = [
    [TextEditingController()],
  ];
  String? selectedSpecimen;
  String? selectedContainer;
  String? selectedInstrument;
  String? selectedOrderList;
  bool isOpen = false;
  bool inOpen = false;
  bool benchOpen = false;
  bool orderOpen = false;
  File? selectedFile;
  // final List<String> specimenList = ['Blood', 'Tissue', 'Sputum'];
  // final List<String> containerList = ['Tube', 'Bottle', 'Box'];

  final Map<String, int> specimenMap = {
    'Blood': 1,
    'Tissue': 2,
    'Sputum': 3,
  };

  final Map<String, int> containerMap = {
    'Tube': 1,
    'Bottle': 2,
    'Box': 3,
  };

  /// ---------------- Category Text --------------------//

  void addSubTest() {
    setState(() {
      categoryController.add(TextEditingController());
      optionControllers.add([TextEditingController()]);
    });
  }

  void removeSubTest(int index) {
    setState(() {
      categoryController[index].dispose();
      categoryController.removeAt(index);

      for (var c in optionControllers[index]) {
        c.dispose();
      }
      optionControllers.removeAt(index);
    });
  }

  void addOption(int subIndex) {
    setState(() {
      optionControllers[subIndex].add(TextEditingController());
    });
  }

  void removeOption(int subIndex, int optIndex) {
    setState(() {
      optionControllers[subIndex][optIndex].dispose();
      optionControllers[subIndex].removeAt(optIndex);
    });
  }

  /// --------------- Volume Controller ----------------//
  TextEditingController volumeController = TextEditingController(text: "0");

  int get volume => int.tryParse(volumeController.text) ?? 0;

  void increment() {
    int current = volume;
    volumeController.text = (current + 1).toString();
  }

  void decrement() {
    int current = volume;
    if (current > 0) {
      volumeController.text = (current - 1).toString();
    }
  }

  /// ------------ Price Controller --------------- //
  final TextEditingController priceController = TextEditingController(
    text: "0",
  );

  int get priceVolume => int.tryParse(priceController.text) ?? 0;

  void priceIncrement() {
    int current = priceVolume;
    priceController.text = (current + 1).toString();
  }

  void priceDecrement() {
    int current = priceVolume;
    if (current > 0) {
      priceController.text = (current - 1).toString();
    }
  }

  /// ------------ Range Controller Minimum Value--------------- //
  final TextEditingController rangeController = TextEditingController(
    text: "0",
  );

  int get rangeVolume => int.tryParse(rangeController.text) ?? 0;

  void rangeIncrement() {
    int current = rangeVolume;
    rangeController.text = (current + 1).toString();
  }

  void rangeDecrement() {
    int current = rangeVolume;
    if (current > 0) {
      rangeController.text = (current - 1).toString();
    }
  }

  /// ------------ Range Controller Maximum Value--------------- //
  final TextEditingController maximumController = TextEditingController(
    text: "0",
  );

  int get rangemaxVolume => int.tryParse(maximumController.text) ?? 0;

  void maxIncrement() {
    int current = rangemaxVolume;
    maximumController.text = (current + 1).toString();
  }

  void maxDecrement() {
    int current = rangemaxVolume;
    if (current > 0) {
      maximumController.text = (current - 1).toString();
    }
  }

  /// ---------------- Instrument List --------------- //
  final ScrollController _scrollController = ScrollController();
  List<String> instrumentList = [
    "Hematology Analyzer",
    "Biochemistry Analyzer",
    "Immunoassay Analyzer",
    "Electrolyte Analyzer",
    "Blood Gas Analyzer",
    "Coagulation Analyzer",
    "Urine Analyzer",
    "Microscope",
    "PCR Machine",
    "ELISA Reader",
    "Culture Bench",
    "Histopathology Bench",
  ];

  /// ------------- Order of Draw List -------------//
  // List<String> orderOfDrawList = [
  //   "Blood Culture (Yellow)",
  //   "Sodium Citrate (Light Blue)",
  //   "Serum (Red / Gold)",
  //   "Heparin (Green)",
  //   "EDTA (Lavender)",
  //   "Fluoride (Gray)",
  // ];

  final Map<String, int> orderOfDrawMap = {
    "Blood Culture (Yellow)": 1,
    "Sodium Citrate (Light Blue)": 2,
    "Serum (Red / Gold)": 3,
    "Heparin (Green)": 4,
    "EDTA (Lavender)": 5,
    "Fluoride (Gray)": 6,
  };

  List<File> selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  /// Pick Multiple Images (Gallery Only)
  Future<void> pickImage() async {
    final List<XFile>? images = await _picker.pickMultiImage();

    if (images != null && images.isNotEmpty) {
      setState(() {
        selectedImages.addAll(
          images.map((e) => File(e.path)),
        );
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No images selected")),
      );
    }
  }

  /// Remove Image
  void removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  @override
  void initState() {
    super.initState();

    if (widget.isEdit && widget.labTest != null) {
      final data = widget.labTest!;

      /// TEXT FIELDS
      testNameController.text = data.testName;
      testCodeController.text = data.testCode;
      descriptionController.text = data.description;
      methodController.text = data.method;
      additiveController.text = data.additive;
      instructController.text = data.instruction;

      volumeController.text = data.volume.toString();
      priceController.text = data.price.toString();


      rangeController.text = data.minRange.toString();
      maximumController.text = data.maxRange.toString();

      selectedSpecimen = specimenMap.entries
          .firstWhere((e) => e.value == data.specimen,
          orElse: () => const MapEntry("Blood", 1))
          .key;

      selectedContainer = containerMap.entries
          .firstWhere((e) => e.value == data.container,
          orElse: () => const MapEntry("Tube", 1))
          .key;

      selectedInstrument = data.instrument;

      selectedOrderList = orderOfDrawMap.entries
          .firstWhere((e) => e.value.toString() == data.orderOfDraw,
          orElse: () => const MapEntry("Blood Culture (Yellow)", 1))
          .key;

      /// SUB TESTS
      categoryController = data.subTests
          .map((e) => TextEditingController(text: e))
          .toList();

      optionControllers = data.options.map((optList) {
        return optList
            .map((e) => TextEditingController(text: e))
            .toList();
      }).toList();

      /// IMAGES (if needed later)
      selectedImages = data.images;
    }
  }

  List<String> existingImages = [];

  Future<void> handleUpdate() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isOpen = true); // Using your loading state variable

      // 1. Prepare SubTests list in the format the API expects
      List<Map<String, dynamic>> subTestData = [];
      for (int i = 0; i < categoryController.length; i++) {
        subTestData.add({
          "sub_test_name": categoryController[i].text,
          // Combine options into a comma-separated string if that's what your backend uses
          "sub_child": optionControllers[i].map((e) => e.text).join(','),
        });
      }

      // 2. Call the update service
      bool success = await ApiService.updateLabTest(
        id: widget.labTest!.id,
        testName: testNameController.text,
        testCode: testCodeController.text,
        description: descriptionController.text,
        specimenType: specimenMap[selectedSpecimen] ?? 1,
        container: containerMap[selectedContainer] ?? 1,
        volumeMl: volumeController.text,
        method: methodController.text,
        price: int.tryParse(priceController.text) ?? 0,
        orderOfDraw: orderOfDrawMap[selectedOrderList] ?? 1,
        instrument: selectedInstrument ?? "",
        additive: additiveController.text,
        instruction: instructController.text,
        referenceRange: "${rangeController.text}-${maximumController.text}",
        status: "active", // Or your dynamic status
        subTests: subTestData,
        // document: selectedImages.isNotEmpty ? selectedImages.first : null,
      );

      setState(() => isOpen = false);

      if (success) {
        if (mounted) {
          Navigator.pop(context, true); // Send 'true' back to ScreenPage to trigger refresh
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Test Updated Successfully!")),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Update Failed")),
          );
        }
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text(
          "Add Lab Test",
          style: TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _label("Test Name"),
                      const SizedBox(height: 10),
                      _outlinedField(testNameController),
                      const SizedBox(height: 20),

                      _label("Test Code"),
                      const SizedBox(height: 10),
                      _outlinedField(testCodeController),
                      const SizedBox(height: 20),

                      _label("Category"),
                      const SizedBox(height: 10),
                      // Row(
                      //   children: [
                      //     Column(
                      //       children: [
                      //         ...List.generate(categoryController.length, (
                      //           index,
                      //         ) {
                      //           return Padding(
                      //             padding: const EdgeInsets.all(1.0),
                      //             child: Row(
                      //               children: [
                      //                 Expanded(
                      //                   child: TextFormField(
                      //                     controller: categoryController[index],
                      //                     decoration: InputDecoration(
                      //                       hintText: "Enter Sub Test",
                      //                       border: OutlineInputBorder(
                      //                         borderRadius: BorderRadius.circular(10),
                      //                         borderSide: BorderSide(
                      //                           color: Colors.grey,
                      //                           width: 2,
                      //                         ),
                      //                       ),
                      //                       enabledBorder: OutlineInputBorder(
                      //                         borderRadius: BorderRadius.circular(10),
                      //                         borderSide: const BorderSide(
                      //                           color: Colors.grey,
                      //                           width: 2,
                      //                         ),
                      //                       ),
                      //                     ),
                      //                   ),
                      //                 ),
                      //                 const SizedBox(width: 10),
                      //                 CircleAvatar(
                      //                   radius: 16,
                      //                   backgroundColor: Colors.red,
                      //                   child: IconButton(
                      //                     padding: EdgeInsets.zero,
                      //                     icon: const Icon(
                      //                       Icons.close,
                      //                       size: 16,
                      //                       color: Colors.white,
                      //                     ),
                      //                     onPressed: () => removeSubTest(index),
                      //                   ),
                      //                 ),
                      //               ],
                      //             ),
                      //           );
                      //         }),
                      //         const SizedBox(height: 10),
                      //         Row(
                      //           children: [
                      //             SizedBox(
                      //               height: 40,
                      //               child: ElevatedButton(
                      //                 style: ElevatedButton.styleFrom(
                      //                   backgroundColor: Colors.green,
                      //                   shape: RoundedRectangleBorder(
                      //                     borderRadius: BorderRadius.circular(30),
                      //                   ),
                      //                 ),
                      //                 onPressed: addSubTest,
                      //                 child: const Text(
                      //                   "Add Sub Test",
                      //                   style: TextStyle(
                      //                     fontSize: 12.0,
                      //                     fontWeight: FontWeight.w500,
                      //                     color: Colors.white,
                      //                   ),
                      //                 ),
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //       ],
                      //     ),
                      //   ],
                      // ),
                      // ── Category Section ──
                      Column(
                        children: [
                          ...List.generate(categoryController.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ── Sub Test Row ──
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: categoryController[index],
                                          decoration: InputDecoration(
                                            hintText: "Enter Sub Test",
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              borderSide: const BorderSide(
                                                color: Colors.grey,
                                                width: 2,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              borderSide: const BorderSide(
                                                color: Colors.grey,
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: Colors.red,
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          icon: const Icon(
                                            Icons.close,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          onPressed: () => removeSubTest(index),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 6),

                                  // ── Options List ──
                                  ...List.generate(optionControllers[index].length, (
                                    optIndex,
                                  ) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        left: 20.0,
                                        top: 4.0,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              controller:
                                                  optionControllers[index][optIndex],
                                              decoration: InputDecoration(
                                                hintText:
                                                    "Enter Option ${optIndex + 1}",
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                    color: Colors.grey,
                                                    width: 2,
                                                  ),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                      borderSide:
                                                          const BorderSide(
                                                            color: Colors.grey,
                                                            width: 2,
                                                          ),
                                                    ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor: Colors.red,
                                            child: IconButton(
                                              padding: EdgeInsets.zero,
                                              icon: const Icon(
                                                Icons.close,
                                                size: 16,
                                                color: Colors.white,
                                              ),
                                              onPressed: () =>
                                                  removeOption(index, optIndex),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),

                                  // ── Add Option Button ──
                                  Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 20.0,
                                          top: 8.0,
                                        ),
                                        child: SizedBox(
                                          height: 35,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                              ),
                                            ),
                                            onPressed: () => addOption(index),
                                            child: const Text(
                                              "Add Option",
                                              style: TextStyle(
                                                fontSize: 12.0,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),

                      // ── Add Sub Test Button ──
                      Column(
                        children: [
                          Container(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              height: 40,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                onPressed: addSubTest,
                                child: const Text(
                                  "Add Sub Test",
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      _label("Description"),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: "Description",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.grey,
                              width: 2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.grey,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      _label("Specimen Type"),
                      const SizedBox(height: 10),
                      Column(
                        children: [
                          _customDropdown(
                            selected: selectedSpecimen,
                            isOpen: isOpen,
                            onTap: () => setState(() => isOpen = !isOpen),
                          ),
                          const SizedBox(height: 20),
                          if (isOpen)
                            _dropdownList(specimenMap.keys.toList(), (item) {
                              setState(() {
                                selectedSpecimen = item;
                                isOpen = false;
                              });
                            }),
                        ],
                      ),

                      _label("Container"),
                      const SizedBox(height: 10),
                      Column(
                        children: [
                          _customDropdown(
                            selected: selectedContainer,
                            isOpen: inOpen,
                            onTap: () => setState(() => inOpen = !inOpen),
                          ),
                          const SizedBox(height: 20),
                          if (inOpen)
                            _dropdownList(containerMap.keys.toList(), (item) {
                              setState(() {
                                selectedContainer = item;
                                inOpen = false;
                              });
                            }),
                        ],
                      ),

                      _label("Volume (ml)"),
                      const SizedBox(height: 10),
                      _spinnerField(
                        controller: volumeController,
                        onIncrement: increment,
                        onDecrement: decrement,
                        hint: "Enter Volume",
                      ),
                      const SizedBox(height: 20),

                      _label("Method"),
                      const SizedBox(height: 10),
                      _outlinedField(methodController),
                      const SizedBox(height: 20),

                      _label("Instrument / Bench"),
                      const SizedBox(height: 10),
                      Column(
                        children: [
                          _customDropdown(
                            selected: selectedInstrument,
                            isOpen: benchOpen,
                            onTap: () => setState(() => benchOpen = !benchOpen),
                          ),
                          const SizedBox(height: 20),
                          if (benchOpen)
                            _scrollableDropdownList(
                              items: instrumentList,
                              scrollController: _scrollController,
                              onSelect: (item) {
                                setState(() {
                                  selectedInstrument = item;
                                  benchOpen = false;
                                });
                              },
                            ),
                        ],
                      ),

                      // ── Order of Draw ──
                      _label("Order of Draw"),
                      const SizedBox(height: 10),
                      Column(
                        children: [
                          _customDropdown(
                            selected: selectedOrderList,
                            isOpen: orderOpen,
                            onTap: () => setState(() => orderOpen = !orderOpen),
                          ),
                          const SizedBox(height: 20),
                          if (orderOpen)
                            _scrollableDropdownList(
                              items: orderOfDrawMap.keys.toList(),
                              scrollController: _scrollController,
                              onSelect: (item) {
                                setState(() {
                                  selectedOrderList = item;
                                  orderOpen = false;
                                });
                              },
                            ),
                        ],
                      ),

                      _label("Additive"),
                      const SizedBox(height: 10),
                      _outlinedField(
                        additiveController,
                        hint: "e.g EDTA, Sodium Citrate",
                      ),
                      const SizedBox(height: 20),

                      _label("Instruction"),
                      const SizedBox(height: 10),
                      _outlinedField(instructController),
                      const SizedBox(height: 20),

                      _label("Price"),
                      const SizedBox(height: 10),
                      _spinnerField(
                        controller: priceController,
                        onIncrement: priceIncrement,
                        onDecrement: priceDecrement,
                      ),
                      const SizedBox(height: 20),

                      _label("Reference Range"),
                      const SizedBox(height: 10),
                      _spinnerField(
                        controller: rangeController,
                        onIncrement: rangeIncrement,
                        onDecrement: rangeDecrement,
                        hint: "Minimum Value",
                      ),
                      const SizedBox(height: 20),
                      _spinnerField(
                        controller: maximumController,
                        onIncrement: maxIncrement,
                        onDecrement: maxDecrement,
                        hint: "Maximum Value",
                      ),
                      const SizedBox(height: 20),
                      Column(
                        children: [
                          /// 🔹 Upload Box
                          GestureDetector(
                            onTap: pickImage,
                            child: DottedBorder(
                              child: Container(
                                height: 150,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.cloud_upload,
                                      size: 40,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      "Upload Image",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          /// Image Preview List
                          if (selectedImages.isNotEmpty)
                            SizedBox(
                              height: 100,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: selectedImages.length,
                                itemBuilder: (context, index) {
                                  return Stack(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(right: 10),
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.file(
                                            selectedImages[index],
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),

                                      Positioned(
                                        top: -5,
                                        right: -5,
                                        child: GestureDetector(
                                          onTap: () => removeImage(index),
                                          child: Container(
                                            height: 26,
                                            width: 26,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.grey.shade300,
                                                width: 1,
                                              ),
                                              boxShadow: const [
                                                BoxShadow(
                                                  color: Colors.black12,
                                                  blurRadius: 3,
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 16,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            )
                        ],
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 35,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade200,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              onPressed: () {},
                              child: const Text(
                                "Close",
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 35,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigoAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              onPressed: () async {
                                if (!_formKey.currentState!.validate()) return;

                                List<Map<String, dynamic>> subTests = [];

                                for (int i = 0; i < categoryController.length; i++) {
                                  subTests.add({
                                    "sub_test_name": categoryController[i].text,
                                    "sub_options": optionControllers[i].map((e) => e.text).toList(),
                                    "sub_child": optionControllers[i].map((e) => "").toList(),
                                  });
                                }

                                bool success;

                                if (widget.isEdit) {
                                  print("Update if condition called");
                                  /// UPDATE API CALL
                                  success = await ApiService.updateLabTest(
                                    id: widget.labTest!.id,
                                    testName: testNameController.text,
                                    testCode: testCodeController.text,
                                    description: descriptionController.text,
                                    specimenType: specimenMap[selectedSpecimen] ?? 0,
                                    container: containerMap[selectedContainer] ?? 0,
                                    orderOfDraw: orderOfDrawMap[selectedOrderList] ?? 0,
                                    volumeMl: volumeController.text,
                                    method: methodController.text,
                                    price: priceVolume,
                                    instrument: selectedInstrument ?? "",
                                    additive: additiveController.text,
                                    instruction: instructController.text,
                                    referenceRange:
                                    "${rangeController.text}-${maximumController.text}",
                                    status: "Active",
                                    subTests: subTests,
                                    document:
                                    selectedImages.isNotEmpty ? selectedImages.first : null,
                                  );
                                } else {
                                  /// CREATE API CALL
                                  success = await ApiService.createLabTest(
                                    testName: testNameController.text,
                                    testCode: testCodeController.text,
                                    description: descriptionController.text,
                                    specimenType: specimenMap[selectedSpecimen] ?? 0,
                                    container: containerMap[selectedContainer] ?? 0,
                                    orderOfDraw: orderOfDrawMap[selectedOrderList] ?? 0,
                                    volumeMl: volumeController.text,
                                    method: methodController.text,
                                    price: priceVolume,
                                    instrument: selectedInstrument ?? "",
                                    additive: additiveController.text,
                                    instruction: instructController.text,
                                    referenceRange:
                                    "${rangeController.text}-${maximumController.text}",
                                    status: "Active",
                                    subTests: subTests,
                                    document:
                                    selectedImages.isNotEmpty ? selectedImages.first : null,
                                  );
                                }

                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(widget.isEdit ? "Updated" : "Created"),
                                    ),
                                  );
                                  Navigator.pop(context, true);
                                } else {
                                  print(success);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Failed")),
                                  );
                                }
                              },
                              child: Text(
                                widget.isEdit ? "Update Lab Test" : "Add Lab Test",
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(fontSize: 12.0, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _outlinedField(TextEditingController controller, {String? hint}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey, width: 2),
        ),
      ),
    );
  }

  Widget _customDropdown({
    required String? selected,
    required bool isOpen,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selected ?? "Select",
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
          ],
        ),
      ),
    );
  }

  Widget _dropdownList(List<String> items, ValueChanged<String> onSelect) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: items.map((item) {
          return InkWell(
            onTap: () => onSelect(item),
            child: Container(
              height: 50,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                item,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _scrollableDropdownList({
    required List<String> items,
    required ScrollController scrollController,
    required ValueChanged<String> onSelect,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Scrollbar(
          controller: scrollController,
          thumbVisibility: true,
          thickness: 5,
          radius: const Radius.circular(10),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: items.map((item) {
                return InkWell(
                  onTap: () => onSelect(item),
                  child: Container(
                    height: 50,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _spinnerField({
    required TextEditingController controller,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    String? hint,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
              ),
              style: const TextStyle(fontSize: 16.0),
            ),
          ),
          InkWell(
            onTap: onIncrement,
            child: const Icon(Icons.keyboard_arrow_up, size: 20),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: onDecrement,
            child: const Icon(Icons.keyboard_arrow_down, size: 20),
          ),
        ],
      ),
    );
  }
}
