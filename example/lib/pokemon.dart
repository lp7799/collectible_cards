import 'package:collectible_cards/card.dart';
import 'package:flutter/material.dart';

class Pokemon extends StatefulWidget {
  const Pokemon({super.key});

  @override
  State<Pokemon> createState() => _PokemonState();
}

class _PokemonState extends State<Pokemon> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('宝可梦卡片')),
      body: Center(
        child: PremiumPokemonCard(
            bgText: Center(child: Text('福',style: TextStyle(color: Colors.white,fontSize: 60),)),
            child: Center(child: Image.asset('assets/ma.png')),
        ),
      ),
    );
  }
}
