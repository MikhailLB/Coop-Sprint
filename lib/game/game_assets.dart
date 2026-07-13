import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;

import 'game_state.dart';

class GameAssets {
  ui.Image? farmer1;
  ui.Image? farmer2;
  ui.Image? chickenWhite;
  ui.Image? chickenRed;
  ui.Image? chickenGold;
  ui.Image? egg;
  ui.Image? eggGold;
  ui.Image? coin;
  ui.Image? hay;
  ui.Image? bg1;
  ui.Image? bg2;
  ui.Image? bg3;

  bool get ready =>
      farmer1 != null &&
      farmer2 != null &&
      chickenWhite != null &&
      chickenRed != null &&
      chickenGold != null &&
      egg != null &&
      eggGold != null &&
      coin != null &&
      hay != null &&
      bg1 != null &&
      bg2 != null &&
      bg3 != null;

  Future<void> load() async {
    final results = await Future.wait([
      _load('assets/farmer1_asset.webp'),
      _load('assets/farmer2_asset.webp'),
      _load('assets/chicken1_asset.webp'),
      _load('assets/chicken2_asset.webp'),
      _load('assets/chicken3_asset.webp'),
      _load('assets/egg_asset.webp'),
      _load('assets/egg_gold_asset.webp'),
      _load('assets/coin_asset.webp'),
      _load('assets/hay_bale_asset.webp'),
      _load('assets/bg1_asset.webp'),
      _load('assets/bg2_asset.webp'),
      _load('assets/bg3_asset.webp'),
    ]);
    farmer1 = results[0];
    farmer2 = results[1];
    chickenWhite = results[2];
    chickenRed = results[3];
    chickenGold = results[4];
    egg = results[5];
    eggGold = results[6];
    coin = results[7];
    hay = results[8];
    bg1 = results[9];
    bg2 = results[10];
    bg3 = results[11];
  }

  Future<ui.Image> _load(String path) async {
    final data = await rootBundle.load(path);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  ui.Image? forEntity(EntityType t) {
    switch (t) {
      case EntityType.chickenWhite:
        return chickenWhite;
      case EntityType.chickenRed:
        return chickenRed;
      case EntityType.chickenGold:
        return chickenGold;
      case EntityType.egg:
        return egg;
      case EntityType.eggGold:
        return eggGold;
      case EntityType.coin:
        return coin;
      case EntityType.hay:
        return hay;
    }
  }

  ui.Image? bgForIndex(int i) {
    switch (i % 3) {
      case 0:
        return bg1;
      case 1:
        return bg2;
      default:
        return bg3;
    }
  }
}
