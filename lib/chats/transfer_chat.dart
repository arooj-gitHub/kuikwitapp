import 'package:flutter/material.dart';
import 'package:kuikwit/custom_app_bar.dart';

class TransferChatScreen extends StatefulWidget {
  const TransferChatScreen({super.key});

  @override
  State<TransferChatScreen> createState() => _TransferChatScreenState();
}

class _TransferChatScreenState extends State<TransferChatScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
          backgroundColor: const Color(0xFFfff5f6f5),
          body:Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              height: 56, // Standard app bar height
              decoration: const BoxDecoration(
                color: Colors.white, // Background color
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12, // Subtle shadow for separation
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        child: const Icon(
                          Icons.arrow_back,
                          color: Color(0xff272525),
                          size: 20,
                        ),
                        onTap: (){
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(width: 8), // Add spacing between the icon and title
                      Text(
                        "Transfer Chat",
                        style: const TextStyle(
                          color: Color(0xff272525),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Image.asset("assets/images/search.png",height: 24,width:24)
                ],
              ),
            ),
            SizedBox(
              height: 15,
            ),
            Expanded(
                flex:10,
                child:ListView.builder(
                itemCount:10,
                itemBuilder: (context,index){return Container(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child:  Row(
                      children: [

                        const SizedBox(
                            width: 12),
                        CircleAvatar(
                          backgroundImage: AssetImage("assets/images/male.png"),
                        ),
                        SizedBox(width:8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              "Agent 01",
                              style: TextStyle(
                                color: Color(0xff272525),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              "User is logged in",
                              style: TextStyle(
                                color: Color(0xff838383),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),

                          ],),// Add spacing between the icon and title

                      ],
                    ),);})),
            Expanded(
                flex:1,
                child: ElevatedButton(
              onPressed: () {

              },
              style: ElevatedButton.styleFrom(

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
                  padding: EdgeInsets.symmetric(horizontal: 10,vertical:10),
                  alignment: Alignment.center,
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width,
                    minHeight: 45,
                  ),
                  child:/*isLoading? Center(child: SizedBox(
                      height:25,
                      width:25,
                      child: CircularProgressIndicator(color:Colors.white)),)*/  const Text(
                    "Transfer",
                    style: TextStyle(
                        color:Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            )),
            SizedBox(height:16)
          ],)
      ),
    );
  }

  Widget getTransferChatData(){
    return ListView.builder(itemBuilder: (context,index){
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [],
          ),
        ],);
    });
  }
}