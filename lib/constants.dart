import 'package:flutter/material.dart';

const kPrimaryColor = Color.fromRGBO(9, 72, 63, 1);
const kSecondaryColor = Color.fromRGBO(15, 89, 76, 1);
const kBeigeColor = Color.fromRGBO(245, 245, 220, 1);
const double kButtonRadius = 25;

class AppConstants {
  static double deviceWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double deviceHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }
}
