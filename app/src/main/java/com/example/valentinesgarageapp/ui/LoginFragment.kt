package com.example.valentinesgarageapp.ui
import com.example.valentinesgarageapp.R

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.fragment.app.Fragment
import androidx.navigation.fragment.findNavController
import com.google.android.material.button.MaterialButton
import com.google.android.material.textfield.TextInputEditText
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore

class LoginFragment : Fragment() {

    // Firebase instances
    private lateinit var auth: FirebaseAuth
    private lateinit var db: FirebaseFirestore

    // UI elements
    private lateinit var emailInput: TextInputEditText
    private lateinit var passwordInput: TextInputEditText
    private lateinit var loginButton: MaterialButton
    private lateinit var errorText: TextView

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        return inflater.inflate(R.layout.fragment_login, container, false)
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)

        // Initialize Firebase
        auth = FirebaseAuth.getInstance()
        db = FirebaseFirestore.getInstance()

        // Connect Kotlin to the XML views using their ids
        emailInput = view.findViewById(R.id.emailInput)
        passwordInput = view.findViewById(R.id.passwordInput)
        loginButton = view.findViewById(R.id.loginButton)
        errorText = view.findViewById(R.id.errorText)

        // When login button is clicked
        loginButton.setOnClickListener {
            val email = emailInput.text.toString().trim()
            val password = passwordInput.text.toString().trim()

            // Basic validation
            if (email.isEmpty()) {
                errorText.visibility = View.VISIBLE
                errorText.text = "Please enter your email"
                return@setOnClickListener
            }

            if (password.isEmpty()) {
                errorText.visibility = View.VISIBLE
                errorText.text = "Please enter your password"
                return@setOnClickListener
            }

            // Attempt login with Firebase
            loginWithFirebase(email, password)
        }
    }

    private fun loginWithFirebase(email: String, password: String) {
        // Show loading state
        loginButton.isEnabled = false
        loginButton.text = "Signing in..."

        auth.signInWithEmailAndPassword(email, password)
            .addOnSuccessListener { result ->
                val userId = result.user?.uid ?: return@addOnSuccessListener

                // Check the user's role in Firestore
                db.collection("users").document(userId).get()
                    .addOnSuccessListener { document ->
                        val role = document.getString("role")
                        if (role == "owner") {
                            findNavController().navigate(R.id.action_loginFragment_to_reportsFragment)
                        } else {
                            // TODO: navigate to mechanic home
                            // Will add this once Member 2 creates their screen
                        }
                    }
                    .addOnFailureListener {
                        showError("Could not load user data. Try again.")
                    }
            }
            .addOnFailureListener { exception ->
                showError(exception.message ?: "Login failed. Check your credentials.")
            }
    }

    private fun showError(message: String) {
        errorText.visibility = View.VISIBLE
        errorText.text = message
        loginButton.isEnabled = true
        loginButton.text = "Log In"
    }
}
