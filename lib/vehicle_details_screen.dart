import 'package:flutter/material.dart';
import 'db_helper.dart';

class VehicleDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> vehicle;

  const VehicleDetailsScreen({
    super.key,
    required this.vehicle,
  });

  @override
  State<VehicleDetailsScreen> createState() =>
      _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  List<Map<String, dynamic>> services = [];
  List<Map<String, dynamic>> serviceTypes = [];
  List<Map<String, dynamic>> mechanics = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  /* =========================
     LOAD DATA
     ========================= */
  Future<void> loadData() async {
    final s = await DBHelper.getVehicleServices(widget.vehicle['id']);
    final t = await DBHelper.getServiceTypes();
    final m = await DBHelper.getMechanics();

    setState(() {
      services = s;
      serviceTypes = t;
      mechanics = m;
    });
  }

  /* =========================
     ASSIGN SERVICE
     ========================= */
  void assignService(int serviceTypeId) async {
    await DBHelper.assignService(
      widget.vehicle['id'],
      serviceTypeId,
    );
    loadData();
  }

  /* =========================
     ASSIGN MECHANIC
     ========================= */
  void assignMechanic(int serviceId, int mechanicId) async {
    await DBHelper.assignMechanic(serviceId, mechanicId);
    loadData();
  }

  /* =========================
     UPDATE STATUS
     ========================= */
  void updateStatus(int serviceId, String status) async {
    await DBHelper.updateServiceStatus(serviceId, status);
    loadData();
  }

  /* =========================
     UI
     ========================= */
  @override
  Widget build(BuildContext context) {
    final v = widget.vehicle;

    return Scaffold(
      appBar: AppBar(
        title: Text("${v['carName']} ${v['model']}"),
        centerTitle: true,
      ),

      body: Column(
        children: [
          /* =========================
             VEHICLE INFO
             ========================= */
          Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.directions_car),
              title: Text(v['owner']),
              subtitle: Text(
                "Plate: ${v['plateNumber']}\n"
                    "Model: ${v['model']}",
              ),
            ),
          ),

          /* =========================
             ASSIGN SERVICE
             ========================= */
          ExpansionTile(
            title: const Text("Assign Service"),
            children: serviceTypes.map((s) {
              return ListTile(
                title: Text(s['name']),
                subtitle: Text(s['description']),
                trailing: const Icon(Icons.add),
                onTap: () => assignService(s['id']),
              );
            }).toList(),
          ),

          const Divider(),

          /* =========================
             SERVICES LIST
             ========================= */
          Expanded(
            child: services.isEmpty
                ? const Center(child: Text("No services assigned"))
                : ListView.builder(
              itemCount: services.length,
              itemBuilder: (context, index) {
                final s = services[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  child: ExpansionTile(
                    title: Text(s['name']),
                    subtitle: Text(
                      "Status: ${s['status']}\n"
                          "Mechanic: ${s['mechanicName'] ?? 'Not assigned'}",
                    ),

                    children: [

                      /* =========================
                               STATUS UPDATE
                               ========================= */
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () => updateStatus(
                                s['id'], "Pending"),
                            child: const Text("Pending"),
                          ),
                          TextButton(
                            onPressed: () => updateStatus(
                                s['id'], "In Progress"),
                            child: const Text("In Progress"),
                          ),
                          TextButton(
                            onPressed: () => updateStatus(
                                s['id'], "Completed"),
                            child: const Text("Completed"),
                          ),
                        ],
                      ),

                      const Divider(),

                      /* =========================
                               ASSIGN MECHANIC
                               ========================= */
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          "Assign Mechanic",
                          style: TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                      ),

                      Wrap(
                        spacing: 8,
                        children: mechanics.map((m) {
                          return ElevatedButton(
                            onPressed: () => assignMechanic(
                                s['id'], m['id']),
                            child: Text(m['name']),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}