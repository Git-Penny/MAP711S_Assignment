import 'package:flutter/material.dart';
import 'main.dart';
import 'db_helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final _formKey =
  GlobalKey<FormState>();

  final TextEditingController
  usernameController =
  TextEditingController();

  final TextEditingController
  passwordController =
  TextEditingController();

  bool isLoading = false;

  bool obscurePassword = true;

  /* =========================
     LOGIN
     ========================= */

  Future<void> _login() async {

    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    String username =
    usernameController.text.trim();

    String password =
    passwordController.text.trim();

    try {

      final user =
      await DBHelper.loginUser(
        username,
        password,
      );

      if (user != null) {

        String role =
            user['role'] ?? "user";

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HomeScreen(
                  role: role,
                ),
          ),
        );

      } else {

        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              "Invalid username or password",
            ),
          ),
        );
      }

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
          Text("Login Error: $e"),
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {

    usernameController.dispose();

    passwordController.dispose();

    super.dispose();
  }

  /* =========================
     UI
     ========================= */

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Stack(

        children: [

          /* =========================
             BACKGROUND IMAGE
             ========================= */

          Positioned.fill(
            child: Image.asset(
              "assets/images/truck.jpg",
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: Container(
              color:
              Colors.black.withOpacity(
                  0.75),
            ),
          ),

          /* =========================
             LOGIN CARD
             ========================= */

          Center(
            child: SingleChildScrollView(

              padding:
              const EdgeInsets.all(20),

              child: ConstrainedBox(

                constraints:
                const BoxConstraints(
                  maxWidth: 420,
                ),

                child: Container(

                  padding:
                  const EdgeInsets.all(
                      25),

                  decoration: BoxDecoration(

                    color:
                    Colors.black.withOpacity(
                        0.55),

                    borderRadius:
                    BorderRadius.circular(
                        20),

                    border: Border.all(
                      color: Colors.white12,
                    ),
                  ),

                  child: Form(

                    key: _formKey,

                    child: Column(

                      mainAxisSize:
                      MainAxisSize.min,

                      children: [

                        /* =========================
                           ICON
                           ========================= */

                        Container(

                          padding:
                          const EdgeInsets.all(
                              20),

                          decoration:
                          BoxDecoration(

                            color:
                            Colors.deepPurple,

                            borderRadius:
                            BorderRadius.circular(
                                100),
                          ),

                          child: const Icon(
                            Icons.car_repair,
                            color: Colors.white,
                            size: 55,
                          ),
                        ),

                        const SizedBox(
                            height: 20),

                        /* =========================
                           TITLE
                           ========================= */

                        const Text(

                          "Valentine's Garage",

                          textAlign:
                          TextAlign.center,

                          style: TextStyle(

                            fontSize: 28,

                            fontWeight:
                            FontWeight.bold,

                            color:
                            Colors.white,
                          ),
                        ),

                        const SizedBox(
                            height: 5),

                        const Text(

                          "Garage Management System",

                          textAlign:
                          TextAlign.center,

                          style: TextStyle(
                            color:
                            Colors.white70,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(
                            height: 35),

                        /* =========================
                           USERNAME
                           ========================= */

                        TextFormField(

                          controller:
                          usernameController,

                          style:
                          const TextStyle(
                            color:
                            Colors.white,
                          ),

                          decoration:
                          InputDecoration(

                            labelText:
                            "Username",

                            labelStyle:
                            const TextStyle(
                              color:
                              Colors.white70,
                            ),

                            prefixIcon:
                            const Icon(
                              Icons.person,
                              color:
                              Colors.deepPurpleAccent,
                            ),

                            filled: true,

                            fillColor:
                            Colors.white10,

                            border:
                            OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(
                                  15),
                            ),
                          ),

                          validator:
                              (value) {

                            if (value ==
                                null ||
                                value
                                    .isEmpty) {

                              return "Enter username";
                            }

                            return null;
                          },
                        ),

                        const SizedBox(
                            height: 20),

                        /* =========================
                           PASSWORD
                           ========================= */

                        TextFormField(

                          controller:
                          passwordController,

                          obscureText:
                          obscurePassword,

                          style:
                          const TextStyle(
                            color:
                            Colors.white,
                          ),

                          decoration:
                          InputDecoration(

                            labelText:
                            "Password",

                            labelStyle:
                            const TextStyle(
                              color:
                              Colors.white70,
                            ),

                            prefixIcon:
                            const Icon(
                              Icons.lock,
                              color:
                              Colors.deepPurpleAccent,
                            ),

                            suffixIcon:
                            IconButton(

                              icon: Icon(

                                obscurePassword
                                    ? Icons
                                    .visibility
                                    : Icons
                                    .visibility_off,

                                color:
                                Colors.white70,
                              ),

                              onPressed: () {

                                setState(() {

                                  obscurePassword =
                                  !obscurePassword;
                                });
                              },
                            ),

                            filled: true,

                            fillColor:
                            Colors.white10,

                            border:
                            OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(
                                  15),
                            ),
                          ),

                          validator:
                              (value) {

                            if (value ==
                                null ||
                                value
                                    .isEmpty) {

                              return "Enter password";
                            }

                            return null;
                          },
                        ),

                        const SizedBox(
                            height: 30),

                        /* =========================
                           LOGIN BUTTON
                           ========================= */

                        SizedBox(

                          width:
                          double.infinity,

                          height: 55,

                          child:
                          ElevatedButton(

                            onPressed:
                            isLoading
                                ? null
                                : _login,

                            style:
                            ElevatedButton
                                .styleFrom(

                              backgroundColor:
                              Colors
                                  .deepPurple,

                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                    15),
                              ),
                            ),

                            child:
                            isLoading

                                ? const SizedBox(

                              height: 25,
                              width: 25,

                              child:
                              CircularProgressIndicator(
                                color:
                                Colors.white,
                                strokeWidth:
                                2,
                              ),
                            )

                                : const Text(

                              "LOGIN",

                              style:
                              TextStyle(
                                fontSize:
                                16,

                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                            height: 15),

                        /* =========================
                           DEFAULT LOGIN INFO
                           ========================= */


                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}