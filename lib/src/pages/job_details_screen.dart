import 'package:consult/src/models/user_model.dart';
import 'package:consult/src/providers/user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

class JobDetailsScreen extends StatefulWidget {
   final Map<String, dynamic> job;
  const JobDetailsScreen({super.key, required this.job});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {

    bool _isApplying = false;
  bool _alreadyApplied = false;

  final user = FirebaseAuth.instance.currentUser;
   

  @override
  void initState() {
    super.initState();
    _checkIfApplied();
  }

  Future<void> _checkIfApplied() async {
    final query = await FirebaseFirestore.instance
        .collection('applications')
        .where('jobId', isEqualTo: widget.job['title'])
        .where('userId', isEqualTo: user!.uid)
        .get();

    if (query.docs.isNotEmpty) {
      setState(() {
        _alreadyApplied = true;
      });
    }
  }

  Future<void> _applyForJob() async {
    setState(() {
      _isApplying = true;
    });

    await FirebaseFirestore.instance.collection('applications').add({
      'jobId': widget.job['title'],
      'title': widget.job['title'],
      'userId': user!.uid,
      'fullname': '',
      'email': user!.email,
      'appliedAt': FieldValue.serverTimestamp(),
      'status': 'Pending'
    }). then((onValue) {
      FirebaseFirestore.instance
             .collection('users')
            .doc(user!.uid)
            .update({
         
          'myjobs': FieldValue.increment(1),
          });
    });

    setState(() {
      _isApplying = false;
      _alreadyApplied = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Application submitted successfully")),
    );
  }


  @override
  Widget build(BuildContext context) {
    final userdetails = context.watch<UserProvider>().userModel;
    bool? activate = userdetails!.activate;
    final Map<String, dynamic> data = widget.job;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Job Details"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Job Title
            Text(
              data['title'] ?? '',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),


            const SizedBox(height: 20),

            /// Info Row
            Row(
              children: [
                const Icon(Icons.location_on, size: 18),
                const SizedBox(width: 5),
                Text(data['location'] ?? ''),
                const Spacer(),
                
              ],
            ),

            const SizedBox(height: 20,),

            Row(
              children: [
                const Icon(Icons.money, size: 18),
                Text(data['salary'] ?? ''),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              "Job Description",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              data['description'] ?? '',
              style: const TextStyle(fontSize: 15),
            ),

            const SizedBox(height: 40),

            /// Apply Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                     backgroundColor: !activate! 
                       ? Colors.black 
                      : (!_alreadyApplied ? Colors.grey : Theme.of(context).primaryColor),
                     shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
             ),
),
                onPressed: !activate ? null : _alreadyApplied || _isApplying
                    ? null
                    : _applyForJob,
                child: _isApplying
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : Text(
                       !activate 
                       ? "Not Activated" : (_alreadyApplied ? "Already Applied" : "Apply Now"),
                        style: const TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


