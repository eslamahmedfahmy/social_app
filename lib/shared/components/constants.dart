import 'package:flutter/foundation.dart';
import 'package:social_app/models/user_model.dart';

void printFullText(String text){
  final pattern=RegExp('.{1,800}');
  pattern.allMatches(text).forEach((match)=>debugPrint(match.group(0)));
}

String? myId='';
String? deviceToken='';
bool openToAdd=false;
late UserModel myModel;
bool? notification;