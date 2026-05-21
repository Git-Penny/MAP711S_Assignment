package com.example.valentinesgarageapp.ui

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.ProgressBar
import android.widget.TextView
import androidx.fragment.app.Fragment
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.example.valentinesgarageapp.R
import com.example.valentinesgarageapp.data.model.RepairTask
import com.example.valentinesgarageapp.data.model.Truck
import com.google.firebase.firestore.FirebaseFirestore
import java.text.SimpleDateFormat
import java.util.*

/**
 * ReportsFragment displays the Owner Dashboard.
 * Shows mechanic activity summaries and per-vehicle check-in history.
 * Only accessible to users with the "Owner" role.
 */
class ReportsFragment : Fragment() {

    private val db = FirebaseFirestore.getInstance()
    private lateinit var progressBar: ProgressBar
    private lateinit var tvError: TextView
    private lateinit var rvMechanicSummary: RecyclerView
    private lateinit var rvVehicleHistory: RecyclerView

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View {
        return inflater.inflate(R.layout.fragment_reports, container, false)
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)

        progressBar = view.findViewById(R.id.progressBar)
        tvError = view.findViewById(R.id.tvError)
        rvMechanicSummary = view.findViewById(R.id.rvMechanicSummary)
        rvVehicleHistory = view.findViewById(R.id.rvVehicleHistory)

        rvMechanicSummary.layoutManager = LinearLayoutManager(requireContext())
        rvVehicleHistory.layoutManager = LinearLayoutManager(requireContext())

        loadReports()
    }

    /**
     * Fetches trucks and repair tasks from Firestore,
     * then builds the mechanic summary and vehicle history lists.
     */
    private fun loadReports() {
        progressBar.visibility = View.VISIBLE

        db.collection("trucks").get()
            .addOnSuccessListener { truckResult ->
                val trucks = truckResult.documents.mapNotNull { it.toObject(Truck::class.java) }

                db.collection("repairTasks").get()
                    .addOnSuccessListener { taskResult ->
                        val tasks = taskResult.documents.mapNotNull {
                            it.toObject(RepairTask::class.java)
                        }

                        progressBar.visibility = View.GONE
                        displayMechanicSummary(tasks)
                        displayVehicleHistory(trucks, tasks)
                    }
                    .addOnFailureListener { showError(it.message ?: "Failed to load tasks") }
            }
            .addOnFailureListener { showError(it.message ?: "Failed to load trucks") }
    }

    /**
     * Groups completed tasks by mechanic name and displays
     * how many tasks each mechanic has completed.
     *
     * @param tasks Full list of repair tasks from Firestore.
     */
    private fun displayMechanicSummary(tasks: List<RepairTask>) {
        val summary = tasks
            .filter { it.completed }
            .groupBy { it.mechanicName }
            .mapValues { it.value.size }

        rvMechanicSummary.adapter = MechanicSummaryAdapter(summary)
    }

    /**
     * Displays each vehicle's check-in details alongside
     * the repair tasks associated with it.
     *
     * @param trucks List of all checked-in trucks.
     * @param tasks Full list of repair tasks.
     */
    private fun displayVehicleHistory(trucks: List<Truck>, tasks: List<RepairTask>) {
        rvVehicleHistory.adapter = VehicleReportAdapter(trucks, tasks)
    }

    /** Shows an error message and hides the loading indicator. */
    private fun showError(message: String) {
        progressBar.visibility = View.GONE
        tvError.visibility = View.VISIBLE
        tvError.text = message
    }
}

// ─── Mechanic Summary Adapter ───────────────────────────────────────────────

/**
 * RecyclerView adapter for displaying mechanic activity summaries.
 *
 * @param summary Map of mechanic name to number of completed tasks.
 */
class MechanicSummaryAdapter(
    private val summary: Map<String, Int>
) : RecyclerView.Adapter<MechanicSummaryAdapter.ViewHolder>() {

    private val entries = summary.entries.toList()

    class ViewHolder(view: View) : RecyclerView.ViewHolder(view) {
        val tvMechanicName: TextView = view.findViewById(R.id.tvMechanicName)
        val tvTasksCompleted: TextView = view.findViewById(R.id.tvTasksCompleted)
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder {
        val view = LayoutInflater.from(parent.context)
            .inflate(R.layout.item_mechanic_summary, parent, false)
        return ViewHolder(view)
    }

    override fun onBindViewHolder(holder: ViewHolder, position: Int) {
        val (mechanic, count) = entries[position]
        holder.tvMechanicName.text = mechanic
        holder.tvTasksCompleted.text = "$count task(s) completed"
    }

    override fun getItemCount() = entries.size
}

// ─── Vehicle Report Adapter ──────────────────────────────────────────────────

/**
 * RecyclerView adapter for displaying per-vehicle check-in history
 * and associated repair task details.
 *
 * @param trucks List of all checked-in trucks.
 * @param allTasks Full list of repair tasks used to match per vehicle.
 */
class VehicleReportAdapter(
    private val trucks: List<Truck>,
    private val allTasks: List<RepairTask>
) : RecyclerView.Adapter<VehicleReportAdapter.ViewHolder>() {

    class ViewHolder(view: View) : RecyclerView.ViewHolder(view) {
        val tvVehicleName: TextView = view.findViewById(R.id.tvVehicleName)
        val tvCondition: TextView = view.findViewById(R.id.tvCondition)
        val tvKilometers: TextView = view.findViewById(R.id.tvKilometers)
        val tvCheckInDate: TextView = view.findViewById(R.id.tvCheckInDate)
        val tvTasksSummary: TextView = view.findViewById(R.id.tvTasksSummary)
        val tvTaskDetails: TextView = view.findViewById(R.id.tvTaskDetails)
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder {
        val view = LayoutInflater.from(parent.context)
            .inflate(R.layout.item_vehicle_report, parent, false)
        return ViewHolder(view)
    }

    override fun onBindViewHolder(holder: ViewHolder, position: Int) {
        val truck = trucks[position]
        val tasks = allTasks.filter { it.truckId == truck.id }
        val completedCount = tasks.count { it.completed }
        val date = SimpleDateFormat("dd MMM yyyy", Locale.getDefault())
            .format(Date(truck.checkInDate))

        holder.tvVehicleName.text = "${truck.make} ${truck.model} — ${truck.plateNumber}"
        holder.tvCondition.text = "Condition: ${truck.condition}"
        holder.tvKilometers.text = "Kilometers: ${truck.kilometers} km"
        holder.tvCheckInDate.text = "Checked in: $date"
        holder.tvTasksSummary.text = "Tasks: $completedCount / ${tasks.size} completed"

        if (tasks.isNotEmpty()) {
            holder.tvTaskDetails.text = tasks.joinToString("\n") { task ->
                val status = if (task.completed) "✓" else "(pending)"
                val note = if (task.notes.isNotBlank()) "\n   Note: ${task.notes}" else ""
                "• ${task.taskName} — ${task.mechanicName} $status$note"
            }
        } else {
            holder.tvTaskDetails.text = "No tasks recorded"
        }
    }

    override fun getItemCount() = trucks.size
}