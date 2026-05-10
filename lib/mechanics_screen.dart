import 'package:flutter/material.dart';
import 'db_helper.dart';

class MechanicsScreen extends StatefulWidget {
  const MechanicsScreen({super.key});

  @override
  State<MechanicsScreen> createState() => _MechanicsScreenState();
}

class _MechanicsScreenState extends State<MechanicsScreen> {
  List<Map<String, dynamic>> mechanics = [];

  final nameController = TextEditingController();
  final contactController = TextEditingController();
  final addressController = TextEditingController();
  final dobController = TextEditingController();
  final specializationController = TextEditingController();

  // NEW LOGIN DETAILS
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadMechanics();
  }

  Future<void> loadMechanics() async {
    final data = await DBHelper.getMechanics();

    setState(() {
      mechanics = data;
    });
  }

  Future<void> addMechanicDialog() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Mechanic"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // NAME
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Full Name",
                  ),
                ),

                // CONTACT
                TextField(
                  controller: contactController,
                  decoration: const InputDecoration(
                    labelText: "Contact Number",
                  ),
                  keyboardType: TextInputType.phone,
                ),

                // ADDRESS
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: "Address",
                  ),
                ),

                // DATE OF BIRTH
                TextField(
                  controller: dobController,
                  decoration: const InputDecoration(
                    labelText: "Date of Birth",
                    hintText: "YYYY-MM-DD",
                  ),
                ),

                // SPECIALIZATION
                TextField(
                  controller: specializationController,
                  decoration: const InputDecoration(
                    labelText: "Specialisation",
                  ),
                ),

                const SizedBox(height: 15),

                const Divider(),

                const Text(
                  "Login Details",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // USERNAME
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: "Username",
                  ),
                ),

                // PASSWORD
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Password",
                  ),
                ),
              ],
            ),
          ),
          actions: [

            // CANCEL BUTTON
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            // SAVE BUTTON
            ElevatedButton(
              onPressed: () async {

                if (nameController.text.isEmpty ||
                    usernameController.text.isEmpty ||
                    passwordController.text.isEmpty) {
                  return;
                }

                await DBHelper.insertMechanic({
                  "name": nameController.text,
                  "contact": contactController.text,
                  "address": addressController.text,
                  "dob": dobController.text,
                  "specialisation": specializationController.text,
                  "username": usernameController.text,
                  "password": passwordController.text,
                  "image": ""
                });

                // CLEAR FIELDS
                nameController.clear();
                contactController.clear();
                addressController.clear();
                dobController.clear();
                specializationController.clear();
                usernameController.clear();
                passwordController.clear();

                if (!mounted) return;

                Navigator.pop(context);

                loadMechanics();
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteMechanic(int id) async {
    await DBHelper.deleteMechanic(id);
    loadMechanics();
  }

  @override
  void dispose() {
    nameController.dispose();
    contactController.dispose();
    addressController.dispose();
    dobController.dispose();
    specializationController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mechanics"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: addMechanicDialog,
          )
        ],
      ),

      body: mechanics.isEmpty
          ? const Center(
        child: Text("No mechanics added"),
      )
          : ListView.builder(
        itemCount: mechanics.length,
        itemBuilder: (context, index) {

          final m = mechanics[index];

          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),

            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),

              title: Text(m['name'] ?? ""),

              subtitle: Text(
                "Contact: ${m['contact']}\n"
                    "Address: ${m['address']}\n"
                    "DOB: ${m['dob']}\n"
                    "Specialisation: ${m['specialisation']}\n"
                    "Username: ${m['username']}",
              ),

              isThreeLine: true,

              trailing: IconButton(
                icon: const Icon(
                  Icons.delete,
                  color: Colors.red,
                ),
                onPressed: () => deleteMechanic(m['id']),
              ),
            ),
          );
        },
      ),
    );
  }
}