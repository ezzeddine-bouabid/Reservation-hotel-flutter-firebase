import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationPage extends StatefulWidget {
  final String roomName;
  final String roomPrice;

  ReservationPage({required this.roomName, required this.roomPrice});

  @override
  _ReservationPageState createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  int guests = 1;
  DateTime? checkIn;
  DateTime? checkOut;
  bool isLoading = false;

  Future<Map<String, dynamic>> saveReservation() async {
    try {
      // Convertir les dates en Timestamp Firebase
      final checkInTimestamp = Timestamp.fromDate(checkIn!);
      final checkOutTimestamp = Timestamp.fromDate(checkOut!);

      final docRef = await FirebaseFirestore.instance.collection("reservations").add({
        "roomName": widget.roomName,
        "roomPrice": widget.roomPrice,
        "clientName": name,
        "guests": guests,
        "checkIn": checkInTimestamp,
        "checkOut": checkOutTimestamp,
        "timestamp": Timestamp.now(),
      });

      print("Réservation enregistrée avec ID: ${docRef.id}");

      final docSnap = await docRef.get();
      return {"id": docRef.id, ...docSnap.data()!};
    } catch (e) {
      print("Erreur lors de l'enregistrement: $e");
      rethrow;
    }
  }

  void showReservationDialog(Map<String, dynamic> reservation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Réservation confirmée ✓"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ID: ${reservation['id']}", style: TextStyle(fontSize: 12, color: Colors.grey)),
            SizedBox(height: 10),
            Text("Nom: ${reservation['clientName']}", style: TextStyle(fontWeight: FontWeight.bold)),
            Text("Chambre: ${reservation['roomName']}"),
            Text("Prix: ${reservation['roomPrice']}"),
            Text("Nombre de personnes: ${reservation['guests']}"),
            SizedBox(height: 5),
            Text("Arrivée: ${(reservation['checkIn'] as Timestamp).toDate().toLocal().toString().split(' ')[0]}"),
            Text("Départ: ${(reservation['checkOut'] as Timestamp).toDate().toLocal().toString().split(' ')[0]}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Fermer le dialog
              Navigator.pop(context); // Retourner à la page précédente
            },
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Réserver ${widget.roomName}"),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Nom complet
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: "Nom complet",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez entrer votre nom";
                      }
                      return null;
                    },
                    onSaved: (value) => name = value!.trim(),
                  ),
                  SizedBox(height: 20),
                  
                  // Nombre de personnes
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: "Nombre de personnes",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      prefixIcon: Icon(Icons.group),
                    ),
                    keyboardType: TextInputType.number,
                    initialValue: "1",
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez entrer le nombre";
                      }
                      final number = int.tryParse(value);
                      if (number == null || number < 1) {
                        return "Veuillez entrer un nombre valide";
                      }
                      return null;
                    },
                    onSaved: (value) => guests = int.parse(value!),
                  ),
                  SizedBox(height: 20),
                  
                  // Date d'arrivée
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: checkIn == null
                          ? "Date d'arrivée"
                          : "Arrivée: ${checkIn!.toLocal().toString().split(' ')[0]}",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (value) {
                      if (checkIn == null) {
                        return "Veuillez sélectionner une date d'arrivée";
                      }
                      return null;
                    },
                    onTap: () async {
                      DateTime? date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() => checkIn = date);
                      }
                    },
                  ),
                  SizedBox(height: 20),
                  
                  // Date de départ
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: checkOut == null
                          ? "Date de départ"
                          : "Départ: ${checkOut!.toLocal().toString().split(' ')[0]}",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (value) {
                      if (checkOut == null) {
                        return "Veuillez sélectionner une date de départ";
                      }
                      if (checkIn != null && checkOut!.isBefore(checkIn!)) {
                        return "La date de départ doit être après l'arrivée";
                      }
                      return null;
                    },
                    onTap: () async {
                      if (checkIn == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Veuillez d'abord sélectionner la date d'arrivée")),
                        );
                        return;
                      }
                      DateTime? date = await showDatePicker(
                        context: context,
                        initialDate: checkIn!.add(Duration(days: 1)),
                        firstDate: checkIn!.add(Duration(days: 1)),
                        lastDate: DateTime.now().add(Duration(days: 366)),
                      );
                      if (date != null) {
                        setState(() => checkOut = date);
                      }
                    },
                  ),
                  SizedBox(height: 30),
                  
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade900,
                      padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: isLoading ? null : () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();

                        setState(() => isLoading = true);

                        try {
                          // Enregistrement dans Firestore
                          final reservationData = await saveReservation();

                          // Affichage du dialog avec détails
                          showReservationDialog(reservationData);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Erreur lors de l'enregistrement: $e"),
                              backgroundColor: Colors.red,
                            ),
                          );
                        } finally {
                          setState(() => isLoading = false);
                        }
                      }
                    },
                    child: Text(
                      "Confirmer la réservation",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Indicateur de chargement
          if (isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}