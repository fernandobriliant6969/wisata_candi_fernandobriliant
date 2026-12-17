import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/models/candi.dart';
import 'package:wisata_candi/data/candi_data.dart';
import 'package:wisata_candi/widgets/item_card.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<Candi> favoriteList = [];

  // Memeriksa status sign in
  Future<void> checkSignInStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool signedIn = prefs.getBool('isSignedIn') ?? false;
    
    if(!mounted) return;

    if(!signedIn){
      WidgetsBinding.instance.addPostFrameCallback((_){
        Navigator.pushReplacementNamed(context, '/signin');
      });
      return;
    }

    await getFavoriteCandi();
  }

  Future<void> getFavoriteCandi() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    final Set<String> listFavoriteCandi = prefs.getKeys();
    List<String> listCandi = [];

    for(String candi in listFavoriteCandi){
      if(candi.startsWith('favorite_') && prefs.getBool(candi) == true){
        listCandi.add(candi.replaceFirst('favorite_', ''));
      }
    }

    final favoriteCandiList = candiList.where((candi) => listCandi.contains(candi.name)).toList();

    setState(() {
      favoriteList = favoriteCandiList;
    });
  }
  
  @override
  void initState() {
    super.initState();
    checkSignInStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // TODO: 1. Buat AppBar dengan judul Wisata Candi
      appBar: AppBar(title: Text('Wisata Candi Favorite')),
      // TODO: 2. Buat Body dengan GridView.builder
      body: favoriteList.isEmpty ? Center(
        child: Text('Belum ada candi yang di favorite kan')
        ) : GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2
        ), 
        padding: EdgeInsets.all(8),
        itemCount: favoriteList.length,
        // TODO: 3. Buat ItemCard sebagai return value dari GridView.builder
        itemBuilder: (BuildContext context, int index){
          return ItemCard(candi: favoriteList[index]);
        },
      )
    );
  }
}