import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> addMedicalStoresData() async {
  // Get reference to the Firestore collection 'medical_stores'
  CollectionReference medicalStores = FirebaseFirestore.instance.collection('medical_stores');

  // Add documents for each store
  try {
    await medicalStores.add({
      'name': "Pravara Medical Hospital",
      'address': "Loni Bk., Rahata, Ahmednagar, Maharashtra",
      'latitude': 19.8872,
      'longitude': 74.5758,
      'description': "A comprehensive medical facility adjacent to the Pravara Rural Engineering College campus, offering a range of healthcare services.",
    });
    await medicalStores.add({
      'name': "Yash Medical",
      'address': "Kote Gali, Opposite Loni Bus Stand, Loni, Maharashtra",
      'latitude': 19.8870,
      'longitude': 74.5755,
      'description': "A medical store located opposite the Loni Bus Stand, providing various pharmaceutical products.",
    });
    await medicalStores.add({
      'name': "Dwarka Inn",
      'address': "Near Yash Medical, Kote Gali, Loni, Maharashtra",
      'latitude': 19.8871,
      'longitude': 74.5756,
      'description': "A guesthouse near Yash Medical, offering lodging facilities for visitors and patients.",
    });
    await medicalStores.add({
      'name': "Ratan Mart & Sarnot Shoppee",
      'address': "Near PVP College, Loni, Maharashtra",
      'latitude': 19.8875,
      'longitude': 74.5760,
      'description': "Shops offering a variety of goods, including medical supplies, near PVP College.",
    });
    await medicalStores.add({
      'name': "MDS Guest House",
      'address': "In front of Pravara Medical Trust Hospital, Behind Hotel Celebration, Loni, Maharashtra",
      'latitude': 19.8878,
      'longitude': 74.5762,
      'description': "A guesthouse located near the Pravara Medical Trust Hospital, providing accommodation for patients and their families.",
    });

    print('Medical stores data added successfully!');
  } catch (e) {
    print('Error adding data: $e');
  }
}
