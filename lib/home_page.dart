import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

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
  String? selectedSpecimen;
  String? selectedContainer;
  String? selectedInstrument;
  String? selectedOrderList;
  bool isOpen = false;
  bool inOpen = false;
  bool benchOpen = false;
  bool orderOpen = false;
  final List<String> specimenList = ['Blood', 'Tissue', 'Sputum'];
  final List<String> containerList = ['Tube', 'Bottle', 'Box'];

  // ← NEW method list
  final List<String> methodList = [
    'Colorimetry',
    'Immunoturbidimetry',
    'Electrochemiluminescence (ECLIA)',
    'Enzyme-Linked Immunosorbent Assay (ELISA)',
    'Flow Cytometry',
    'Gas Chromatography (GC)',
    'High-Performance Liquid Chromatography (HPLC)',
    'Ion-Selective Electrode (ISE)',
    'Nephelometry',
    'PCR (Polymerase Chain Reaction)',
    'Potentiometry',
    'Spectrophotometry',
    'Western Blot',
  ];

  /// ---------------- Category Text --------------------//

  void addSubTest() {
    setState(() {
      categoryController.add(TextEditingController());
    });
  }

  void removeSubTest(int index) {
    setState(() {
      categoryController[index].dispose();
      categoryController.removeAt(index);
    });
  }

  @override
  void dispose() {
    for (var c in categoryController) {
      c.dispose();
    }
    super.dispose();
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
  List<String> orderOfDrawList = [
    "Blood Culture (Yellow)",
    "Sodium Citrate (Light Blue)",
    "Serum (Red / Gold)",
    "Heparin (Green)",
    "EDTA (Lavender)",
    "Fluoride (Gray)",
  ];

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
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                ...List.generate(categoryController.length, (
                                  index,
                                ) {
                                  return Padding(
                                    padding: const EdgeInsets.all(1.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            controller: categoryController[index],
                                            decoration: InputDecoration(
                                              hintText: "Enter Sub Test",
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(10),
                                                borderSide: BorderSide(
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
                                  );
                                }),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    SizedBox(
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
                                  ],
                                ),
                              ],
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
                            _dropdownList(specimenList, (item) {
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
                            _dropdownList(containerList, (item) {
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
                              items: orderOfDrawList,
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
                              onPressed: () {},
                              child: const Text(
                                "Add Lab Test",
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
