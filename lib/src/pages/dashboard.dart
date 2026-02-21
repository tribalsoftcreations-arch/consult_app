import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:consult/src/pages/activate_page.dart';
import 'package:consult/src/pages/job_list.dart';
import 'package:consult/src/pages/my_applications_screen.dart';
import 'package:consult/src/pages/profile_screen.dart';
import 'package:consult/src/pages/saved_jobs_screen.dart';
import 'package:consult/src/utils/helper.dart';
import 'package:consult/src/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:consult/src/providers/user_provider.dart';



class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {

  String activated = 'Activate';

  initNotify() async { 
    await NotificationService.init();
  }



  @override
  void initState() {
    initNotify();
    super.initState();
   
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().userModel;

    return Scaffold(
      
      backgroundColor: const Color(0xFFF4F6FA),
      body: SafeArea(
        child: Column(
          children: [
            // 🔷 HEADER
            Container(
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, color: Color(0xFF2563EB)),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Welcome back",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            user?.fullName ?? "Full Name",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        children: [
                          IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.notifications,
                            color: Colors.white),
                      ),
                     const SizedBox(height: 30,),

                     Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        
                        user?.activate == false ? const Text('Activate', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),) : 
                        const Text('Activated', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
                        IconButton(onPressed:() => push(context, const ActivatePage()), 
                        icon:  user?.activate == false ? const Icon( Icons.arrow_right, color: Colors.white, size: 25,) : 
                         Container())
                      ],
                     )
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 0),

                  // 🔎 SEARCH BAR
                  // Container(
                  //   padding: const EdgeInsets.symmetric(horizontal: 16),
                  //   decoration: BoxDecoration(
                  //     color: Colors.white,
                  //     borderRadius: BorderRadius.circular(14),
                  //   ),
                  //   child: const TextField(
                  //     decoration: InputDecoration(
                  //       hintText: "Search jobs, companies...",
                  //       border: InputBorder.none,
                  //       icon: Icon(Icons.search),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 📊 STATS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _statCard(
                    title: "Applied",
                    value:  "${user?.applied}",
                    color: Colors.orange,
                    icon: Icons.send,
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    title: "Interviews",
                    value: "${user?.interviews}",
                    color: Colors.green,
                    icon: Icons.video_call,
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    title: "Saved",
                    value: "${user?.saved}",
                    color: Colors.purple,
                    icon: Icons.bookmark,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ⚡ QUICK ACTIONS
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Quick Actions",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: GridView.count(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _actionTile(
                    title: "Find Jobs",
                    icon: Icons.work_outline,
                    color: const Color(0xFF2563EB),
                  ),
                  _actionTile(
                    title: "My Applications",
                    icon: Icons.assignment_outlined,
                    color: const Color(0xFF16A34A),
                  ),
                  _actionTile(
                    title: "Saved Jobs",
                    icon: Icons.bookmark_border,
                    color: const Color(0xFF7C3AED),
                  ),
                  _actionTile(
                    title: "My Profile",
                    icon: Icons.person_outline,
                    color: const Color(0xFFF97316),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

   Widget _statCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }

  // ⚡ ACTION TILE
  Widget _actionTile({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          switch (title) {
            case "Find Jobs":
              push(context, const JobList());
              break;

            case "My Applications":
              push(context, const MyApplicationsScreen());
              break;

            case "Saved Jobs":
              push(context, const SavedJobsScreen());
              break;

            case "My Profile":
              push(context, const ProfileScreen());
              break;
            default:
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}



  // 📊 STAT CARD
 

