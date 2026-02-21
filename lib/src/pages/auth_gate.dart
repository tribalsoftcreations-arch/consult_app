import 'package:consult/src/pages/activate_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';
import 'dashboard.dart';
import 'package:provider/provider.dart';
import 'package:consult/src/providers/user_provider.dart';


class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<bool> isUserBlocked() async {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .get();

  return doc.data()?['isBlocked'] == true;
}


  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!authSnapshot.hasData) {
          return const LoginScreen();
        }

        final user = authSnapshot.data!;

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, profileSnapshot) {
            if (!profileSnapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final data =
                profileSnapshot.data!.data() as Map<String, dynamic>?;

            final isCompleted = data?['activated'] == true;

            WidgetsBinding.instance.addPostFrameCallback((_) {
               context.read<UserProvider>().fetchUser();
               });

            // ignore: unrelated_type_equality_checks
            if ( isUserBlocked() == true) {
  
                       FirebaseAuth.instance.signOut();

                       ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(
                      content: Text("Your account has been blocked"),
             ),
         );

              return Container();
}


            if (!isCompleted) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
               context.read<UserProvider>().fetchUser();
               });
              return const ActivatePage();
            }
                return const Dashboard();
              
          },
        );
      },
    );
  }
}
