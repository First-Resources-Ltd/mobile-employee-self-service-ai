import 'package:flutter/material.dart';

class CardData {
  Color color;
  double x, y, z, angle;
  final int idx;
  double alpha = 0;
  BuildContext context;

  Color get lightColor {
    var val = HSVColor.fromColor(color);
    return val.withSaturation(.5).withValue(.8).toColor();
  }

  CardData(this.idx) {
    color = Colors.primaries[idx % Colors.primaries.length];
    x = 0;
    y = 0;
    z = 0;
  }

  String get assetImage {
    if (idx == 0) {
      return 'assets/images/image2.jpg'; // profile
    } else if (idx == 1) {
      return 'assets/images/image5.jpg'; // profile perusahaan
    } else if (idx == 2) {
      return 'assets/images/image1.jpg'; //berita
    } else if (idx == 3) {
      return 'assets/images/image3.jpg'; // mms
    } else if (idx == 4) {
      return 'assets/images/image8.jpg'; // rencana pekerjaan
    } else if (idx == 5) {
      return 'assets/images/image7.jpg'; // klaim kesehatan
    } else if (idx == 6) {
      return 'assets/images/image11.jpg'; // tugas luar kantor
    } else if (idx == 7) {
      return 'assets/images/image9.jpg'; // klaim perjalanan dinas
    } else if (idx == 8) {
      return 'assets/images/image4.jpg'; // perjalanan dinas
    } else {
      return 'assets/images/image6.jpg'; //off management
    }
  }

  String get textData {
    if (idx == 0) {
      return 'Profil';
    } else if (idx == 1) {
      return 'Profil Perusahaan';
    } else if (idx == 2) {
      return 'Berita';
    } else if (idx == 3) {
      return 'Manager Management System';
    } else if (idx == 4) {
      return 'Rencana Pekerjaan';
    } else if (idx == 5) {
      return 'Klaim Kesehatan';
    } else if (idx == 6) {
      return 'Tugas Luar Kantor';
    } else if (idx == 7) {
      return 'Klaim Perjalanan Dinas';
    } else if (idx == 8) {
      return 'Perjalanan Dinas';
    } else {
      return 'Off management';
    }
  }
}
