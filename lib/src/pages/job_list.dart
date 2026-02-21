import 'package:consult/src/models/menu_model.dart'; 
import 'package:consult/src/pages/JobFeed.dart'; 
import 'package:consult/src/widgets/fab_bottom_app_bar.dart'; 
import 'package:flutter/cupertino.dart'; 
import 'package:flutter/material.dart'; 
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; 
import 'package:shared_preferences/shared_preferences.dart'; 

class JobList extends StatefulWidget {
   const JobList({super.key}); 
@override State<JobList> createState() => _JobListState(); 
} 
class _JobListState extends State<JobList> with TickerProviderStateMixin 
{ 
  int _selectedDrawerIndex = 0; List<MenuModel> bottomMenuItems = []; 
  _selectedTab(int pos) { 
    setState(() {
       _onSelectItem(pos); 
  }); 

  switch (pos) { 
    case 0: return NewsFeed(); 
  case 1: // return LibraryPage(); 
  case 2: // return MessagesPage(); 
   case 3: // return ServicePage(); 
  default: return const Text("Invalid screen requested"); 
  } 
   } 
   _onSelectItem(int index) { 
    setState(() => _selectedDrawerIndex = index); 
   } @override void initState() 
   { 
   // TODO: implement initState 
   super.initState(); 
  
  
  } 

  
  
  @override Widget build(BuildContext context) { 
    return Scaffold( backgroundColor: Colors.white, 
    body: NewsFeed(), 
     
    ); 
    } 
    
    
                    }