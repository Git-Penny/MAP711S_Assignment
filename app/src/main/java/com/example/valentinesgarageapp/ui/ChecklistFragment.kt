package com.example.valentinesgarageapp.ui

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.*
import androidx.fragment.app.Fragment
import com.example.valentinesgarageapp.R
import com.example.valentinesgarageapp.data.model.RepairTask

class ChecklistFragment : Fragment() {

    private val repairTasks = mutableListOf<RepairTask>()

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View {

        val view = inflater.inflate(R.layout.fragment_checklist, container, false)

        // Existing Tasks
        val brakesCheckBox = view.findViewById<CheckBox>(R.id.cbBrakes)
        val oilCheckBox = view.findViewById<CheckBox>(R.id.cbOil)
        val tiresCheckBox = view.findViewById<CheckBox>(R.id.cbTires)
        val lightsCheckBox = view.findViewById<CheckBox>(R.id.cbLights)

        // New Tasks
        val batteryCheckBox = view.findViewById<CheckBox>(R.id.cbBattery)
        val engineCheckBox = view.findViewById<CheckBox>(R.id.cbEngine)
        val coolantCheckBox = view.findViewById<CheckBox>(R.id.cbCoolant)
        val transmissionCheckBox = view.findViewById<CheckBox>(R.id.cbTransmission)
        val suspensionCheckBox = view.findViewById<CheckBox>(R.id.cbSuspension)
        val steeringCheckBox = view.findViewById<CheckBox>(R.id.cbSteering)
        val exhaustCheckBox = view.findViewById<CheckBox>(R.id.cbExhaust)
        val airFilterCheckBox = view.findViewById<CheckBox>(R.id.cbAirFilter)
        val fuelSystemCheckBox = view.findViewById<CheckBox>(R.id.cbFuelSystem)
        val windshieldCheckBox = view.findViewById<CheckBox>(R.id.cbWindshield)

        val notesEditText = view.findViewById<EditText>(R.id.etNotes)

        val saveButton = view.findViewById<Button>(R.id.btnSaveChecklist)

        saveButton.setOnClickListener {

            repairTasks.clear()

            repairTasks.add(
                RepairTask(
                    taskName = "Brake Inspection",
                    completed = brakesCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Oil Change",
                    completed = oilCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Tire Inspection",
                    completed = tiresCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Light Inspection",
                    completed = lightsCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Battery Check",
                    completed = batteryCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Engine Inspection",
                    completed = engineCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Coolant Level Check",
                    completed = coolantCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Transmission Inspection",
                    completed = transmissionCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Suspension Check",
                    completed = suspensionCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Steering Inspection",
                    completed = steeringCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Exhaust System Check",
                    completed = exhaustCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Air Filter Replacement",
                    completed = airFilterCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Fuel System Inspection",
                    completed = fuelSystemCheckBox.isChecked
                )
            )

            repairTasks.add(
                RepairTask(
                    taskName = "Windshield & Wipers Check",
                    completed = windshieldCheckBox.isChecked
                )
            )

            val notes = notesEditText.text.toString()

            Toast.makeText(
                requireContext(),
                "Checklist Saved Successfully",
                Toast.LENGTH_SHORT
            ).show()

            println(repairTasks)
            println(notes)
        }

        return view
    }
}