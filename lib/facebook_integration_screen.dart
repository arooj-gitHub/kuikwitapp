

import 'package:flutter/material.dart';

class FacebookIntegration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Image.asset("assets/images/mes.png",height:45,width:45),const SizedBox(height:10),
        const Text(
          'Connect your Facebook page',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Text(
          'Handle your Messenger conversations directly in your Kuikwit panel and answer customer questions.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {},
          child: const Text('Connect to Facebook'),
         /// style: ElevatedButton.styleFrom(primary: Colors.purple),
        ),
      /*  const Divider(height: 32),
        const Text('Accept chats from Facebook Messenger', style: TextStyle(fontWeight: FontWeight.bold)),
        SwitchListTile(
          title: const Text('Testing Page 01'),
          value: true,
          onChanged: (bool value) {},
        ),
        SwitchListTile(
          title: const Text('Testing Page 02'),
          value: true,
          onChanged: (bool value) {},
        ),
        SwitchListTile(
          title: const Text('Testing Page 03'),
          value: true,
          onChanged: (bool value) {},
        ),
        SwitchListTile(
          title: const Text('Testing Page 04'),
          value: false,
          onChanged: (bool value) {},
        ),
        SwitchListTile(
          title: const Text('Testing Page 05'),
          value: true,
          onChanged: (bool value) {},
        ),*/
      ],
    );
  }
}
