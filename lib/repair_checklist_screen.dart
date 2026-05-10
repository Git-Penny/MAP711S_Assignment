import 'package:flutter/material.dart';
import 'db_helper.dart';

class RepairChecklistScreen extends StatefulWidget {

  final String owner;
  final String plateNumber;
  final String carName;
  final String model;
  final String condition;
  final String kilometers;
  final String fuelType;

  const RepairChecklistScreen({
    super.key,
    required this.owner,
    required this.plateNumber,
    required this.carName,
    required this.model,
    required this.condition,
    required this.kilometers,
    required this.fuelType,
  });

  @override
  State<RepairChecklistScreen> createState() =>
      _RepairChecklistScreenState();
}

class _RepairChecklistScreenState
    extends State<RepairChecklistScreen> {

  final Map<String,
      List<Map<String, dynamic>>>
  groupedTasks = {

    "🔧 Core Replacements": [

      {
        "task": "Engine oil",
        "done": false
      },

      {
        "task": "Oil filter",
        "done": false
      },

      {
        "task": "Air filter",
        "done": false
      },

      {
        "task": "Cabin/pollen filter",
        "done": false
      },

      {
        "task": "Spark plugs",
        "done": false
      },

      {
        "task": "Fuel filter",
        "done": false
      },
    ],

    "💧 Fluids": [

      {
        "task":
        "Coolant / Antifreeze",
        "done": false
      },

      {
        "task": "Brake fluid",
        "done": false
      },

      {
        "task":
        "Power steering fluid",
        "done": false
      },

      {
        "task":
        "Windscreen washer fluid",
        "done": false
      },

      {
        "task": "Clutch fluid",
        "done": false
      },
    ],

    "🛑 Safety & Mechanical": [

      {
        "task":
        "Brake pads and discs",
        "done": false
      },

      {
        "task":
        "Tyre pressure & tread",
        "done": false
      },

      {
        "task":
        "Suspension system",
        "done": false
      },

      {
        "task":
        "Steering joints",
        "done": false
      },

      {
        "task":
        "Exhaust system",
        "done": false
      },
    ],
  };

  /* =========================
     TOGGLE TASK
     ========================= */

  void _toggleTask(
      String section,
      int index,
      bool? value,
      ) {

    setState(() {

      groupedTasks[section]![index]
      ["done"] = value!;
    });
  }

  /* =========================
     TOTAL TASKS
     ========================= */

  int getTotalTasks() {

    return groupedTasks.values.fold(
      0,
          (sum, list) =>
      sum + list.length,
    );
  }

  /* =========================
     COMPLETED TASKS
     ========================= */

  int getCompletedTasks() {

    return groupedTasks.values.fold(
      0,
          (sum, list) {

        return sum +
            list.where(
                    (t) =>
                t["done"] == true)
                .length;
      },
    );
  }

  /* =========================
     SAVE CHECKLIST
     ========================= */

  Future<void> _saveChecklist()
  async {

    /* =========================
       SAVE VEHICLE
       ========================= */

    await DBHelper.insertVehicle({

      "owner": widget.owner,

      "plateNumber":
      widget.plateNumber,

      "carName":
      widget.carName,

      "model":
      widget.model,

      "condition":
      widget.condition,

      "kilometers":
      widget.kilometers,

      "fuelType":
      widget.fuelType,

      "status":
      "Checked In",
    });

    /* =========================
       SAVE REPORT
       ========================= */

    await DBHelper.insertReport({

      "owner": widget.owner,

      "plateNumber":
      widget.plateNumber,

      "carName":
      widget.carName,

      "model":
      widget.model,

      "condition":
      widget.condition,

      "kilometers":
      widget.kilometers,

      "fuelType":
      widget.fuelType,

      "completedTasks":
      getCompletedTasks(),

      "totalTasks":
      getTotalTasks(),

      "dateTime":
      DateTime.now()
          .toIso8601String(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(

      const SnackBar(
        content: Text(
          "Repair report saved successfully",
        ),
      ),
    );

    /* =========================
       RETURN TO HOME PAGE
       ========================= */

    Navigator.popUntil(
      context,
          (route) => route.isFirst,
    );
  }

  /* =========================
     INFO TILE
     ========================= */

  Widget _infoTile(
      IconData icon,
      String label,
      ) {

    return Row(

      mainAxisSize:
      MainAxisSize.min,

      children: [

        Icon(
          icon,
          size: 16,
          color:
          Colors.deepPurpleAccent,
        ),

        const SizedBox(width: 4),

        Text(
          label,

          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    double progress =
        getCompletedTasks() /
            getTotalTasks();

    return Scaffold(

      /* =========================
         APP BAR
         ========================= */

      appBar: AppBar(

        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
          ),

          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          "Repair Checklist",
        ),

        centerTitle: true,

        backgroundColor:
        Colors.black,

        elevation: 0,
      ),

      body: Column(

        children: [

          /* =========================
             VEHICLE INFO HEADER
             ========================= */

          Container(

            width: double.infinity,

            padding:
            const EdgeInsets.all(16),

            decoration: BoxDecoration(

              color: Colors.deepPurple
                  .withOpacity(0.1),

              border: const Border(

                bottom: BorderSide(
                  color: Colors.white10,
                ),
              ),
            ),

            child: Column(

              children: [

                Row(

                  children: [

                    const CircleAvatar(

                      radius: 25,

                      backgroundColor:
                      Colors
                          .deepPurpleAccent,

                      child: Icon(
                        Icons.directions_car,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(
                        width: 15),

                    Expanded(

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                        children: [

                          Text(

                            "${widget.carName} ${widget.model}"
                                .toUpperCase(),

                            style:
                            const TextStyle(
                              fontSize: 18,
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),

                          Text(

                            "Owner: ${widget.owner}",

                            style:
                            const TextStyle(
                              color:
                              Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(

                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),

                      decoration:
                      BoxDecoration(

                        color: Colors.white,

                        borderRadius:
                        BorderRadius
                            .circular(5),
                      ),

                      child: Text(

                        widget.plateNumber,

                        style:
                        const TextStyle(

                          color:
                          Colors.black,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                Row(

                  mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,

                  children: [

                    _infoTile(
                      Icons.speed,
                      "${widget.kilometers} KM",
                    ),

                    _infoTile(
                      Icons.local_gas_station,
                      widget.fuelType,
                    ),

                    _infoTile(
                      Icons.build_circle,
                      widget.condition,
                    ),
                  ],
                ),
              ],
            ),
          ),

          /* =========================
             PROGRESS BAR
             ========================= */

          Padding(

            padding:
            const EdgeInsets.all(16),

            child: Column(

              children: [

                Row(

                  mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,

                  children: [

                    const Text(

                      "Repair Progress",

                      style: TextStyle(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    Text(
                      "${(progress * 100).toInt()}%",
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                LinearProgressIndicator(

                  value: progress,

                  backgroundColor:
                  Colors.grey.shade800,

                  color:
                  Colors.deepPurpleAccent,

                  minHeight: 8,
                ),
              ],
            ),
          ),

          /* =========================
             TASK LIST
             ========================= */

          Expanded(

            child: ListView(

              children:
              groupedTasks.entries
                  .map((entry) {

                return ExpansionTile(

                  title: Text(

                    entry.key,

                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  children:
                  entry.value
                      .asMap()
                      .entries
                      .map((taskEntry) {

                    int index =
                        taskEntry.key;

                    Map<String, dynamic>
                    task =
                        taskEntry.value;

                    return CheckboxListTile(

                      title:
                      Text(task["task"]),

                      value:
                      task["done"],

                      activeColor:
                      Colors
                          .deepPurpleAccent,

                      onChanged: (value) {

                        _toggleTask(
                          entry.key,
                          index,
                          value,
                        );
                      },
                    );
                  }).toList(),
                );
              }).toList(),
            ),
          ),

          /* =========================
             SAVE BUTTON
             ========================= */

          Padding(

            padding:
            const EdgeInsets.all(16),

            child:
            ElevatedButton.icon(

              onPressed:
              _saveChecklist,

              icon:
              const Icon(Icons.save),

              label: const Text(
                "SUBMIT & RETURN HOME",
              ),

              style:
              ElevatedButton.styleFrom(

                backgroundColor:
                Colors.deepPurple,

                minimumSize:
                const Size(
                  double.infinity,
                  50,
                ),

                shape:
                RoundedRectangleBorder(

                  borderRadius:
                  BorderRadius
                      .circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}