import 'package:flutter/material.dart';
import 'package:wisata_candi/widgets/profile_info_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // TODO 1. Deklarasikan Variable Yang Dibutuhkan
  bool isSignedIn = true;
  String fullName = 'Fernando Briliant';
  String userName = 'fernando';
  int favoriteCandiCount = 999;

  // TODO 5. Implementasi Fungsi SignIn
  void signIn() {
    setState(() {
      isSignedIn = !isSignedIn;
    });
  }

  // TODO 6. Implementasi Fungsi SignOut
  void signOut() {
    setState(() {
      isSignedIn = !isSignedIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200, width: double.infinity, color: Colors.deepPurple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                // TODO 2. Buat Bagian ProfileHeader yang berisi gambar profil
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 200 - 50),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.deepPurple, width: 2),
                            shape: BoxShape.circle
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundImage: AssetImage('images/placeholder_image.png')
                          )
                        ),
                        if(isSignedIn)
                          IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.camera_alt, color: Colors.deepPurple[50])
                          )
                      ]
                    ),
                  ),
                ),
                // TODO 3. Buat Bagian ProfileInfo yang berisi info profil

                // Bagian Username
                SizedBox(height: 20),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 4),
                ProfileInfoItem(
                  icon: Icons.lock, 
                  label: 'Pengguna', 
                  value: userName, 
                  iconColor: Colors.amber
                ),

                // Bagian Full Name
                SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 4),
                ProfileInfoItem(
                  icon: Icons.person, 
                  label: 'Nama', 
                  value: fullName, 
                  showEditIcon: isSignedIn,
                  onEditPressed: () {
                    debugPrint("Hayo Ngapain");
                  },
                  iconColor: Colors.blue
                ),

                // Bagian Favorite
                SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 4),
                ProfileInfoItem(
                  icon: Icons.favorite, 
                  label: 'Favorit', 
                  value: favoriteCandiCount > 0 ? '$favoriteCandiCount' : '', 
                  iconColor: Colors.red
                ),

                // TODO 4. Buat bagian ProfileActions yang berisi TextButton Sign In dan Sign Out
                SizedBox(height: 20),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 20),
                isSignedIn ? TextButton(onPressed: signOut, child: Text('Sign Out')) : TextButton(onPressed: signIn, child: Text('Sign In'))
              ],
            ),
          )
        ],
      )
    );
  }
}