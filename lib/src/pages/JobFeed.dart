import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:consult/src/pages/FeedLatestArticle.dart';
import 'package:consult/src/pages/user_notification_page.dart';
import 'package:consult/src/providers/user_provider.dart';
import 'package:consult/src/widgets/category_list.dart';
import 'package:consult/src/widgets/feedBloc.dart';
import 'package:consult/src/widgets/widgetFeed.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';


class NewsFeed extends StatefulWidget {

  @override
  _NewsFeedState createState() => _NewsFeedState();
}

class _NewsFeedState extends State<NewsFeed> {

  String _searchQuery = '';
  String _selectedCategory = 'All';

   List<String> listCategory = [
    'All Jobs',
    'Finance',
    'Medical',
    'Front Desk',
    'Chef',
    'Driver',
    'Security'
  ];

  Future<void> _refreshJobs() async {
    await FirebaseFirestore.instance
        .collection('jobs')
        .orderBy('createdAt', descending: true)
        .get();

    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {

    Widget categoryList() {
     return ListView.builder(
          itemCount: listCategory.length,
          scrollDirection: Axis.horizontal,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = listCategory[index];
                });
              },
              child: Container(
                padding: EdgeInsets.all(8),
                margin: EdgeInsets.all(8),
                decoration: index == 0 ? selectedBoxDecoration() : boxDecoration(),
                child: Text(
                  listCategory[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.teal, fontSize: 14),
                ),
              ),
            );
          });
    }

    Widget searchTextField() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: <Widget>[
      Expanded(
        child: TextField(
          maxLines: 1,
          decoration: const InputDecoration(
            suffixIcon: Icon(CupertinoIcons.search),
            contentPadding: EdgeInsets.all(12),
            hintText: "Search jobs...",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(4.0),
              ),
              borderSide: BorderSide(color: Color.fromARGB(255, 202, 202, 202), width: 0.5),
            ),
          ),
          onChanged: (value) {
              setState(() {
                _searchQuery = value.toLowerCase();
              });
          }
        ),
      ),
      Container(
        margin: const EdgeInsets.all(15),
        child: const Icon(FontAwesomeIcons.bell, size: 26),
      )
    ],
  );
}

   var userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: actionBarRow(),
        actions: [
      StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('notifications')
            .where('isRead', isEqualTo: false)
            .snapshots(),
        builder: (context, snapshot) {
          int unreadCount = 0;
          if (snapshot.hasData) {
            unreadCount = snapshot.data!.docs.length;
          }

          return Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () {
                  // Navigate to notifications page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserNotificationsPage(userId: userId),
                    ),
                  );
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
        centerTitle: false,
        elevation: 0,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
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
          return RefreshIndicator(
            onRefresh: _refreshJobs,
            child: ListView(
              children: const [
                SizedBox(height: 300),
                Center(child: Text("No jobs available")),
              ],
            ),
          );
        }

        final jobs = snapshot.data!.docs;

         /// 🔥 FILTER LOGIC
              final filteredJobs = jobs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;

                final title = (data['title'] ?? '').toLowerCase();
                final category = data['category'] ?? '';

                final matchesSearch = title.contains(_searchQuery);

                final matchesLocation =
                    _selectedCategory == 'All' ||
                        category == _selectedCategory;

                return matchesSearch && matchesLocation;
              }).toList();

              if (filteredJobs.isEmpty) {
                return const Center(
                  child: Text("No jobs match your search"),
                );
              }

        return RefreshIndicator(
          onRefresh: _refreshJobs,
          child: SafeArea(
            child: Column(
              children: <Widget>[
                Container(
                margin: const EdgeInsets.all(10),
                child: Column(
                children: <Widget>[
                  topSpace(),
                  searchTextField(),
                  topSpace(),
                  SizedBox(
                    height: 55, 
                    child: categoryList()),
                ],
              ),
              ),
              Expanded(
                child: Container(
                margin: EdgeInsets.only(bottom: 5, top: 5),
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 10, bottom: 10, left: 10, right: 10),
                  itemCount: filteredJobs.length,
                  itemBuilder: (context, index) {
                    final data = filteredJobs[index].data() as Map<String, dynamic>;

                    return feedNewsCardItem(context, data);

                  },)
                // SingleChildScrollView(
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       GestureDetector(
                //         onTap: viewDetailPage,
                //         child:
                //             feedNewsCardItem(context, FeedBloc().feedList[0]),
                //       ),
                //       topSpace(),
                //       GestureDetector(
                //         onTap: viewDetailPage,
                //         child:
                //             feedNewsCardItem(context, FeedBloc().feedList[1]),
                //       ),

                //       topSpace(),
                //       GestureDetector(
                //         onTap: viewDetailPage,
                //         child: feedNewsCardItemQuestion(context, FeedBloc().feedList[2]),
                //       ),

                //       topSpace(),
                //       GestureDetector(
                //         onTap: viewDetailPage,
                //         child: feedNewsCardWithImageItem(
                //             context, FeedBloc().feedList[3]),
                //       ),

                //       const SizedBox(height: 20),

                //       Container(
                //           padding: const EdgeInsets.symmetric(horizontal: 10),
                //           child: const Text('LATEST ARTICLE',
                //               style: TextStyle(
                //                   fontSize: 16, fontWeight: FontWeight.bold))),

                //       topSpace(),

                //       Container(
                //           height: 200,
                //           padding: EdgeInsets.all(10),
                //           child: LatestArticle()),

                //       topSpace(),
                //       pollingCard(context, FeedBloc().feedList[4]),

                //       topSpace(),
                //       GestureDetector(
                //         onTap: viewDetailPage,
                //         child: feedNewsCardItem(context, FeedBloc().feedList[1]),
                //       ),

                //     ],
                //   ),),
              ),)
              ] 
            ))
          // ListView.builder(
          //   padding: const EdgeInsets.all(16),
          //   itemCount: jobs.length,
          //   itemBuilder: (context, index) {
          //     final data = jobs[index].data() as Map<String, dynamic>;

          //     return Card(
          //       margin: const EdgeInsets.only(bottom: 16),
          //       elevation: 4,
          //       shape: RoundedRectangleBorder(
          //         borderRadius: BorderRadius.circular(12),
          //       ),
          //       child: Padding(
          //         padding: const EdgeInsets.all(16),
          //         child: Column(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: [
          //             Text(
          //               data['title'] ?? '',
          //               style: const TextStyle(
          //                 fontSize: 18,
          //                 fontWeight: FontWeight.bold,
          //               ),
          //             ),
          //             const SizedBox(height: 6),
          //             Text(
          //               data['company'] ?? '',
          //               style: const TextStyle(color: Colors.grey),
          //             ),
          //             const SizedBox(height: 10),
          //             Row(
          //               children: [
          //                 const Icon(Icons.location_on, size: 16),
          //                 const SizedBox(width: 4),
          //                 Text(data['location'] ?? ''),
          //                 const Spacer(),
          //                 const Icon(Icons.attach_money, size: 16),
          //                 Text(data['salary'] ?? ''),
          //               ],
          //             ),
          //             const SizedBox(height: 12),
          //             Text(
          //               data['description'] ?? '',
          //               maxLines: 2,
          //               overflow: TextOverflow.ellipsis,
          //             ),
          //           ],
          //         ),
          //       ),
          //     );
          //   },
          // ),
        );
      },
    ));
      
  }

  // Widget? viewDetailPage() {
  //   print('Go To Detail Screen');
  //   Navigator.push(context,
  //       new MaterialPageRoute(builder: (context) => PostPageDetails()));
  //   return null;
  // }
}
