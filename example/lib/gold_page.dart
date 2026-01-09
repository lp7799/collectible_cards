import 'package:collectible_cards/card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'GoldEmbossedSvg.dart';

class GoldPage extends StatefulWidget {
  const GoldPage({super.key});

  @override
  State<GoldPage> createState() => _GoldPageState();
}

class _GoldPageState extends State<GoldPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('黄金卡片')),
      body: Center(
        child: GoldCard(
          child: Center(child: GoldEmbossedSvg(
              width: 200,
              height: 200,
            assetName: 'assets/ma_1.svg',
            depth: 6,
          ))
        ),
      ),
    );
  }
}
