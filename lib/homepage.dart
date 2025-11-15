import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  List<Map<String, dynamic>> fetchData = [];

  Future<void> getData() async {
    final url = "https://dummyjson.com/quotes";
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final List<dynamic> getData = jsonData["quotes"];

      setState(() {
        fetchData = List<Map<String, dynamic>>.from(getData);
      });
    } else {
      debugPrint("Failed to load data: ${response.statusCode}");
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Quotes", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey,
      ),
      body: fetchData.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: fetchData.length,
              itemBuilder: (context, index) {
                final item = fetchData[index];
                return ListTile(
                  title: Text(item["quote"]),
                  subtitle: Text(item["author"], textAlign: TextAlign.end),
                  leading: CircleAvatar(child: Text(item["id"].toString())),
                );
              },
            ),
    );
  }
}
