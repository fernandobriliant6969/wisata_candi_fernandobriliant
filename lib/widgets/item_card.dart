import 'package:flutter/material.dart';
import 'package:wisata_candi/data/candi_data.dart';

class ItemCard extends StatelessWidget {
  // TODO: 1. Deklarasikan variabel yang dibutuhkan dan pasang pada konstruktor
  Candi candi = candiList[index];
  const ItemCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      // TODO: 2. Tetapkan parameter shape, margin, dan elevation dari Card
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15)
      ),
      margin: EdgeInsets.all(4),
      elevation: 1,
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              child: 
                // TODO: 3. Buat Image sebagai anak dari Column
                Image.asset(candi.imageAsset,
                  width: double.infinity,
                  fit: BoxFit.cover
                ),
              ),
          ),
          // TODO: 4. Buat Text sebagai anak dari Column
          // TODO: 5. Buat Text sebagai anak dari Column
        ],
      ),
    );
  }
}