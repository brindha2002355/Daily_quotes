import 'dart:convert';

class DeleteAccount{
  final String email;

  DeleteAccount({required this.email});

  factory DeleteAccount.fromJson(Map<String,dynamic>json){
    return DeleteAccount(email: json["email"]??"");
  }
  Map<String,dynamic>toJson(){
    return{
      "email":email,
    };
  }

}