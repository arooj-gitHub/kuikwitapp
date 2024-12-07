
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/auth_screens/sign_in_screen.dart';

import '../custom_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  static const String registerMutation = """
  mutation Register(\$username: String!, \$password: String!, \$confirmedPassword: String!, \$email: String!) {
    register(username: \$username, password: \$password, confirmedPassword: \$confirmedPassword, email: \$email) {
      success
      error
      result
    }
  }
""";

  Future<void> registerUser(
      BuildContext context) async {
    final GraphQLClient client = GraphQLProvider.of(context).value;

    final MutationOptions options = MutationOptions(
      document: gql(registerMutation),
      variables: {
        'username': userNameController.text,
        'password': passwordController.text,
        'confirmedPassword': confirmPassController.text,
        'email': emailController.text,
      },
    );

    final QueryResult result = await client.mutate(options);

    if (result.hasException) {
      print('Registration Error: ${result.exception.toString()}');
      return;
    }
    print(result);

    final data = result.data?['register'];

    if(data['error']){
      Fluttertoast.showToast(
        msg:data['error'],
        toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
        gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
        timeInSecForIosWeb: 1,             // For iOS/Web
        backgroundColor:  Color(0xff01C25F),
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }


  }
  bool enableEmail=false;
  bool enablePass=false;
  bool enableName=false;
  bool enableMobile=false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
        backgroundColor: Colors.white,
        body:SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16,vertical:15),
            child: Column(children: [
          
              Image.asset("assets/images/app_logo.png",height:125,width:125),
          
              Container(
                alignment: Alignment.center,
                child: Text(
                  "Hey, welcome To Kuikwit", // First part of the text
                  style: TextStyle(
                    color: Color(0xff272525),
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 5),
              Container(
                alignment: Alignment.center,
                child: Text(
                  "Get started today by entering just a few details", // First part of the text
                  style: TextStyle(
                    color: Color(0xff838383),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height:15),
              CustomTextField(
                isNumeric: false,
                onTap: (){
                  setState(() {
                    enableEmail=false;
                    enablePass=false;
                    enableMobile=false;
                    enableName=true;
                  });
                },
                bgColor: Colors.white,
                controller: userNameController,
                hintText: "Name",
                topHeading: "",
                borderWidth: 1,
                isCommaRequired: false,
                topHeadingFontWeight: FontWeight.w400,
                topHeadingTextColor:Colors.transparent,
                textFieldTextColor: Colors.black,
                textFieldTextSize: 14,
                textFieldFontWeight: FontWeight.w400,
                showError: false,
                isReadOnly: false,
                errorMessage: "",
                onChange: (String value) {}, isTextFieldActive: enableName,
              ),
              SizedBox(height:10),
              CustomTextField(
                isNumeric: false,
                onTap: (){
                  setState(() {
                    enableEmail=true;
                    enablePass=false;
                    enableMobile=false;
                    enableName=false;
                  });
                },
                bgColor: Colors.white,
                controller: emailController,
                hintText: "Email",
                topHeading: "",
                borderWidth: 1,
                isCommaRequired: false,
                topHeadingFontWeight: FontWeight.w400,
                topHeadingTextColor:Colors.transparent,
                textFieldTextColor: Colors.black,
                textFieldTextSize: 14,
                textFieldFontWeight: FontWeight.w400,
                showError: false,
                isReadOnly: false,
                errorMessage: "",
                onChange: (String value) {}, isTextFieldActive: enableEmail,
              ),
              SizedBox(height:10),
              CustomTextField(
                isNumeric: false,
                onTap: (){
                  setState(() {
                    enableEmail=false;
                    enablePass=true;
                    enableMobile=false;
                    enableName=false;
                  });
                },
                bgColor: Colors.white,
                controller: passwordController,
                hintText: "Password",
                topHeading: "",
                borderWidth: 1,
                isCommaRequired: false,
                topHeadingFontWeight: FontWeight.w400,
                topHeadingTextColor:Colors.transparent,
                textFieldTextColor: Colors.black,
                textFieldTextSize: 14,
                textFieldFontWeight: FontWeight.w400,
                showError: false,
                isReadOnly: false,
                errorMessage: "",
                onChange: (String value) {}, isTextFieldActive: enablePass,
              ),
              SizedBox(height:10),
              CustomTextField(
                isNumeric: false,
                onTap: (){
                  setState(() {
                    enableEmail=false;
                    enablePass=false;
                    enableMobile=true;
                    enableName=false;
                  });
                },
                bgColor: Colors.white,
                controller: confirmPassController,
                hintText: "Confirm Password",
                topHeading: "",
                borderWidth: 1,
                isCommaRequired: false,
                topHeadingFontWeight: FontWeight.w400,
                topHeadingTextColor:Colors.transparent,
                textFieldTextColor: Colors.black,
                textFieldTextSize: 14,
                textFieldFontWeight: FontWeight.w400,
                showError: false,
                isReadOnly: false,
                errorMessage: "",
                onChange: (String value) {}, isTextFieldActive: enableMobile,
              ),
          
              SizedBox(height:15),
          
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Remember",
                    style: TextStyle(
                        color:Color(0xff272525),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),
                  ),
          
          
                ],),
              SizedBox(height: 15),
          
              ElevatedButton(
                onPressed: () {
                  registerUser(context);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ).copyWith(
                  backgroundColor:
                  MaterialStateProperty.resolveWith<Color>(
                        (states) => Colors.transparent,
                  ),
                  elevation: MaterialStateProperty.all(
                      0), // Remove button shadow
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    color: Color(0xff4D1277),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width,
                      minHeight: 52,
                    ),
                    child:  Text(
                      "Sign up",
                      style: TextStyle(
                          color:Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                      width:150,height:1,color:Color(0xffE8E8E8)
                  ),
                  Text("Or",  style: TextStyle(
                      color:Color(0xFFB7B7B7),
                      fontSize: 14,
                      fontWeight: FontWeight.w500),),
                  Container(
                      width:150,height:1,color:Color(0xFFffE8E8E8)
                  ),
                ],),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                      height:50,width:70,
                      decoration: BoxDecoration(
                          color:Colors.white,
                          borderRadius: BorderRadius.circular(8),border: Border.all(width:1,color:Color(0xffE8E8E8))
                      ),
                      child:Center(child:Image.asset("assets/images/google.png",height:22,width:22))
                  ),
                  SizedBox(width:15),
                  Container(
                      height:50,width:70,
                      decoration: BoxDecoration(
                          color:Colors.white,
                          borderRadius: BorderRadius.circular(8),border: Border.all(width:1,color:Color(0xffE8E8E8))
                      ),
                      child:Center(child:Image.asset("assets/images/fb.png",height:22,width:22))
                  ),
                  SizedBox(width:15),
                  Container(
                      height:50,width:70,
                      decoration: BoxDecoration(
                          color:Colors.white,
                          borderRadius: BorderRadius.circular(8),border: Border.all(width:1,color:Color(0xffE8E8E8))
                      ),
                      child:Center(child:Image.asset("assets/images/ln.png",height:22,width:22))
                  ),
                ],),
             SizedBox(height:25),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have an account? ",
                    style: TextStyle(
                        color:Color(0xff838383),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),
                  ),
                  GestureDetector(
                    onTap:(){
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => SignInScreen()),
                      );
                    },
                    child: Text(
                      "Sign in",
                      style: TextStyle(
                          color:Color(0xff4D1277),
                          fontSize: 14,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
          
                ],),
          
          
            ],),
          ),
        )
    ),

    );
  }
}
