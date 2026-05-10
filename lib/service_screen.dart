import 'package:flutter/material.dart';
import 'db_helper.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() =>
      _ServiceScreenState();
}

class _ServiceScreenState
    extends State<ServiceScreen> {

  List<Map<String, dynamic>>
  services = [];

  List<Map<String, dynamic>>
  vehicles = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  /* =========================
     LOAD DATA
     ========================= */

  Future<void> loadData() async {

    final s =
    await DBHelper.getServiceTypes();

    final v =
    await DBHelper.getVehicles();

    setState(() {

      services = s;
      vehicles = v;
    });
  }

  /* =========================
     ICON MAPPING
     ========================= */

  IconData getIcon(String type) {

    switch (type) {

      case "oil":
        return Icons.oil_barrel;

      case "brake":
        return Icons.car_repair;

      case "diagnostic":
        return Icons.computer;

      case "engine":
        return Icons.settings;

      case "battery":
        return Icons.battery_charging_full;

      default:
        return Icons.build;
    }
  }

  /* =========================
     VEHICLE PICKER
     ========================= */

  Future<void> assignService(
      int serviceId,
      ) async {

    if (vehicles.isEmpty) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          content:
          Text("No vehicles available"),
        ),
      );

      return;
    }

    int? selectedVehicleId;

    await showDialog(

      context: context,

      builder: (context) {

        return AlertDialog(

          title:
          const Text("Select Vehicle"),

          content:
          DropdownButtonFormField<int>(

            items: vehicles.map((v) {

              return DropdownMenuItem<int>(

                value: v['id'],

                child: Text(
                  "${v['carName']} (${v['plateNumber']})",
                ),
              );
            }).toList(),

            onChanged: (value) {
              selectedVehicleId = value;
            },

            hint:
            const Text("Choose vehicle"),
          ),

          actions: [

            TextButton(

              onPressed: () =>
                  Navigator.pop(context),

              child: const Text("Cancel"),
            ),

            ElevatedButton(

              onPressed: () async {

                if (selectedVehicleId !=
                    null) {

                  await DBHelper
                      .assignService(
                    selectedVehicleId!,
                    serviceId,
                  );

                  Navigator.pop(context);

                  ScaffoldMessenger.of(
                      context)
                      .showSnackBar(

                    const SnackBar(
                      content: Text(
                        "Service assigned successfully",
                      ),
                    ),
                  );
                }
              },

              child: const Text("Assign"),
            ),
          ],
        );
      },
    );
  }

  /* =========================
     REPAIR GUIDE CARD
     ========================= */

  Widget buildGuideSection(
      String title,
      List<String> steps,
      ) {

    return Container(

      margin:
      const EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: 15,
      ),

      padding:
      const EdgeInsets.all(14),

      decoration: BoxDecoration(

        color: Colors.white
            .withOpacity(0.05),

        borderRadius:
        BorderRadius.circular(12),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Text(

            title,

            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color:
              Colors.deepPurpleAccent,
            ),
          ),

          const SizedBox(height: 10),

          ...steps.map(

                (step) => Padding(

              padding:
              const EdgeInsets.only(
                bottom: 8,
              ),

              child: Row(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Icon(
                    Icons.check_circle,
                    color:
                    Colors.greenAccent,
                    size: 18,
                  ),

                  const SizedBox(width: 8),

                  Expanded(

                    child: Text(

                      step,

                      style:
                      const TextStyle(
                        color:
                        Colors.white70,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /* =========================
     UI
     ========================= */

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "Repair Service Guide",
        ),

        centerTitle: true,

        backgroundColor:
        Colors.black,
      ),

      body: Stack(

        children: [

          /* =========================
             BACKGROUND IMAGE
             ========================= */

          Positioned.fill(

            child: Image.asset(

              'assets/images/truck.jpg',

              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(

            child: Container(
              color:
              Colors.black.withOpacity(
                0.75,
              ),
            ),
          ),

          /* =========================
             CONTENT
             ========================= */

          ListView(

            padding:
            const EdgeInsets.all(16),

            children: [

              const Text(

                "Vehicle Repair Procedures",

                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(

                "This guide explains how different vehicle repairs and maintenance services are performed in the garage system.",

                style: TextStyle(
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 25),

              /* =========================
                 SERVICES
                 ========================= */

              ...services.map((s) {

                return Card(

                  color: Colors.black
                      .withOpacity(0.55),

                  shape:
                  RoundedRectangleBorder(

                    borderRadius:
                    BorderRadius.circular(
                      14,
                    ),
                  ),

                  margin:
                  const EdgeInsets.only(
                    bottom: 18,
                  ),

                  child: ExpansionTile(

                    leading: Icon(

                      getIcon(s["icon"]),

                      color:
                      Colors
                          .deepPurpleAccent,
                    ),

                    title: Text(

                      s["name"],

                      style:
                      const TextStyle(
                        fontWeight:
                        FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),

                    subtitle:
                    Text(s["description"]),

                    children: [

                      /* =========================
                         SERVICE DETAILS
                         ========================= */

                      Padding(

                        padding:
                        const EdgeInsets.all(
                          14,
                        ),

                        child: Column(

                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            const Text(

                              "Repair Instructions",

                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                FontWeight.bold,
                                color: Colors
                                    .deepPurpleAccent,
                              ),
                            ),

                            const SizedBox(
                                height: 10),

                            Text(

                              s["steps"],

                              style:
                              const TextStyle(
                                color:
                                Colors
                                    .white70,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      /* =========================
                         COMMON REPAIR PROCESS
                         ========================= */

                      buildGuideSection(

                        "Standard Repair Process",

                        [

                          "Inspect the vehicle and identify the problem area.",

                          "Record vehicle condition and customer complaint.",

                          "Prepare repair tools and safety equipment.",

                          "Remove damaged or worn-out components carefully.",

                          "Install new parts or repair faulty components.",

                          "Test the repaired system for proper operation.",

                          "Perform final inspection and cleaning before delivery.",
                        ],
                      ),

                      /* =========================
                         SAFETY PROCEDURES
                         ========================= */

                      buildGuideSection(

                        "Safety Procedures",

                        [

                          "Always switch off the engine before starting repairs.",

                          "Wear gloves and protective clothing.",

                          "Use vehicle stands when lifting vehicles.",

                          "Disconnect battery terminals when working on electrical systems.",

                          "Ensure tools are in good condition before use.",
                        ],
                      ),

                      /* =========================
                         ASSIGN BUTTON
                         ========================= */

                      Padding(

                        padding:
                        const EdgeInsets.only(
                          bottom: 15,
                        ),

                        child:
                        ElevatedButton.icon(

                          icon: const Icon(
                            Icons.assignment,
                          ),

                          label: const Text(
                            "Assign to Vehicle",
                          ),

                          onPressed: () =>
                              assignService(
                                s["id"],
                              ),

                          style:
                          ElevatedButton
                              .styleFrom(

                            backgroundColor:
                            Colors
                                .deepPurple,

                            padding:
                            const EdgeInsets
                                .symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ],
      ),
    );
  }
}