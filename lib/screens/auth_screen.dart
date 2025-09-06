import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  var isLogin = true;

  final form = GlobalKey<FormState>();

  var enteredEmail = '';
  var enteredPassword = '';
  var enteredName = '';

  bool isLoading = false;

  void submit() async {
    final isValid = form.currentState!.validate();

    if (!isValid) {
      return;
    }

    form.currentState!.save();

    form.currentState!.reset();
    FocusScope.of(context).unfocus();

    try {
      if (isLogin) {
        setState(() {
          isLoading = true;
        });

        var userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: enteredEmail,
              password: enteredPassword,
            );

        setState(() {
          isLoading = false;
        });

        print(userCredential);
      } else {
        setState(() {
          isLoading = true;
        });

        var userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: enteredEmail,
              password: enteredPassword,
            );

        print(userCredential);

        await FirebaseFirestore.instance
            .collection("users")
            .doc(userCredential.user!.uid)
            .set({"name": enteredName, "email": enteredEmail});

        setState(() {
          isLoading = false;
        });
      }
    } on FirebaseException catch (error) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? "Authentication failed")),
      );
    }
  }

  @override
  void dispose() {
    super.dispose();

    //
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.only(
                  top: 30,
                  bottom: 20,
                  left: 20,
                  right: 20,
                ),
                width: 200,
                child: Image.asset('assets/images/chat.png'),
              ),
              Card(
                margin: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: form,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            key: ValueKey("email_field"),
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                            ),
                            keyboardType: TextInputType.phone,
                            autocorrect: false,
                            textCapitalization: TextCapitalization.none,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty ||
                                  !value.contains('@')) {
                                return 'Please enter a valid email address.';
                              }

                              return null;
                            },
                            onSaved: (value) => enteredEmail = value!,
                          ),
                          if (!isLogin)
                            TextFormField(
                              key: ValueKey("name_field"),
                              decoration: const InputDecoration(
                                labelText: 'Name',
                              ),
                              enableSuggestions: false,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                              onSaved: (value) {
                                enteredName = value!;
                              },
                            ),
                          TextFormField(
                            key: ValueKey("password_field"),
                            decoration: const InputDecoration(
                              labelText: 'Password',
                            ),
                            obscureText: true,
                            validator: (value) {
                              if (value == null || value.trim().length < 6) {
                                return 'Password must be at least 6 characters long.';
                              }
                              return null;
                            },
                            onSaved: (value) => enteredPassword = value!,
                          ),
                          const SizedBox(height: 12),
                          if (isLoading)
                            CircularProgressIndicator()
                          else
                            Column(
                              children: [
                                ElevatedButton(
                                  onPressed: submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer,
                                  ),
                                  child: Text(isLogin ? 'Login' : 'Signup'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      isLogin = !isLogin;
                                    });
                                  },
                                  child: Text(
                                    isLogin
                                        ? 'Create an account'
                                        : 'I already have an account',
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
