import 'package:final_project_/features/box/add/presentaction/ui/add.dart';
import 'package:final_project_/features/box/favorites/presentaction/ui/profile.dart';
import 'package:final_project_/features/box/profile_page/presentaction/ui/profile.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final int _currentIndex = 0;

  final List<Widget> _pages =[
    Profile_page(),
    AddPropertyScreen(),
    favorites_page()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //       appBar: AppBar(
      //   title: Padding(
      //     padding: EdgeInsets.only(
      //       right: MediaQuery.of(context).size.width * 0.01,
      //       left: MediaQuery.of(context).size.width * 0.01,
      //       top: MediaQuery.of(context).size.width * 0.01,
      //       bottom: MediaQuery.of(context).size.width * 0.01,
      //     ),
      //     child: TextField(
      //       decoration: InputDecoration(
      //         prefixIcon: Icon(Icons.search),
      //         hintText: 'Search city, area, or property',
      //         border: OutlineInputBorder(
      //           borderRadius: BorderRadius.circular(10),
      //         ),
      //       ),
      //     ),
      //   ),

      //   actions: [
      //     IconButton(
      //       onPressed: () {},
      //       icon: Icon(Icons.notifications), // fixed icon name
      //     ),
      //   ],
      // ),
      body:
       Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: MediaQuery.of(context).size.width * 0.01,
                    left: MediaQuery.of(context).size.width * 0.01,
                    top: MediaQuery.of(context).size.width * 0.01,
                  ),

                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search city, area, or property',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelStyle: TextStyle(
                        color: const Color.fromARGB(91, 0, 0, 0),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(onPressed: () {}, icon: Icon(Icons.notifications)),
            ],
          ),

          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).size.height * 0.02,
              right: MediaQuery.of(context).size.height * 0.04,
              left: MediaQuery.of(context).size.height * 0.04,
            ),
            child: Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height * 0.01,
                  ),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.2,
                    height: MediaQuery.of(context).size.width * 0.2,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color.fromARGB(68, 0, 0, 0),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).size.height * 0.02,
                      ),
                      child: Column(
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 23,
                              backgroundColor: const Color.fromARGB(
                                127,
                                190,
                                217,
                                240,
                              ),
                              child: IconButton(
                                onPressed: () {},
                                icon: Icon(
                                  Icons.trolley,
                                  color: Colors.blueAccent[900],
                                ),
                              ),
                            ),
                          ),
                          Text('rent'),
                        ],
                      ),
                    ),
                  ),
                ),
                Spacer(),
                Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height * 0.01,
                  ),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.2,
                    height: MediaQuery.of(context).size.width * 0.2,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color.fromARGB(68, 0, 0, 0),
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).size.height * 0.02,
                      ),
                      child: Column(
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 23,
                              backgroundColor: const Color.fromARGB(
                                127,
                                190,
                                217,
                                240,
                              ),
                              child: IconButton(
                                onPressed: () {},
                                icon: Icon(
                                  Icons.key,
                                  color: Colors.blueAccent[900],
                                ),
                              ),
                            ),
                          ),
                          Text('rent'),
                        ],
                      ),
                    ),
                  ),
                ),
                Spacer(),
                Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height * 0.01,
                  ),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.2,
                    height: MediaQuery.of(context).size.width * 0.2,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color.fromARGB(68, 0, 0, 0),
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).size.height * 0.02,
                      ),
                      child: Column(
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 23,
                              backgroundColor: const Color.fromARGB(
                                127,
                                190,
                                217,
                                240,
                              ),
                              child: IconButton(
                                onPressed: () {},
                                icon: Icon(
                                  Icons.landscape,
                                  color: Colors.blueAccent[900],
                                ),
                              ),
                            ),
                          ),
                          Text('rent'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          //categories............................
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).size.height * 0.02,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(84, 245, 240, 240),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [Text('Categories'), Spacer(), Text('See All')],
                    ),
                  ),
                  SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        //house
                        SizedBox(width: 15),
                        Column(
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.2,
                              height: MediaQuery.of(context).size.height * 0.1,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(
                                    MediaQuery.of(context).size.width * 0.05,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(17),
                                      ),
                                    ),
                                    child: Ink(
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.1,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            "assets/image/home.creen home.png",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Text('Houses'),
                          ],
                        ),
                        SizedBox(width: 20),

                        //apartment
                        Column(
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.2,
                              height: MediaQuery.of(context).size.height * 0.1,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(
                                    MediaQuery.of(context).size.width * 0.05,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Ink(
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.1,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            "assets/image/418e81dc-c30c-4ef9-88be-6e1ba701dbf2.png",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Text('Apartments'),
                          ],
                        ),
                        SizedBox(width: 20),

                        //villas
                        // Column(
                        //   children: [
                        //     Container(
                        //       width: MediaQuery.of(context).size.width * 0.2,
                        //       height: MediaQuery.of(context).size.height * 0.1,
                        //       decoration: BoxDecoration(
                        //         color: Colors.white,
                        //         borderRadius: BorderRadius.circular(10),
                        //       ),
                        //       child: Center(
                        //         child: Padding(
                        //           padding: EdgeInsets.all(
                        //             MediaQuery.of(context).size.width * 0.05,
                        //           ),
                        //           child: ElevatedButton(
                        //             onPressed: () {},
                        //             style: ElevatedButton.styleFrom(
                        //               padding: EdgeInsets.zero,
                        //               shape: RoundedRectangleBorder(
                        //                 borderRadius: BorderRadius.circular(12),
                        //               ),
                        //             ),
                        //             child: Ink(
                        //               height:
                        //                   MediaQuery.of(context).size.height *
                        //                   0.1,
                        //               decoration: BoxDecoration(
                        //                 image: DecorationImage(
                        //                   image: NetworkImage(
                        //                     "https://images.unsplash.com/photo-1568605114967-8130f3a36994",
                        //                   ),
                        //                   fit: BoxFit.cover,
                        //                 ),
                        //               ),
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //     ),
                        //     Text('villas'),
                        //   ],
                        // ),
                       
                       
                        //plots
                        Column(
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.2,
                              height: MediaQuery.of(context).size.height * 0.1,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(
                                    MediaQuery.of(context).size.width * 0.05,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Ink(
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.1,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            "assets/image/plot.png",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Text('plots'),
                          ],
                        ),
                         SizedBox(width: 20),

                        // commercial
                        Column(
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.2,
                              height: MediaQuery.of(context).size.height * 0.1,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(
                                    MediaQuery.of(context).size.width * 0.05,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Ink(
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.1,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            "assets/image/commercial.png",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Text('commercial'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Text('Featured Propeties'),
                Spacer(),
                Text('View All')
              ],
            
            ),
          ),
          // ListView.builder(
          //   scrollDirection: Axis.vertical,
          //   shrinkWrap: true,
          // physics: NeverScrollableScrollPhysics(),
          //   itemCount: 4,
          //   itemBuilder:( context,index){
          //     return Container(
          //       width: MediaQuery .of(context).size. width *10,
          //       height: MediaQuery.of(context).size. height * 20,
          //       decoration: BoxDecoration(
          //         color: Colors.black12,
          //         borderRadius: BorderRadius.circular(15),

          //       ),
          //     );
          //   }),

         
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
  currentIndex: _currentIndex,
   selectedItemColor: const Color.fromARGB(255, 3, 73, 131),
    unselectedItemColor: Colors.grey,

  onTap: (index) {
  if (index == 0) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
    );
  } else if (index == 1) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => favorites_page()),
    );
  } else if (index == 2) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Profile_page()),
    );
  }
   else if (index == 3) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddPropertyScreen()),
    );
  }
}
,
  items: const [
    BottomNavigationBarItem(
      icon: Icon(Icons.home),
      label: "Home",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.favorite),
      label: "Fav",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person),
      label: "Profile",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.add_box),
      label: "add",
    ),
  ],
),
    );
    
  }
}
