class RegisterUser{
  final String fullname;
  final String email;
  final String password;
  final String confirmPassword;

  RegisterUser({required this.fullname, required this.email, required this.password,  required this.confirmPassword});
  factory RegisterUser.fromJson(Map<String,dynamic>json){
    return RegisterUser(fullname: json["fullname"], email: json["email"], password: json["password"], confirmPassword: json["confirmPassword"]);
  }
  Map<String,dynamic>toJson(){
    return {
      "fullname": fullname,
      "email": email, "password": password,"confirmPassword": confirmPassword
    };

}
}