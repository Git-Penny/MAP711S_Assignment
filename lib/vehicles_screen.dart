import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'vehicle_details_screen.dart';

class VehiclesScreen extends StatefulWidget {
  final String role;

  const VehiclesScreen({
    super.key,
    required this.role,
  });

  @override
  State<VehiclesScreen> createState() =>
      _VehiclesScreenState();
}

class _VehiclesScreenState
    extends State<VehiclesScreen> {

  List<Map<String, dynamic>> vehicles = [];

  Map<int, String> vehicleStatus = {};

  final collectedByController =
  TextEditingController();

  final collectedDateController =
  TextEditingController();

  /* =========================
     ROLE CHECK
     ========================= */

  bool canDelete() {
    return widget.role == "admin" ||
        widget.role == "manager";
  }

  @override
  void initState() {
    super.initState();
    loadVehicles();
  }

  @override
  void dispose() {
    collectedByController.dispose();
    collectedDateController.dispose();
    super.dispose();
  }

  /* =========================
     LOAD VEHICLES
     ========================= */

  Future<void> loadVehicles() async {

    final data =
    await DBHelper.getVehicles();

    Map<int, String> statusMap = {};

    for (var v in data) {

      final services =
      await DBHelper.getVehicleServices(
          v['id']);

      if (v['status'] == "Collected") {

        statusMap[v['id']] =
        "Collected";

      } else if (services.isEmpty) {

        statusMap[v['id']] =
        "No Service";

      } else if (services.any(
              (s) =>
          s['status'] ==
              "Pending")) {

        statusMap[v['id']] =
        "Pending";

      } else if (services.any(
              (s) =>
          s['status'] ==
              "In Progress")) {

        statusMap[v['id']] =
        "In Progress";

      } else {

        statusMap[v['id']] =
        "Completed";
      }
    }

    setState(() {
      vehicles = data;
      vehicleStatus = statusMap;
    });
  }

  /* =========================
     STATUS COLORS
     ========================= */

  Color getStatusColor(
      String status) {

    switch (status) {

      case "Pending":
        return Colors.red;

      case "In Progress":
        return Colors.blue;

      case "Completed":
        return Colors.green;

      case "Collected":
        return Colors.grey;

      case "Checked In":
        return Colors.orange;

      default:
        return Colors.black;
    }
  }

  /* =========================
     DELETE VEHICLE
     ========================= */

  void deleteVehicle(int id) async {

    if (!canDelete()) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
          Text("Access Denied"),
        ),
      );

      return;
    }

    await DBHelper.deleteVehicle(id);

    loadVehicles();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content:
        Text("Vehicle deleted"),
      ),
    );
  }

  /* =========================
     CONFIRM DELETE
     ========================= */

  void confirmDelete(int id) {

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        title:
        const Text("Delete Vehicle"),

        content: const Text(
          "Are you sure you want to delete this vehicle?",
        ),

        actions: [

          TextButton(
            onPressed: () =>
                Navigator.pop(context),

            child: const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () {

              Navigator.pop(context);

              deleteVehicle(id);
            },

            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  /* =========================
     COLLECT VEHICLE
     ========================= */

  void collectVehicleDialog(
      int id) {

    collectedByController.clear();
    collectedDateController.clear();

    showDialog(
      context: context,

      builder: (_) => AlertDialog(

        title: const Text(
            "Vehicle Collection"),

        content: Column(
          mainAxisSize:
          MainAxisSize.min,

          children: [

            TextField(
              controller:
              collectedByController,

              decoration:
              const InputDecoration(
                labelText:
                "Collected By",
              ),
            ),

            const SizedBox(
                height: 10),

            TextField(
              controller:
              collectedDateController,

              decoration:
              const InputDecoration(
                labelText:
                "Collection Date",
                hintText:
                "YYYY-MM-DD",
              ),
            ),
          ],
        ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },

            child:
            const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () async {

              await DBHelper
                  .collectVehicle(

                id: id,

                collectedBy:
                collectedByController
                    .text,

                collectedDate:
                collectedDateController
                    .text,
              );

              if (!mounted) return;

              Navigator.pop(context);

              loadVehicles();

              ScaffoldMessenger.of(
                  context)
                  .showSnackBar(
                const SnackBar(
                  content: Text(
                    "Vehicle collected successfully",
                  ),
                ),
              );
            },

            child:
            const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  /* =========================
     VEHICLE OPTIONS
     ========================= */

  void showVehicleOptions(
      Map<String, dynamic> vehicle) {

    showModalBottomSheet(

      context: context,

      builder: (context) {

        return SafeArea(

          child: Column(

            mainAxisSize:
            MainAxisSize.min,

            children: [

              ListTile(

                leading: const Icon(
                  Icons.info,
                ),

                title: const Text(
                  "View Vehicle Details",
                ),

                onTap: () {

                  Navigator.pop(context);

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) =>
                          VehicleDetailsScreen(
                            vehicle: vehicle,
                          ),
                    ),
                  ).then(
                        (_) =>
                        loadVehicles(),
                  );
                },
              ),

              ListTile(

                leading: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                ),

                title: const Text(
                  "Collect Vehicle",
                ),

                onTap: () {

                  Navigator.pop(context);

                  collectVehicleDialog(
                      vehicle['id']);
                },
              ),

              if (canDelete())

                ListTile(

                  leading: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),

                  title: const Text(
                    "Delete Vehicle",
                  ),

                  onTap: () {

                    Navigator.pop(context);

                    confirmDelete(
                        vehicle['id']);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  /* =========================
     UI
     ========================= */

  @override
  Widget build(BuildContext context) {

    final role = widget.role;

    return Scaffold(

      appBar: AppBar(
        title: Text(
          "Vehicles (${role.toUpperCase()})",
        ),

        centerTitle: true,
      ),

      body: vehicles.isEmpty

          ? const Center(
        child:
        Text("No vehicles found"),
      )

          : RefreshIndicator(

        onRefresh: loadVehicles,

        child: ListView.builder(

          itemCount: vehicles.length,

          itemBuilder:
              (context, index) {

            final v =
            vehicles[index];

            final status =
                vehicleStatus[
                v['id']] ??
                    "Unknown";

            return Card(

              margin:
              const EdgeInsets
                  .symmetric(
                horizontal: 10,
                vertical: 6,
              ),

              elevation: 3,

              child: ListTile(

                leading:
                CircleAvatar(

                  backgroundColor:
                  getStatusColor(
                      status),

                  child: const Icon(
                    Icons
                        .directions_car,

                    color:
                    Colors.white,
                  ),
                ),

                title: Text(
                  "${v['carName'] ?? ''} ${v['model'] ?? ''}",
                ),

                subtitle: Text(

                  "Owner: ${v['owner'] ?? ''}\n"
                      "Plate: ${v['plateNumber'] ?? ''}\n"
                      "Status: ${v['status'] ?? status}\n"
                      "Collected By: ${v['collectedBy'] ?? ''}\n"
                      "Collection Date: ${v['collectedDate'] ?? ''}",
                ),

                onTap: () {

                  showVehicleOptions(v);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}