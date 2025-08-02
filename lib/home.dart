import 'package:flutter/material.dart';
import 'package:prototype_demo/login.dart';


class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome Home"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage()));
            },
            icon: Icon(Icons.logout),
          )
        ],
      ),
      body: Center(
        child: Text("You are now logged in!", style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
