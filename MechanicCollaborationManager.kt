// ==========================================
// MEMBER 2 : BACKEND LOGIC – MECHANIC FEATURES
// ==========================================

// ------------------------------------------
// FEATURE 1: Mechanic Collaboration Screen
// ------------------------------------------

class MechanicCollaborationScreen {

    fun displayVehicleTasks(vehicleId: String) {

        // Fetch all checklist tasks linked to vehicle
        val tasks = FirebaseDatabase
            .getReference("vehicles")
            .child(vehicleId)
            .child("tasks")

        // Display tasks on screen
        tasks.addValueEventListener(...)
    }
}


// ------------------------------------------
// FEATURE 2: Job / Task Checklist
// ------------------------------------------

data class MechanicTask(
    val taskId: String = "",
    val taskName: String = "",
    val completed: Boolean = false,
    val assignedMechanic: String = "",
    val notes: String = ""
)

class ChecklistManager {

    fun createTask(vehicleId: String, task: MechanicTask) {

        FirebaseDatabase
            .getReference("vehicles")
            .child(vehicleId)
            .child("tasks")
            .child(task.taskId)
            .setValue(task)
    }

    fun markTaskComplete(
        vehicleId: String,
        taskId: String,
        status: Boolean
    ) {

        FirebaseDatabase
            .getReference("vehicles")
            .child(vehicleId)
            .child("tasks")
            .child(taskId)
            .child("completed")
            .setValue(status)
    }
}


// ------------------------------------------
// FEATURE 3: Real-Time Collaborative Tick-Off
// ------------------------------------------

class RealTimeSync {

    fun syncChecklist(vehicleId: String) {

        FirebaseDatabase
            .getReference("vehicles")
            .child(vehicleId)
            .child("tasks")
            .addValueEventListener(object : ValueEventListener {

                override fun onDataChange(snapshot: DataSnapshot) {

                    // Refresh checklist instantly
                    // Prevent duplicated work
                }

                override fun onCancelled(error: DatabaseError) {

                    // Handle sync error
                }
            })
    }
}


// ------------------------------------------
// FEATURE 4: Add Notes Per Task / Vehicle
// ------------------------------------------

class NotesManager {

    fun addTaskNote(
        vehicleId: String,
        taskId: String,
        note: String
    ) {

        FirebaseDatabase
            .getReference("vehicles")
            .child(vehicleId)
            .child("tasks")
            .child(taskId)
            .child("notes")
            .setValue(note)
    }
}


// ------------------------------------------
// FEATURE 5: Prevent Duplicate / Missed Tasks
// ------------------------------------------

class TaskValidation {

    fun validateTask(taskList: List<MechanicTask>) : Boolean {

        val ids = mutableSetOf<String>()

        for(task in taskList) {

            if(ids.contains(task.taskId)) {
                return false
            }

            ids.add(task.taskId)
        }

        return true
    }
}


// ------------------------------------------
// FEATURE 6: Unit Testing for Checklist Logic
// ------------------------------------------

class ChecklistUnitTest {

    @Test
    fun taskCompletionTest() {

        val task = MechanicTask(
            taskId = "101",
            taskName = "Oil Change",
            completed = true
        )

        assertEquals(true, task.completed)
    }

    @Test
    fun duplicateTaskValidationTest() {

        val task1 = MechanicTask(taskId = "1")
        val task2 = MechanicTask(taskId = "1")

        val list = listOf(task1, task2)

        val validator = TaskValidation()

        assertEquals(false, validator.validateTask(list))
    }
}
