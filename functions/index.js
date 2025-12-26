const functions = require("firebase-functions");
const admin = require("firebase-admin");
const nodemailer = require("nodemailer");

admin.initializeApp();

// 1. Configuration de l'email (Gmail)
const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
        user: "tonemail@gmail.com",      // ← mets ton email
        pass: "mot_de_passe_app",        // ← mot de passe d'application
    }
});

// 2. Fonction qui s'exécute quand une réservation est créée
exports.sendReservationEmail = functions.firestore
    .document('reservations/{id}')
    .onCreate((snap, context) => {

        const data = snap.data();

        const mailOptions = {
            from: "Hotel Service <tonemail@gmail.com>",
            to: data.email,    // email du client
            subject: "Votre réservation est confirmée ✔️",
            html: `
                <h2>Bonjour ${data.nom},</h2>
                <p>Votre réservation a été confirmée.</p>
                <p><b>Détails :</b></p>
                <ul>
                    <li>Chambre : ${data.chambre}</li>
                    <li>Date : ${data.date}</li>
                    <li>Prix : ${data.prix} €</li>
                </ul>
                <br>
                <p>Merci pour votre confiance !</p>
            `
        };

        return transporter.sendMail(mailOptions)
            .then(() => console.log("Email envoyé"))
            .catch(err => console.log("Erreur:", err));
    });
