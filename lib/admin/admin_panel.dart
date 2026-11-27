import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';
import '../services/firebase_service.dart';



class AdminPanel extends StatefulWidget {

  const AdminPanel({super.key});


  @override
  State<AdminPanel> createState() => _AdminPanelState();

}


bool _isAdding = false;

class _AdminPanelState extends State<AdminPanel> {

final FirebaseService _firebaseService =
    FirebaseService();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();



  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();



  final ImagePicker _picker =
      ImagePicker();
  
  final TextEditingController _nameController =
    TextEditingController();

  final TextEditingController _priceController =
    TextEditingController();


  late Future<List<Product>> _productsFuture;


String _name = '';

String _category = 'خضار وفواكه';

String _unit = 'كيلو';

double _price = 0;

bool _isOffer = false;


// الأصناف
bool _hasVariants = false;

final TextEditingController _variant1PriceController =
    TextEditingController();

final TextEditingController _variant2PriceController =
    TextEditingController();



  Uint8List? _selectedImage;

  String? _imageName;




  final List<String> _categories = [

    'خضار',

   'فواكه',

    'لحوم ودواجن',

    'عصائر طبيعية',

    'مخللات',

    ' المنتجات البلدية ',
  ];




  final List<String> _units = [

    'نصف كيلو',

    'كيلو',

    'حبة',

    'طبق',

    'صندوق',

  ];





  @override
  void initState() {

    super.initState();


    _productsFuture =
        _firebaseService.getProducts();

  }








  void _refreshProducts() {

    setState(() {

      _productsFuture =
          _firebaseService.getProducts();

    });

  }






  Future<void> _pickImage() async {


    final XFile? image =
        await _picker.pickImage(

          source: ImageSource.gallery,

        );



    if (image != null) {


      final bytes =
          await image.readAsBytes();



      setState(() {

        _selectedImage = bytes;

        _imageName = image.name;


      });


    }


  }
    // ================= ADD PRODUCT =================


  Future<void> _addProduct() async {

if (_isAdding) return;

setState(() {
  _isAdding = true;
});
    if (!_formKey.currentState!.validate()) {

      return;

    }

if (_hasVariants) {

  if (_variant1PriceController.text.isEmpty ||
      _variant2PriceController.text.isEmpty) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("أدخل أسعار الصنفين"),
        backgroundColor: Colors.red,
      ),
    );

    return;
  }

} else {

  if (_priceController.text.isEmpty) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("أدخل السعر"),
        backgroundColor: Colors.red,
      ),
    );

    return;
  }

}

    if (_selectedImage == null ||
        _imageName == null) {


      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content:
              Text(
                "الرجاء اختيار صورة المنتج",
              ),
              

        ),

      );


      return;

    }





  _formKey.currentState!.save();




    try {



      final exists =
          await _firebaseService.productExists(
            _name,
          );



      if (exists) {


        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(

            content:
                Text(
                  "المنتج موجود مسبقاً",
                ),

            backgroundColor:
                Colors.red,

          ),

        );


        return;


      }






      final product =
          Product(

            id: '',

            name:
                _name,

            category:
                _category,

            price:
    _hasVariants ? 0 : _price,

variants: _hasVariants
    ? {
        "الصنف الأول":
            double.parse(
              _variant1PriceController.text.trim(),
            ),

        "الصنف الثاني":
            double.parse(
              _variant2PriceController.text.trim(),
            ),
      }
    : {},

            imageUrl:
                '',

            unit:
                _unit,

            isOffer:
                _isOffer,

          );






      await _firebaseService.addProduct(

        product,

        _selectedImage!,

        _imageName!,

      );






      if (!mounted) return;



      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content:
              Text(
                "تم إضافة المنتج بنجاح",
              ),

          backgroundColor:
              Colors.green,

        ),

      );


setState(() {


  _name = '';
  _price = 0;

  _nameController.clear();

  _priceController.clear();


  _variant1PriceController.clear();

  _variant2PriceController.clear();


  _selectedImage = null;

  _imageName = null;


  _isOffer = false;

  _hasVariants = false;


  _category = 'خضار ';

  _unit = 'كيلو';


});


      _formKey.currentState!.reset();


      _refreshProducts();


setState(() {
  _isAdding = false;
});

    } catch (e) {

setState(() {
  _isAdding = false;
});

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content:
              Text(
                "خطأ أثناء الإضافة: $e",
              ),

          backgroundColor:
              Colors.red,

        ),

      );


    }


  }







  // ================= DELETE PRODUCT =================


  Future<void> _deleteProduct(
      String id,
  ) async {


    try {


      await _firebaseService.deleteProduct(
        id,
      );


      _refreshProducts();



    } catch(e) {


      print(e);


    }


  }





// ================= EDIT PRICE =================
Future<void> _editPrice(Product product) async {
  final controller =
      TextEditingController(text: product.price.toString());

  final List<String> categories = [
    'خضار',
    'فواكه',
    'عصائر طبيعية',
    'لحوم ودواجن',
    'مخللات',
    'المنتجات البلدية',
  ];

  String selectedCategory = categories.contains(product.category)
      ? product.category
      : categories.first;

  await showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("تعديل السعر والمجموعة"),
            content: SizedBox(
              width: 350,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: "السعر الجديد",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: "المجموعة",
                      border: OutlineInputBorder(),
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setStateDialog(() {
                        selectedCategory = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("إلغاء"),
              ),
              ElevatedButton(
                onPressed: () async {
                  final price = double.tryParse(controller.text);

                  if (price == null) return;

                  await _firebaseService.updateProductPrice(
                    product.id,
                    price,
                    selectedCategory,
                  );

                  if (mounted) {
                    Navigator.pop(context);
                    _refreshProducts();
                  }
                },
                child: const Text("حفظ"),
              ),
            ],
          );
        },
      );
    },
  );
}
    @override
  Widget build(BuildContext context) {

    return Directionality(

      textDirection:
          TextDirection.rtl,


      child: Scaffold(


        appBar: AppBar(

          title:
              const Text(
                "لوحة تحكم الأدمن",
              ),


          backgroundColor:
              Colors.green[700],

        ),




        body:

            SingleChildScrollView(

              padding:
                  const EdgeInsets.all(12),



              child:

                  Column(

                    children: [



                      Card(

                        child:

                            Padding(

                              padding:
                                  const EdgeInsets.all(12),


                              child:

                                  Form(

                                    key:
                                        _formKey,


                                    child:

                                        Column(

                                          children: [


TextFormField(

  controller:
      _nameController,

  decoration:
      const InputDecoration(

        labelText:
            "اسم المنتج",

      ),

                                              validator:
                                                  (value) {


                                                if (value == null ||
                                                    value.trim().isEmpty) {


                                                  return "أدخل اسم المنتج";

                                                }


                                                return null;


                                              },


                                             onSaved: (value) {

  _name =
      _nameController.text.trim();

},


                                            ),




                                            const SizedBox(
                                              height: 10,
                                            ),




                                            ElevatedButton.icon(

                                              onPressed:
                                                  _pickImage,


                                              icon:
                                                  const Icon(
                                                    Icons.image,
                                                  ),



                                              label:

                                                  Text(

                                                    _selectedImage == null

                                                    ? "اختيار صورة المنتج"

                                                    : "تم اختيار الصورة",

                                                  ),

                                            ),





                                            DropdownButtonFormField<String>(

                                              value:
                                                  _category,


                                              items:

                                                  _categories.map(

                                                    (item) {

                                                      return DropdownMenuItem(

                                                        value:
                                                            item,

                                                        child:
                                                            Text(item),

                                                      );

                                                    },

                                                  ).toList(),


                                              onChanged:
                                                  (value) {


                                                setState(() {

                                                  _category =
                                                      value!;

                                                });


                                              },


                                              decoration:
                                                  const InputDecoration(

                                                    labelText:
                                                        "التصنيف",

                                                  ),

                                            ),





                                            DropdownButtonFormField<String>(

                                              value:
                                                  _unit,


                                              items:

                                                  _units.map(

                                                    (item) {

                                                      return DropdownMenuItem(

                                                        value:
                                                            item,

                                                        child:
                                                            Text(item),

                                                      );


                                                    },

                                                  ).toList(),



                                              onChanged:
                                                  (value) {


                                                setState(() {

                                                  _unit =
                                                      value!;

                                                });


                                              },


                                              decoration:
                                                  const InputDecoration(

                                                    labelText:
                                                        "الوحدة",

                                                  ),

                                            ),





                                            SwitchListTile(

                                              title:
                                                  const Text(
                                                    "عرض خاص",
                                                  ),


                                              value:
                                                  _isOffer,


                                              onChanged:
                                                  (value) {


                                                setState(() {


                                                  _isOffer =
                                                      value;


                                                });


                                              },

                                            ),

SwitchListTile(

  title:
      const Text(
        "هل يوجد أصناف؟",
      ),

  value:
      _hasVariants,

  onChanged:
      (value) {

    setState(() {

      _hasVariants = value;

    });

  },

),
if (_hasVariants) ...[

TextFormField(

    controller: _variant1PriceController,

    keyboardType:
        TextInputType.number,

    decoration:
        const InputDecoration(
          labelText: "سعر الصنف الأول",
        ),

    validator: (value) {

      if (_hasVariants &&
          (value == null || value.trim().isEmpty)) {

        return "أدخل سعر الصنف الأول";

      }

      if (_hasVariants &&
          double.tryParse(value!) == null) {

        return "أدخل رقم صحيح";

      }

      return null;

    },

),

 TextFormField(

    controller: _variant2PriceController,

    keyboardType:
        TextInputType.number,

    decoration:
        const InputDecoration(
          labelText: "سعر الصنف الثاني",
        ),

    validator: (value) {

      if (_hasVariants &&
          (value == null || value.trim().isEmpty)) {

        return "أدخل سعر الصنف الثاني";

      }

      if (_hasVariants &&
          double.tryParse(value!) == null) {

        return "أدخل رقم صحيح";

      }

      return null;

    },

),

],



if (!_hasVariants)

  TextFormField(

    controller:
        _priceController,

    decoration:
        const InputDecoration(

          labelText:
              "السعر",

        ),

    keyboardType:
        TextInputType.number,

    validator:
        (value) {

      if (value == null ||
          value.isEmpty) {

        return "أدخل السعر";

      }

      return null;

    },

    onSaved: (value) {

      _price =
          double.tryParse(
            _priceController.text,
          ) ?? 0;

    },

  

                                            ),





                                            const SizedBox(
                                              height: 15,
                                            ),




ElevatedButton(

  onPressed:
      _isAdding ? null : _addProduct,

  child:

      _isAdding

      ? const CircularProgressIndicator()

      : const Text(
          "إضافة المنتج",
        ),

),

                                          ],

                                        ),


                                  ),


                            ),


                      ),






                      const SizedBox(
                        height: 20,
                      ),






                      FutureBuilder<List<Product>>(

                        future:
                            _productsFuture,


                        builder:
                            (context, snapshot) {



                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {


                            return const CircularProgressIndicator();


                          }




                          if (!snapshot.hasData ||
                              snapshot.data!.isEmpty) {


                            return const Text(
                              "لا يوجد منتجات",
                            );


                          }




                          final products =
                              snapshot.data!;




                          return ListView.builder(


                            shrinkWrap:
                                true,


                            physics:
                                const NeverScrollableScrollPhysics(),


                            itemCount:
                                products.length,



                            itemBuilder:
                                (context, index) {


                              final product =
                                  products[index];



                              return Card(


                                child:

                                    ListTile(


                                      leading:

                                          Image.network(

                                            product.imageUrl,

                                            width:
                                                50,

                                            height:
                                                50,

                                            fit:
                                                BoxFit.cover,


                                            errorBuilder:
                                                (context, error, stackTrace) {


                                              return const Icon(
                                                Icons.image,
                                              );


                                            },


                                          ),





                                      title:

                                          Text(
                                            product.name,
                                          ),




subtitle: product.variants.isNotEmpty
    ? Text(
        "الصنف الأول: ${product.variants["الصنف الأول"]} د.أ\n"
        "الصنف الثاني: ${product.variants["الصنف الثاني"]} د.أ",
      )
    : Text(
        "${product.price} د.أ",
      ),




                                      trailing:

                                          Row(

                                            mainAxisSize:
                                                MainAxisSize.min,



                                            children: [



                                              IconButton(

                                                icon:
                                                    const Icon(
                                                      Icons.edit,
                                                      color:
                                                          Colors.blue,
                                                    ),


                                                onPressed:
                                                    () {


                                                  _editPrice(
                                                    product,
                                                  );


                                                },


                                              ),





                                              IconButton(

                                                icon:
                                                    const Icon(
                                                      Icons.delete,
                                                      color:
                                                          Colors.red,
                                                    ),



                                                onPressed:
                                                    () {


                                                  _deleteProduct(
                                                    product.id,
                                                  );


                                                },


                                              ),



                                            ],


                                          ),



                                    ),


                              );


                            },


                          );


                        },


                      ),



                    ],


                  ),


            ),


      ),


    );


  }

}