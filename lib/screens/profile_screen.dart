import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/widgets/profile_info_item.dart';
import 'package:wisata_candi/widgets/edit_fullname_dialog.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // TODO 1. Deklarasikan Variable Yang Dibutuhkan
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;
  late Color iconColor;

  String _imageFile = '';
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _checkSignInStatus();
    _getDataUser();
  }

  Future<void> _getImage(ImageSource source) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final pickedFile = await picker.pickImage(source: source);

    if(pickedFile != null){
      final file = File(pickedFile.path);

      final pathFile = '${file.parent.path}/profile_image_path.jpg';
      final imageFile = await file.copy(pathFile);

      prefs.setString('imagePath', imageFile.path);

      if(!mounted) return;

      setState(() {
        _imageFile = imageFile.path;
      });
    }
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context, 
      builder: (BuildContext context){
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Image Source',
              style: TextStyle(
                fontWeight: FontWeight.bold
              )),
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_camera),
              title: Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            )
          ],
        );
      }
    );
  }
  
  // Memeriksa status sign in
  Future<void> _checkSignInStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool signedIn = prefs.getBool('isSignedIn') ?? false;
    setState(() {
      isSignedIn = signedIn;
    });

  }

  Future<void> _getDataUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if(isSignedIn){
      final keyLock = prefs.getString('key') ?? '';
      final ivLock = prefs.getString('iv') ?? '';

      final encrypt.Key key = encrypt.Key.fromBase64(keyLock);
      final iv = encrypt.IV.fromBase64(ivLock);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      String encryptedFullName = prefs.getString('fullname') ?? '';
      String encryptedUsername = prefs.getString('username') ?? '';
    
      String decryptedFullName = encrypter.decrypt64(encryptedFullName, iv: iv);
      String decryptedUserName = encrypter.decrypt64(encryptedUsername, iv: iv);

      String imagePath = prefs.getString('imagePath') ?? '';

      final Set<String> keys = prefs.getKeys();
      int favoriteCount = 0;

      for(String key in keys){
        if(key.startsWith('favorite_')){
          if(prefs.getBool(key) == true){
            favoriteCount++;
          }
        }
      }

      setState(() {
        fullName = decryptedFullName;
        userName = decryptedUserName;
        favoriteCandiCount = favoriteCount;
        _imageFile = imagePath;
      });
    }
  }

  // TODO 5. Implementasi Fungsi SignIn
  void signIn() async {
    Navigator.pushNamed(context, '/signin');
  }

  // TODO 6. Implementasi Fungsi SignOut
  void signOut() async{
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    prefs.setBool('isSignedIn', false);

    setState(() {
      isSignedIn = false;
      fullName = '';
      userName = '';
      _imageFile = '';
    });

    Navigator.pushNamed(context, '/signin');
  }

  Future<void> editFullName() async {
    // Tampilkan dialog edit nama
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return EditFullNameDialog(initialName: fullName);
      },
    );

    // Validasi hasil dialog
    if (!mounted || newName == null || newName.isEmpty) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final keyLock = prefs.getString('key') ?? '';
    final ivLock = prefs.getString('iv') ?? '';

    final encrypt.Key key = encrypt.Key.fromBase64(keyLock);
    final iv = encrypt.IV.fromBase64(ivLock);

    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encryptedNewFullName = encrypter.encrypt(newName, iv: iv);

    await prefs.setString('fullname', encryptedNewFullName.base64);

    if (!mounted) return;

    // Perbarui tampilan
    setState(() {
      fullName = newName;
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
                            backgroundImage: _imageFile.isNotEmpty ? FileImage(File(_imageFile)) : AssetImage('images/placeholder_image.png')
                          )
                        ),
                        if(isSignedIn)
                          InkWell(
                            child: Icon(Icons.camera_alt, color: Colors.deepPurple),
                            onTap: _showPicker,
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
                  icon: Icons.person, 
                  label: 'Username', 
                  value: userName, 
                  iconColor: Colors.amber
                ),

                // Bagian Full Name
                SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 4),
                ProfileInfoItem(
                  icon: Icons.account_circle, 
                  label: 'Nama', 
                  value: fullName, 
                  showEditIcon: isSignedIn,
                  onEditPressed: editFullName,
                  iconColor: Colors.blue
                ),

                // Bagian Favorite
                SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 4),
                ProfileInfoItem(
                  icon: Icons.favorite, 
                  label: 'Favorit', 
                  value: favoriteCandiCount > 0 ? '$favoriteCandiCount' : '0', 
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