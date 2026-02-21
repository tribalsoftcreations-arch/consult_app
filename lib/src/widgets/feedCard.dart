import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:consult/src/pages/job_details_screen.dart';
import 'package:consult/src/providers/user_provider.dart';
import 'package:consult/src/utils/helper.dart';
import 'package:consult/src/widgets/ThumsUpReactions.dart';
import 'package:consult/src/widgets/feedBloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
// import 'package:share/share.dart';

Widget feedCard(BuildContext context, Map<String, dynamic> listFeed) {
  final user = context.watch<UserProvider>().userModel;
  return Card(
    child: GestureDetector(
      onTap: () {
        user!.activate == true ? push(context,  JobDetailsScreen(job: listFeed,)) : (){};
        },
      child: Container(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              renderCategoryTime(listFeed),
              space10(),
              userAvatarSection(context, listFeed),
              space15(),
              Text(listFeed['title'] ?? '',
                  softWrap: true,
                  maxLines: 2,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              space15(),
              Text(listFeed['description'] ?? '', style: const TextStyle(fontSize: 14, color: Colors.grey)),
              space15(),
              setLocation(listFeed),
              Divider(thickness: 1),
             
              SizedBox(height: 10),
              likeCommentShare(context, listFeed),
              space15(),
            ],
          )),
    ),
  );
}


Future<void>saveMyJobs(Map<String, dynamic> listFeed, BuildContext context) async {
  DocumentReference docRef = FirebaseFirestore.instance.collection('applications').doc();
  final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
       push(context, JobDetailsScreen(job: listFeed));
          
    
    }

  //   Future<void>saveMyInterviews() async {
  // final user = FirebaseAuth.instance.currentUser;
  //   if (user == null) return;
    
  //       await FirebaseFirestore.instance
  //           .collection('users')
  //           .doc(user.uid)
  //           .update({
         
  //         'interviews': FieldValue.increment(1),
       
  //       });
  //   }

    Future<void>mySaves(bool isSaved, AsyncSnapshot<QuerySnapshot<Object?>> saveSnapshot, Map<String, dynamic> listFeed) async {
            final userId =
                FirebaseAuth.instance.currentUser!.uid;

            if (isSaved) {
              // Unsave
              final docId =
                  saveSnapshot.data!.docs.first.id;

              await FirebaseFirestore.instance
                  .collection('saved_jobs')
                  .doc(docId)
                  .delete();
            } else {
              // Save
              await FirebaseFirestore.instance
                  .collection('saved_jobs')
                  .add({
                'jobId': listFeed['title'],
                'userId': userId,
                'savedAt': FieldValue.serverTimestamp(),
              }).then((onValue) {
                 FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .update({
         
          'saved': FieldValue.increment(1),
       
        });
              });
            }
    } 



Widget likeCommentShare(BuildContext context, Map<String, dynamic> listFeed) {

 
    return Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      GestureDetector(
          onTap: () {
            saveMyJobs(listFeed, context);
            // FbReactionBox();
          },
          child: const Row(
            children: <Widget>[
              Icon(
                FontAwesomeIcons.paperPlane,
                size: 18,
              ),
              
            ],
          )),

          StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance
      .collection('saved_jobs')
      // .where('jobId', isEqualTo: filteredJobs[index].id)
      .where('userId',
          isEqualTo: FirebaseAuth.instance.currentUser!.uid)
      .snapshots(),
  builder: (context, saveSnapshot) {

    final isSaved =
        saveSnapshot.hasData && saveSnapshot.data!.docs.isNotEmpty; 
        
         return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            GestureDetector(
                onTap: () => mySaves(isSaved, saveSnapshot, listFeed),
                child:  Row(
                  children: <Widget>[
                    Icon(isSaved ? FontAwesomeIcons.bookmark : Icons.bookmark_border, size: 18,
                    color: isSaved ? Colors.blue : Colors.black,)
                    
                 
                    
                  ],
                ))
          ]);
        })
      // Row(
      //     mainAxisAlignment: MainAxisAlignment.spaceAround,
      //     crossAxisAlignment: CrossAxisAlignment.center,
      //     children: <Widget>[
      //       GestureDetector(
      //           onTap: () => saveMyInterviews,
      //           child: const Row(
      //             children: <Widget>[
      //               Icon(FontAwesomeIcons.clipboardQuestion, size: 18),
                    
      //             ],
      //           ))
      //     ]),

   
       ,  
      
      // GestureDetector(
      //     onTap: () {
      //       Share.share('check out my website https://example.com');
      //     },
      //     child: Icon(FontAwesomeIcons.shareAlt, size: 18))
    ],
  );
}







Widget setLocation(Map<String, dynamic> listFeed) {
  return Row(
    children: <Widget>[
      Icon(Icons.location_on, color: Colors.teal),
      SizedBox(width: 15),
      Text(
        listFeed['location'],
        style: TextStyle(fontSize: 12, color: Colors.teal),
      ),
    ],
  );
}

Widget userAvatarSection(BuildContext context, Map<String, dynamic> listFeed) {
  return Row(
    children: <Widget>[
      Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                // GestureDetector(
                //   onTap: () => push(context, JobDetailsScreen(job: listFeed)),
                //   child:CircleAvatar(
                //     backgroundColor: Colors.grey,
                //     radius: 20,
                //     child: ClipOval(child: Image.network('https://www.w3schools.com/w3images/avatar1.png')))
                // ),
                // const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(listFeed['title'],
                               softWrap: true,
                               maxLines: 2,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        
                      ],
                    ),
                    const SizedBox(height: 4),
                     Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                           const Text('Salary: ',
                        style: TextStyle(fontSize: 12, color: Color.fromARGB(66, 0, 0, 0), fontWeight: FontWeight.bold)),
                        Text(listFeed['salary'], style: const TextStyle(fontSize: 12, color: Colors.teal))

                      ],
                    )
                    ,
                  ],
                )
              ],
            ),
            moreOptions3Dots(context, listFeed),
          ],
        ),
      )
    ],
  );
}

Widget moreOptions3Dots(BuildContext context, Map<String, dynamic> listFeed, ) {
  return GestureDetector(
    // Just For Demo, Doesn't Work As Needed
    onTap: () =>
        push(context, JobDetailsScreen(job: listFeed)), //_showPopupMenu(context),
    child: Container(
      child: Icon(FontAwesomeIcons.ellipsisV, size: 18),
    ),
  );
}

Widget space10() {
  return SizedBox(height: 10);
}

Widget space15() {
  return SizedBox(height: 10);
}

Widget renderCategoryTime(Map<String, dynamic> listFeed) {
  // 'doc' is the DocumentSnapshot from your StreamBuilder
Timestamp t = listFeed['createdAt'] ?? Timestamp.now();
  DateTime d = t.toDate();
  
  // 2. Format
  String dateString = DateFormat('dd MMM yyyy').format(d);

  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: <Widget>[
      Text(listFeed['category'],
          style: TextStyle(fontSize: 14, color: Colors.grey[700])),
      Text(dateString,
          style: TextStyle(fontSize: 14, color: Colors.grey[700])),
    ],
  );
}

_onCenterBottomMenuOn3DotsPressed(BuildContext context) {

  showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          color: Color(0xFF737373),
          child: _buildBottomNavMenu(context),
        );
      });
}

Widget _buildBottomNavMenu(BuildContext context) {

  List<Menu3DotsModel> listMore = [];
  listMore.add(Menu3DotsModel('Hide <Post type>', 'See fewer posts like this', Icons.block));
  listMore.add(Menu3DotsModel('Unfollow <username>', 'See fewer posts like this', Icons.person_add));
  listMore.add(Menu3DotsModel('Report <Post type>', 'See fewer posts like this', Icons.info));
  listMore.add(Menu3DotsModel('Copy <Post type> link', 'See fewer posts like this', Icons.insert_link));


  return Container(
    height: 300,
    decoration: BoxDecoration(
      color: Theme.of(context).canvasColor,
      borderRadius: BorderRadius.only(
        topLeft: const Radius.circular(10),
        topRight: const Radius.circular(10),
      ),
    ),

      child: ListView.builder(
        itemCount: listMore.length,
          itemBuilder: (BuildContext context, int index){
        return ListTile(
          title: Text(listMore[index].title, style: TextStyle(fontSize: 18),),
          subtitle: Text(listMore[index].subtitle),
          leading: Icon(listMore[index].icons, size: 20, color: Colors.teal,),
        );
      })


  );
}


class Menu3DotsModel{

  String title;
  String subtitle;
  IconData icons;

  Menu3DotsModel(this.title, this.subtitle, this.icons);

}