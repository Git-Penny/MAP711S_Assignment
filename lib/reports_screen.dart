import 'package:flutter/material.dart';
import 'db_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Map<String, dynamic>> reports = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    final data = await DBHelper.getReports();
    setState(() {
      reports = data;
      isLoading = false;
    });
  }

  Future<void> refresh() async {
    await loadReports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports"),
        centerTitle: true,
        actions: [
          if (reports.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: "Clear All Reports",
              onPressed: _confirmDeleteAll,
            )
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: refresh,
        child: reports.isEmpty
            ? _emptyState()
            : ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: reports.length,
          itemBuilder: (context, index) {
            final r = reports[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),

                leading: CircleAvatar(
                  backgroundColor:
                  Colors.deepPurple.withOpacity(0.2),
                  child: const Icon(Icons.description,
                      color: Colors.deepPurple),
                ),

                // 🔥 MAIN TITLE (CAR + OWNER)
                title: Text(
                  "${r['carName'] ?? 'Unknown Car'} (${r['plateNumber'] ?? '-'})",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                // 📊 DETAILS
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    "Owner: ${r['owner'] ?? '-'}\n"
                        "Condition: ${r['condition'] ?? '-'}\n"
                        "KM: ${r['kilometers'] ?? '-'} | Fuel: ${r['fuelType'] ?? '-'}\n"
                        "Tasks: ${r['completedTasks'] ?? 0}/${r['totalTasks'] ?? 0}\n"
                        "Date: ${r['dateTime'] ?? '-'}",
                  ),
                ),

                // 🗑 DELETE
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDelete(r['id']),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /* ================= EMPTY STATE ================= */

  Widget _emptyState() {
    return ListView(
      children: const [
        SizedBox(height: 150),
        Icon(Icons.description_outlined, size: 80, color: Colors.white30),
        SizedBox(height: 10),
        Center(
          child: Text(
            "No reports yet",
            style: TextStyle(fontSize: 18, color: Colors.white70),
          ),
        ),
      ],
    );
  }

  /* ================= DELETE SINGLE ================= */

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Report"),
        content:
        const Text("Are you sure you want to delete this report?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await DBHelper.deleteReport(id);
              loadReports();
            },
            child: const Text("Delete",
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /* ================= DELETE ALL ================= */

  void _confirmDeleteAll() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete All Reports"),
        content: const Text(
            "This will permanently delete all reports. Continue?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await DBHelper.clearReports();
              loadReports();
            },
            child: const Text("Delete All",
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}