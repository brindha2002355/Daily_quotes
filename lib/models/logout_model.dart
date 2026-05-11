class logout{
  final String email;

  logout({required this.email});
  factory logout.fromJson(Map<String,dynamic>json){
    return logout(email: json["email"]??'');
  }
  Map<String,dynamic>toJson(){
    return{
      "email":email
    };
  }
}