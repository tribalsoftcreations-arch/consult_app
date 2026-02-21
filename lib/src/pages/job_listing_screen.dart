import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class JobListingScreen extends StatefulWidget {
  const JobListingScreen({super.key});

  @override
  State<JobListingScreen> createState() => _JobListingScreenState();
}

class _JobListingScreenState extends State<JobListingScreen> {

   Future<List<String>> getJobDocumentIds() async {
  try {
    // 1. Reference the collection
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('jobs')
        .get();

    // 2. Map the documents to their IDs
    List<String> docIds = querySnapshot.docs.map((doc) => doc.id).toList();

    return docIds;
  } catch (e) {
    print("Error fetching document IDs: $e");
    return [];
  }
}

@override
  void initState() {
    getJobDocumentIds();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Available Jobs"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('jobs')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No jobs available at the moment",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final jobs = snapshot.data!.docs;

          return RefreshIndicator(
            onRefresh: () async {},
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                final job = jobs[index];
                final data = job.data() as Map<String, dynamic>;

                return _JobCard(
                  title: data['title'] ?? '',
                  location: data['location'] ?? '',
                  salary: data['salary'] ?? '',
                  description: data['description'] ?? '',
                );
              },
            ),
          );
        },
      ),
    );
  }
}


class _JobCard extends StatelessWidget {
  final String title;
  final String location;
  final String salary;
  final String description;

  const _JobCard({
    required this.title,
    required this.location,
    required this.salary,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF2C5364), Color(0xFF203A43)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Job Title
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          // Company
          

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white70, size: 18),
              const SizedBox(width: 4),
              Text(
                location,
                style: const TextStyle(color: Colors.white70),
              ),
              const Spacer(),
              const Icon(Icons.attach_money,
                  color: Colors.white70, size: 18),
              Text(
                salary,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60),
          ),

          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                // We'll implement Apply later
              },
              child: const Text("View Details"),
            ),
          )
        ],
      ),
    );
  }
}
