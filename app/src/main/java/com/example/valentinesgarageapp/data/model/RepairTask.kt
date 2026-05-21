package com.example.valentinesgarageapp.data.model

data class RepairTask(
    val id: String = "",
    val truckId: String = "",
    val taskName: String = "",
    val mechanicName: String = "",
    val completed: Boolean = false,
    val notes: String = ""
)
