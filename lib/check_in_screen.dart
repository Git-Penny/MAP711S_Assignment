import 'package:flutter/material.dart';
import 'repair_checklist_screen.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController ownerController = TextEditingController();
  final TextEditingController plateController = TextEditingController();
  final TextEditingController carNameController = TextEditingController();
  final TextEditingController modelController = TextEditingController();
  final TextEditingController conditionController = TextEditingController();
  final TextEditingController kilometersController = TextEditingController();

  String selectedFuel = 'Diesel';
  final List<String> fuelTypes = ['Diesel', 'Petrol'];

  // Added dispose to clean up controllers when the screen is closed
  @override
  void dispose() {
    ownerController.dispose();
    plateController.dispose();
    carNameController.dispose();
    modelController.dispose();
    conditionController.dispose();
    kilometersController.dispose();
    super.dispose();
  }

  /* ================= INPUT STYLE ================= */
  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.deepPurpleAccent),
      filled: true,
      fillColor: const Color(0xFF1E1E1E),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Colors.deepPurpleAccent,
          width: 2,
        ),
      ),
    );
  }

  /* ================= SUBMIT ================= */
  void _submitForm() {

    if (_formKey.currentState!.validate()) {

      // STORE VALUES FIRST
      final owner = ownerController.text;
      final plate = plateController.text;
      final carName = carNameController.text;
      final model = modelController.text;
      final condition = conditionController.text;
      final kilometers = kilometersController.text;
      final fuel = selectedFuel;

      Navigator.push(

        context,

        MaterialPageRoute(

          builder: (context) => RepairChecklistScreen(

            owner: owner,
            plateNumber: plate,
            carName: carName,
            model: model,
            condition: condition,
            kilometers: kilometers,
            fuelType: fuel,
          ),
        ),
      );

      // CLEAR AFTER NAVIGATION
      ownerController.clear();
      plateController.clear();
      carNameController.clear();
      modelController.clear();
      conditionController.clear();
      kilometersController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Truck Check-In'),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Enter Vehicle Details",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                /* ================= FIELDS ================= */

                TextFormField(
                  controller: ownerController,
                  decoration:
                  _inputDecoration('Owner Name', Icons.person),
                  validator: (value) =>
                  value == null || value.isEmpty
                      ? 'Enter owner name'
                      : null,
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: plateController,
                  decoration: _inputDecoration(
                      'Plate Number', Icons.confirmation_number),
                  validator: (value) =>
                  value == null || value.isEmpty
                      ? 'Enter plate number'
                      : null,
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: carNameController,
                  decoration: _inputDecoration(
                      'Car Name', Icons.directions_car),
                  validator: (value) =>
                  value == null || value.isEmpty
                      ? 'Enter car name'
                      : null,
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: modelController,
                  decoration:
                  _inputDecoration('Model', Icons.badge),
                  validator: (value) =>
                  value == null || value.isEmpty
                      ? 'Enter model'
                      : null,
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: conditionController,
                  decoration: _inputDecoration(
                      'Vehicle Condition', Icons.car_repair),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter vehicle condition';
                    }
                    if (value.length < 3) {
                      return 'Condition must be more descriptive';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: kilometersController,
                  keyboardType: TextInputType.number,
                  decoration:
                  _inputDecoration('Kilometers Driven', Icons.speed),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter kilometers';
                    }
                    final number = int.tryParse(value);
                    if (number == null || number <= 0) {
                      return 'Enter a valid number';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  value: selectedFuel,
                  dropdownColor: const Color(0xFF1E1E1E), // Matches your theme
                  decoration: _inputDecoration(
                      'Fuel Type', Icons.local_gas_station),
                  items: fuelTypes.map((fuel) {
                    return DropdownMenuItem(
                      value: fuel,
                      child: Text(fuel),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedFuel = value!;
                    });
                  },
                ),

                const SizedBox(height: 30),

                /* ================= BUTTON ================= */

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _submitForm,
                    icon: const Icon(Icons.check),
                    label: const Text("Submit Check-In"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}