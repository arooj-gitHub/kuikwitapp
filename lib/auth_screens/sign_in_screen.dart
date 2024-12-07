
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kuikwit/auth_screens/forget_pass_screen.dart';
import 'package:kuikwit/auth_screens/sign_up_screen.dart';
import 'package:kuikwit/custom_text_field.dart';
import 'package:kuikwit/helper_functions.dart';
import 'package:kuikwit/home_screen.dart';
import 'package:kuikwit/profile_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool enableEmail=false;
  bool enablePass=false;
  bool isLoading=false;
  final String loginMutation = """
    mutation Login(\$email: String!, \$password: String!) {
      login(email: \$email, password: \$password) {
        id
        username
        pseudonym
        name
        status
        accessToken
        refreshToken
        designation {
          id
          name
          paneltype
        }
        managerId
        email
        number
        picture
        settings
        labels
        pagesData
        pages
        switchaccountsettings
        onlineStatus
        isUserLoggedIn
        mainSuperAdminId
        message
      }
    }
  """;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
      backgroundColor: Colors.white,
      body:Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16,vertical:20),
        child: Column(children: [

          Image.asset("assets/images/app_logo.png",height:125,width:125),
          Container(
            alignment: Alignment.center,
            child: const Text(
              "Hey, welcome Back", // First part of the text
              style: TextStyle(
                color: Color(0xff272525),
                fontSize: 26,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            alignment: Alignment.center,
            child: const Text(
              "Enter your credentials to access your account", // First part of the text
              style: TextStyle(
                color: Color(0xff838383),
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height:15),
          CustomTextField(
            isNumeric: false,
            onTap: (){
              setState(() {
                enableEmail=!enableEmail;
                enablePass=false;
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
          const SizedBox(height:10),
          CustomTextField(
            isNumeric: false,
            onTap: (){
              setState(() {
                enableEmail=false;
                enablePass=!enablePass;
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
          const SizedBox(height:15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Remember",
                style: TextStyle(
                    color:Color(0xff272525),
                    fontSize: 14,
                    fontWeight: FontWeight.w400),
              ),
              GestureDetector(
                onTap:(){
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const ForgetPassScreen()),
                  );
                },
                child: const Text(
                  "Forget Password?",
                  style: TextStyle(
                      color:Color(0xff272525),
                      fontSize: 14,
                      fontWeight: FontWeight.w400),
                ),
              ),

            ],),
          const SizedBox(height: 15),

          Mutation(
            options: MutationOptions(
              document: gql(loginMutation),
              onCompleted: (dynamic resultData) {
                setState(() {
                  isLoading=false;
                });
                if(resultData!=null){
                  Fluttertoast.showToast(
                    msg:"User Login successfully",
                    toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
                    gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
                    timeInSecForIosWeb: 1,             // For iOS/Web
                    backgroundColor:  Color(0xff01C25F),
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                  HelperFunctions.saveUserData(resultData['login']);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) =>  DashboardScreen()),
                  );
                }

              },
              onError: (error) {
                setState(() {
                  isLoading=false;
                });
                print('Login Failed: ${error?.graphqlErrors}');

                Fluttertoast.showToast(
                  msg:"Something went wrong" ,
                  toastLength: Toast.LENGTH_SHORT,  // or Toast.LENGTH_LONG
                  gravity: ToastGravity.BOTTOM,     // Position: TOP, BOTTOM, CENTER
                  timeInSecForIosWeb: 1,             // For iOS/Web
                  backgroundColor:  Color(0xfff83838),
                  textColor: Colors.white,
                  fontSize: 16.0,
                );
              },
            ),
            builder: (RunMutation runMutation, QueryResult? result) {
              return    ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading=true;
                  });
                  runMutation({
                    'email': emailController.text,
                    'password': passwordController.text,
                  });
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
                    color: const Color(0xff4D1277),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width,
                      minHeight: 52,
                    ),
                    child:isLoading? Center(child: SizedBox(
                        height:25,
                        width:25,
                        child: CircularProgressIndicator(color:Colors.white)),):  const Text(
                      "Sign in",
                      style: TextStyle(
                          color:Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              );
            },
          ),


          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
            Container(
              width:150,height:1,color:const Color(0xffE8E8E8)
            ),
            const Text("Or",  style: TextStyle(
                color:Color(0xFFB7B7B7),
                fontSize: 14,
                fontWeight: FontWeight.w500),),
            Container(
                width:150,height:1,color:const Color(0xFFffE8E8E8)
            ),
          ],),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
            Container(
              height:50,width:70,
              decoration: BoxDecoration(
                  color:Colors.white,
                  borderRadius: BorderRadius.circular(8),border: Border.all(width:1,color:const Color(0xffE8E8E8))
              ),
              child:Center(child:Image.asset("assets/images/google.png",height:22,width:22))
            ),
              const SizedBox(width:15),
              Container(
                height:50,width:70,
                decoration: BoxDecoration(
                    color:Colors.white,
                    borderRadius: BorderRadius.circular(8),border: Border.all(width:1,color:const Color(0xffE8E8E8))
                ),
                  child:Center(child:Image.asset("assets/images/fb.png",height:22,width:22))
              ),
              const SizedBox(width:15),
              Container(
                height:50,width:70,
                decoration: BoxDecoration(
                    color:Colors.white,
                    borderRadius: BorderRadius.circular(8),border: Border.all(width:1,color:const Color(0xffE8E8E8))
                ),
                  child:Center(child:Image.asset("assets/images/ln.png",height:22,width:22))
              ),
            ],),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Need new account? ",
                style: TextStyle(
                    color:Color(0xff838383),
                    fontSize: 14,
                    fontWeight: FontWeight.w400),
              ),
              GestureDetector(
                onTap:(){
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const SignUpScreen()),
                  );
                },
                child: const Text(
                  "Sign up free",
                  style: TextStyle(
                      color:Color(0xff4D1277),
                      fontSize: 14,
                      fontWeight: FontWeight.w500),
                ),
              ),

            ],),


        ],),
      )
    ),

    );
  }
}
