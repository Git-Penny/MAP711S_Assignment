package com.example.valentinesgarageapp.ui

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.ProgressBar
import android.widget.TextView
import androidx.fragment.app.Fragment
import androidx.navigation.fragment.findNavController
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.example.valentinesgarageapp.R
import com.example.valentinesgarageapp.data.model.RepairTask
import com.example.valentinesgarageapp.data.model.Truck
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore
import java.text.SimpleDateFormat
import java.util.*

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

        val btnLogout = view.findViewById<Button>(R.id.btnLogout)
        btnLogout.setOnClickListener {
            FirebaseAuth.getInstance().signOut()
            findNavController().navigate(R.id.loginFragment)
        }
    }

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

    private fun displayMechanicSummary(tasks: List<RepairTask>) {
        val summary = tasks
            .filter { it.completed }
            .groupBy { it.mechanicName }
            .mapValues { it.value.size }
        rvMechanicSummary.adapter = MechanicSummaryAdapter(summary)
    }

    private fun displayVehicleHistory(trucks: List<Truck>, tasks: List<RepairTask>) {
        rvVehicleHistory.adapter = VehicleReportAdapter(trucks, tasks)
    }

    private fun showError(message: String) {
        progressBar.visibility = View.GONE
        tvError.visibility = View.VISIBLE
        tvError.text = message
    }
}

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

        holder.tvVehicleName.text = "${truck.make} ${truck.model} - ${truck.plateNumber}"
        holder.tvCondition.text = "Condition: ${truck.condition}"
        holder.tvKilometers.text = "Kilometers: ${truck.kilometers} km"
        holder.tvCheckInDate.text = "Checked in: $date"
        holder.tvTasksSummary.text = "Tasks: $completedCount / ${tasks.size} completed"

        if (tasks.isNotEmpty()) {
            holder.tvTaskDetails.text = tasks.joinToString("\n") { task ->
                val status = if (task.completed) "Done" else "(pending)"
                val note = if (task.notes.isNotBlank()) "\n   Note: ${task.notes}" else ""
                "- ${task.taskName} by ${task.mechanicName} $status$note"
            }
        } else {
            holder.tvTaskDetails.text = "No tasks recorded"
        }
    }

    override fun getItemCount() = trucks.size
}
