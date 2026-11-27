import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/product.dart';


class FirebaseService {


  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;


  final FirebaseStorage _storage =
      FirebaseStorage.instance;



  // ================= GET PRODUCTS =================

  Future<List<Product>> getProducts() async {

    try {

      final snapshot =
          await _firestore
              .collection('products')
              .get();


      return snapshot.docs.map((doc) {


        return Product.fromFirestore(
          doc.id,
          doc.data(),
        );


      }).toList();


    } catch (e) {

      print("Get products error: $e");

      return [];

    }

  }





  // ================= CHECK PRODUCT =================

  Future<bool> productExists(
      String name,
  ) async {


    try {


      final result =
          await _firestore
              .collection('products')
              .where(
                'name',
                isEqualTo: name,
              )
              .get();



      return result.docs.isNotEmpty;



    } catch (e) {


      print("Check product error: $e");

      return false;


    }


  }





  // ================= ADD PRODUCT =================

  Future<void> addProduct(

      Product product,

      Uint8List imageBytes,

      String imageName,

  ) async {


    try {


      // رفع الصورة إلى Storage

      final storageRef =
          _storage
              .ref()
             .child(
 'products/${DateTime.now().millisecondsSinceEpoch}_$imageName',
);
      await storageRef.putData(
        imageBytes,
      );



      final imageUrl =
          await storageRef.getDownloadURL();
       final imagePath = storageRef.fullPath;



      // إضافة المنتج إلى Firestore

      await _firestore
          .collection('products')
          .add({

            "name":
                product.name,


            "category":
                product.category,


            "price":
                product.price,


            "unit":
                product.unit,


            "isOffer":
                product.isOffer,


            "variants":
                product.variants,


            "imageUrl":
                imageUrl,


                "imagePath":
    imagePath,


          }
          
          
          );



      print("تمت إضافة المنتج بنجاح");



    } catch(e) {


      print(
        "Add product error: $e",
      );


      rethrow;


    }


  }






  // ================= UPDATE PRICE =================


  Future<void> updateProductPrice(

      String id,

      double price,

  ) async {


    try {


      await _firestore
          .collection('products')
          .doc(id)
          .update({

            "price":
                price,

          });


      print(
        "تم تعديل السعر",
      );



    } catch(e) {


      print(
        "Update price error: $e",
      );


      rethrow;


    }


  }








  // ================= DELETE PRODUCT =================


Future<void> deleteProduct(
    String id,
) async {

  try {

    // جلب بيانات المنتج قبل الحذف
    final productDoc =
        await _firestore
            .collection('products')
            .doc(id)
            .get();


    final data =
        productDoc.data();


    if(data != null){

      final imagePath =
          data['imagePath'];


      // حذف الصورة من Storage
      if(imagePath != null &&
          imagePath.toString().isNotEmpty){

        await _storage
            .ref(imagePath)
            .delete();

      }

    }


    // حذف المنتج من Firestore
    await _firestore
        .collection('products')
        .doc(id)
        .delete();


    print("تم حذف المنتج والصورة");


  } catch(e){

    print(
      "Delete product error: $e",
    );

    rethrow;

  }

}


// ================= ADD ORDER =================

Future<void> addOrder(
    Map<String, dynamic> orderData,
) async {

  try {

    await _firestore
        .collection('orders')
        .add({

          ...orderData,

          "created":
              FieldValue.serverTimestamp(),

        });


    print("تم إرسال الطلب بنجاح");


  } catch(e) {

    print("Add order error: $e");

    rethrow;

  }

}


Future<void> updateProductVariants(
    String id,
    Map<String, dynamic> variants,
) async {

  await _firestore
      .collection('products')
      .doc(id)
      .update({

        "variants": variants,

      });

}

}