import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class WaterSearchPage extends StatefulWidget {
  const WaterSearchPage({super.key});

  @override
  State<WaterSearchPage> createState() => _WaterSearchPageState();
}

class _WaterSearchPageState extends State<WaterSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  Map<String, dynamic>? waterData;
  bool isLoading = false;
  String message = "";
  // Default to mock mode so the app always returns deterministic results
  // even when Firebase is not configured. Change the switch in the AppBar
  // to toggle real Firestore access.
  bool useMock = true;

  // Simple in-memory mock dataset used when useMock == true
  final List<Map<String, dynamic>> _mockDataset = [
    {
      'id': 'mock1',
      'name': 'Alice',
      'intake': 850,
      'time': '2025-11-09 09:00'
    },
    {
      'id': 'mock2',
      'name': 'Bob',
      'intake': 1200,
      'time': '2025-11-09 10:30'
    },
  ];

  Future<void> searchUser() async {
    setState(() {
      isLoading = true;
      waterData = null;
      message = "";
    });

    String name = _searchController.text.trim();
    if (name.isEmpty) {
      setState(() {
        message = "Please enter a name to search.";
        isLoading = false;
      });
      return;
    }

    try {
      if (useMock) {
        // Search the mock dataset for a matching name (case-insensitive)
        final found = _mockDataset.firstWhere(
            (d) => (d['name'] as String).toLowerCase() == name.toLowerCase(),
            orElse: () => <String, dynamic>{});

        if (found.isNotEmpty) {
          setState(() {
            waterData = Map<String, dynamic>.from(found);
            isLoading = false;
          });
        } else {
          setState(() {
            message = "No record found for this name!";
            isLoading = false;
          });
        }
        return;
      }

      // Ensure Firebase has been initialized before calling Firestore.
      if (Firebase.apps.isEmpty) {
        setState(() {
          message =
              'Firebase is not initialized for this platform. Toggle Mock to test without Firebase.';
          isLoading = false;
        });
        return;
      }

      QuerySnapshot<Map<String, dynamic>> query = await FirebaseFirestore
          .instance
          .collection('water_intake')
          .where('name', isEqualTo: name)
          .get();

      if (query.docs.isNotEmpty) {
        final firstDoc = query.docs.first;
        setState(() {
          // include the document id so the UI can show it
          waterData = Map<String, dynamic>.from(firstDoc.data());
          waterData!['id'] = firstDoc.id;
          isLoading = false;
        });
      } else {
        setState(() {
          message = "No record found for this name!";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        message = "Error fetching data: $e";
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search Water Intake Record"),
        backgroundColor: Colors.lightBlueAccent,
        actions: [
          Row(children: [
            const Padding(
              padding: EdgeInsets.only(right: 6.0),
              child: Text('Mock', style: TextStyle(fontSize: 14)),
            ),
            Switch(
              value: useMock,
              onChanged: (v) => setState(() => useMock = v),
            ),
          ])
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: "Enter User Name",
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => searchUser(),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: searchUser,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text("Search"),
          ),
          const SizedBox(height: 24),

          // Visible indicator that mock data is active
          if (useMock)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Using mock data — toggle "Mock" in the app bar to switch to Firestore',
                style: TextStyle(fontSize: 13),
              ),
            ),


          if (isLoading) const CircularProgressIndicator(),

          if (waterData != null)
            Card(
              elevation: 5,
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      "💧 ${waterData!['name']}",
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    if (waterData!['id'] != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        "ID: ${waterData!['id']}",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text("Water Intake: ${waterData!['intake']} ml",
                        style: const TextStyle(fontSize: 18)),
                    Text("Time: ${waterData!['time']}",
                        style: const TextStyle(fontSize: 16)),
                    if (waterData!['intake'] is int &&
                        waterData!['intake'] < 1000)
                      const Text(
                        "⚠️ Low Water Intake!",
                        style: TextStyle(color: Colors.red, fontSize: 16),
                      ),
                  ],
                ),
              ),
            ),

          if (message.isNotEmpty)
            Text(
              message,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
        ]),
      ),
    );
  }
}
