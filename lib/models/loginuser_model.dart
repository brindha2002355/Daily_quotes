import 'package:flutter/foundation.dart';

class Loginuser{
  final String email;
  final String password;

  Loginuser({required this.email, required this.password});
factory Loginuser.fromJson(Map<String,dynamic>json){
  return Loginuser(email:json["email"]??"", password: json["password"]??"");
}
Map<String,dynamic>toJson(){
  return {
   "email": email,
    "password": password
  };
}

}