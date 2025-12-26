import 'package:flutter/material.dart';
import 'login_page.dart';
import 'reservation_page.dart';
import 'package:hotel_reservation/screens/contact_page.dart';


class HomePage extends StatelessWidget {
  final List<Map<String, String>> rooms = [
    {"name": "Chambre Deluxe", "price": "120€", "image": "assets/images/img3.jpg"},
    {"name": "Suite Junior", "price": "150€", "image": "assets/images/img3.jpg"},
    {"name": "Chambre Standard", "price": "90€", "image": "assets/images/img3.jpg"},
    {"name": "Suite Executive", "price": "200€", "image": "assets/images/img3.jpg"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        elevation: 5,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hotel, color: Colors.orangeAccent),
            SizedBox(width: 10),
            Text(
              "Hotel Barcelona",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  letterSpacing: 1),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.contact_mail, color: Colors.white),
            tooltip: "Contactez-nous",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ContactPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            tooltip: "Déconnexion",
            onPressed: () {
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => LoginPage()));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Description de l'hôtel
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade900,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Bienvenue à l'Hotel Barcelona",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Profitez d’un séjour inoubliable avec nos chambres modernes, "
                    "des services de qualité et une expérience exceptionnelle au cœur de la ville.",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  SizedBox(height: 15),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildServiceChip(Icons.wifi, "Wi-Fi gratuit"),
                      _buildServiceChip(Icons.local_parking, "Parking"),
                      _buildServiceChip(Icons.pool, "Piscine"),
                      _buildServiceChip(Icons.restaurant, "Restaurant"),
                      _buildServiceChip(Icons.spa, "Spa & Bien-être"),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Section Chambres
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "Chambres disponibles",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900),
              ),
            ),
            SizedBox(height: 10),

            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              itemCount: rooms.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15,
                  childAspectRatio: 0.8),
              itemBuilder: (context, index) {
                return _buildRoomCard(context, rooms[index]);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomCard(BuildContext context, Map<String, String> room) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: AssetImage(room["image"]!),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))
        ],
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                room["name"]!,
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
              Text(
                room["price"]!,
                style: TextStyle(
                    color: Colors.greenAccent, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReservationPage(
                        roomName: room["name"]!,
                        roomPrice: room["price"]!,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade900,
                  minimumSize: Size(double.infinity, 30),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: Text("Réserver", style: TextStyle(fontSize: 12)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 18, color: Colors.blue.shade900),
      label: Text(label, style: TextStyle(color: Colors.blue.shade900)),
      backgroundColor: Colors.white,
      elevation: 3,
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    );
  }
}
