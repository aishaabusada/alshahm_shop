import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firebase_service.dart';
import 'package:alshahm_shop/models/product.dart';
class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});
  @override
  State<CustomerHomePage> createState() =>
      _CustomerHomePageState();
}
class _CustomerHomePageState extends State<CustomerHomePage> {
final FirebaseService _pbService =
    FirebaseService();
  late Future<List<Product>> _productsFuture;
  // السلة
  final Map<String, Map<String, dynamic>> _cart = {};
  final Map<String, String?> _selectedVariants = {};
@override
void initState() {
  super.initState();
  _productsFuture = _pbService.getProducts();
}
  String _selectedCategory = 'الكل';
  // موقع أسواق الشهم
  final double _marketLat = 32.5578833;
  final double _marketLng = 35.8059876;
  double _deliveryFee = 0;
  // ==================================================
  // إضافة للسلة
  // ==================================================
  void _addToCart(
      Product product,
      double qty,
      String? variant, {
        double? fixedPrice,
      }) {
    setState(() {
      String key =
          product.id +
              (variant ?? '') +
              (fixedPrice != null
                  ? fixedPrice.toString()
                  : '');
      if (_cart.containsKey(key)) {
        if (fixedPrice == null) {
          _cart[key]!['qty'] += qty;
        }
      } else {
        _cart[key] = {
          'product': product,
          'qty': qty,
          'variant': variant,
          'isFixedPrice':
          fixedPrice != null,
          'fixedPrice':
          fixedPrice,
        };
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          fixedPrice != null
              ? 'تمت إضافة ${product.name} بسعر ${fixedPrice.toStringAsFixed(2)} د.أ ✔'
              : 'تمت إضافة ${product.name} للسلة ✔',
        ),
      ),
    );
  }
  // ==================================================
  // حساب مجموع المنتجات
  // ==================================================
  double _calculateSubtotal() {
    double total = 0;
    for (var item in _cart.values) {
      Product product =
      item['product'];
      if (item['isFixedPrice'] == true) {
        total += item['fixedPrice'];
      } else {
        double price;
       if (item['variant'] != null &&
    product.variants!.isNotEmpty) {
          price =
              product.variants![item['variant']] ?? 0;
        } else {
          price =
              product.price ?? 0;
        }
        total +=
            price * item['qty'];
      }
    }
    return total;
  }
  // ==================================================
  // حساب أجرة التوصيل
  // ==================================================
  double _calculateDeliveryFee(double km) {
  return 1.0 + (km * 0.25);
}
  // ==================================================
  // المجموع النهائي
  // ==================================================
  double _calculateFinalTotal() {
    return _calculateSubtotal()
        +
        _deliveryFee;
  }
  // ==================================================
  // حساب المسافة
  // ==================================================
  double _calculateDistance(
      double lat,
      double lng) {
    double meters =
    Geolocator.distanceBetween(
      _marketLat,
      _marketLng,
      lat,
      lng,
    );
    return meters / 1000;
  }
  // ==================================================
  // نافذة شراء بسعر محدد
  // ==================================================
  void _showFixedPriceDialog(Product product) {
    TextEditingController controller =
    TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title:
          Text(
              'شراء ${product.name} بسعر محدد'
          ),
          content:
          TextField(
            controller: controller,
            keyboardType:
            const TextInputType.numberWithOptions(
                decimal: true
            ),
            decoration:
            const InputDecoration(
              labelText:
              'القيمة بالدينار',
              hintText:
              'مثال: 2',
              border:
              OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context),
              child:
              const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                double? price =
                double.tryParse(
                    controller.text);
                if(price == null ||
                    price <= 0) {
                  return;
                }
                _addToCart(
                  product,
                  1,
                  null,
                  fixedPrice:
                  price,
                );
                Navigator.pop(context);
              },
              child:
              const Text(
                  'إضافة للسلة'
              ),
            )
          ],
        );
      },
    );
  }
    // ==================================================
  // صفحة إكمال الطلب + تحديد الموقع
  // ==================================================
  void _showCheckoutDialog(BuildContext ctx) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    double? latitude;
    double? longitude;
    double distanceKm = 0;
    bool loadingLocation = false;

    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> getLocation() async {
              setDialogState(() {
                loadingLocation = true;
              });
              try {
                LocationPermission permission = await Geolocator.checkPermission();
                if (permission == LocationPermission.denied) {
                  permission = await Geolocator.requestPermission();
                }
                if (permission == LocationPermission.always ||
                    permission == LocationPermission.whileInUse) {
                  Position position = await Geolocator.getCurrentPosition(
                    desiredAccuracy: LocationAccuracy.high,
                  );
                  latitude = position.latitude;
                  longitude = position.longitude;
                  distanceKm = _calculateDistance(
                    latitude!,
                    longitude!,
                  );
                  _deliveryFee = _calculateDeliveryFee(distanceKm);
                  setDialogState(() {});
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم تحديد الموقع ✓ المسافة ${distanceKm.toStringAsFixed(2)} كم',
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('خطأ في تحديد الموقع: $e'),
                  ),
                );
              }
              setDialogState(() {
                loadingLocation = false;
              });
            }

            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: const Text('إكمال بيانات التوصيل'),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'الاسم الكامل',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'أدخل الاسم';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'رقم الهاتف',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'أدخل رقم الهاتف';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed: loadingLocation ? null : getLocation,
                          icon: loadingLocation
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.location_on),
                          label: Text(
                            latitude == null
                                ? 'تحديد الموقع'
                                : 'تم تحديد الموقع ✓',
                          ),
                        ),
                        if (latitude != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              'المسافة: ${distanceKm.toStringAsFixed(2)} كم\n'
                              'أجرة التوصيل: ${_deliveryFee.toStringAsFixed(2)} د.أ',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('إلغاء'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }
                      if (latitude == null || longitude == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('حدد الموقع أولاً'),
                          ),
                        );
                        return;
                      }
                      
                      final orderData = {
                        "customer_name": nameController.text,
                        "phone_number": phoneController.text,
                        "subtotal": _calculateSubtotal(),
                        "delivery_fee": _deliveryFee,
                        "total_price": _calculateFinalTotal(),
                        "latitude": latitude,
                        "longitude": longitude,
                      };

                      try {
                        await _pbService.addOrder(orderData);

                        if (!context.mounted) return;
                        Navigator.pop(context); // إغلاق نافذة الحوار

                        await _sendOrderToWhatsApp(
                          nameController.text,
                          phoneController.text,
                          latitude!,
                          longitude!,
                        );

                        setState(() {
                          _cart.clear();
                        });
                      } catch (e) {
                        print("ORDER ERROR =====> $e");
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('خطأ إرسال الطلب: $e'),
                          ),
                        );
                      }
                    },
                    child: const Text('تأكيد الطلب'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
    // ==================================================
// إرسال الفاتورة على واتساب
 // 1. إرسال الفاتورة على واتساب
  Future<void> _sendOrderToWhatsApp(
      String customerName,
      String phone,
      double lat,
      double lng,
      ) async {
    const String adminNumber = "962785194470";
    StringBuffer message = StringBuffer();
    
    message.writeln("🛒 *طلب جديد من أسواق الشهم*");
    message.writeln("-------------------------");
    message.writeln("👤 الزبون: $customerName");
    message.writeln("📞 الهاتف: $phone");
    message.writeln("");
    
    _cart.forEach((key, item) {
      Product p = item['product'];
      message.writeln("🔹 ${p.name}");
      if(item['isFixedPrice'] == true) {
        message.writeln("طريقة الشراء: سعر محدد");
        message.writeln("السعر: ${item['fixedPrice'].toStringAsFixed(2)} د.أ");
      } else {
        double qty = item['qty'];
        double price = 0;
        if(item['variant'] != null && p.variants != null) {
          price = p.variants![item['variant']] ?? 0;
        } else {
          price = p.price ?? 0;
        }
        message.writeln("الكمية: ${qty.toInt()} ${p.unit}");
        message.writeln("السعر: ${(price * qty).toStringAsFixed(2)} د.أ");
      }
      message.writeln("");
    });
    
    message.writeln("-------------------------");
    message.writeln("💵 مجموع المنتجات: ${_calculateSubtotal().toStringAsFixed(2)} د.أ");
    message.writeln("🚚 التوصيل: ${_deliveryFee.toStringAsFixed(2)} د.أ");
    message.writeln("💰 المجموع النهائي: ${_calculateFinalTotal().toStringAsFixed(2)} د.أ");
    message.writeln("");
    message.writeln("📍 موقع الزبون:");
    message.writeln("https://www.google.com/maps/search/?api=1&query=$lat,$lng");

    final String urlString = "https://wa.me/$adminNumber?text=${Uri.encodeComponent(message.toString())}";
    final Uri url = Uri.parse(urlString);

    try {
      bool launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await launchUrl(
          url,
          mode: LaunchMode.platformDefault,
        );
      }
    } catch (e) {
      await launchUrl(
        url,
        mode: LaunchMode.externalNonBrowserApplication,
      );
    }
  }

  // 2. إرسال الطلب وإظهار نافذة التأكيد (تعرّف مرة واحدة فقط)
  Future<void> _sendOrderAndShowTracking(
      String customerName,
      String phone,
      double lat,
      double lng,
  ) async {
    await _sendOrderToWhatsApp(customerName, phone, lat, lng);

    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تم إرسال الطلب'),
          content: const Text('تم إرسال الفاتورة للمحل مع موقعك، وسيتم تجهيز طلبك.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('حسناً'),
            ),
          ],
        );
      },
    );
  }
  // ==================================================
  // بناء الصفحة
  // ==================================================
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
      TextDirection.rtl,
      child: Scaffold(
        appBar:
        AppBar(
          title:
          const Text(
              'أسواق الشهم - للطلب  '
          ),
          backgroundColor:
          Colors.green[700],
          actions: [
            Stack(
              children: [
                IconButton(
                  icon:
                  const Icon(
                      Icons.shopping_cart
                  ),
                  onPressed: () =>
                      _openCart(context),
                ),
                if(_cart.isNotEmpty)
                  Positioned(
                    right:5,
                    top:5,
                    child:
                    CircleAvatar(
                      radius:9,
                      backgroundColor:
                      Colors.red,
                      child:
                      Text(
                        _cart.length.toString(),
                        style:
                        const TextStyle(
                          color:
                          Colors.white,
                          fontSize:
                          11,
                        ),
                      ),
                    ),
                  )
              ],
            )
          ],
        ),
body: Stack(
  children: [
    // الخلفية الثابتة
    Positioned.fill(
      child: Image.asset(
        'assets/ph1.jpeg',
        fit: BoxFit.cover,
      ),
    ),
    // طبقة شفافة حتى تبقى الكتابة واضحة
    Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.30),
      ),
    ),
        FutureBuilder<List<Product>>(
          future:
         _productsFuture,
          builder: (context, snapshot) {
            if(snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                  child:
                  CircularProgressIndicator()
              );
            }
            if(!snapshot.hasData ||
                snapshot.data!.isEmpty) {
              return const Center(
                  child:
                  Text(
                      'لا توجد منتجات'
                  )
              );
            }
            List<Product> products =
            snapshot.data!;
            // فلترة العروض الخاصة
          // فلترة المنتجات
          if (_selectedCategory == '🔥 العروض الخاصة') {
             // إظهار العروض فقط
            products = products.where((p) => p.isOffer).toList();
                 } else if (_selectedCategory == 'الكل') {
             // في "الكل" لا تظهر العروض الخاصة
               products = products.where((p) => !p.isOffer).toList();
           } else {
           // في أي مجموعة لا تظهر المنتجات التي عليها عرض
          products = products.where((p) =>
         p.category == _selectedCategory &&
          !p.isOffer
           ).toList();
}
            return Column(
              children: [
                SizedBox(
                  height:60,
                  child:
                  ListView(
                    scrollDirection:
                    Axis.horizontal,
                    children: [
                      _buildCategoryFilter(
                          'الكل'
                      ),
                      // العروض الخاصة
                      _buildCategoryFilter(
                          '🔥 العروض الخاصة'
                      ),
                      _buildCategoryFilter(
                          'خضار'
                      ),
                       _buildCategoryFilter(
                          'فواكه' 
                      ),
                      _buildCategoryFilter(
                          'عصائر طبيعية'
                      ),
                      _buildCategoryFilter(
                          'لحوم ودواجن'
                      ),
                      _buildCategoryFilter(
                          'مخللات'
                      ),
                      _buildCategoryFilter(
                          'المنتجات البلدية'
                      ),
                    ],
                  ),
                ),
                                Expanded(
                  child:
                  ListView.builder(
                    itemCount:
                    products.length,
                    itemBuilder:
                        (context,index) {
                      Product product =
                      products[index];
                      double qty = 1;
                      return StatefulBuilder(
                        builder:
                            (context,setCardState) {
                          return Card(
                            margin:
                            const EdgeInsets.all(8),
                            child:
                            Padding(
                              padding:
                              const EdgeInsets.all(10),
                              child:
                              Row(
                                children: [
                                  Image.network(
                                    product.imageUrl,
                                    width:70,
                                    height:70,
                                    fit:
                                    BoxFit.cover,
                                  ),
                                  const SizedBox(
                                      width:10
                                  ),
                                  Expanded(
                                    child:
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              product.name,
                                              style:
                                              const TextStyle(
                                                fontWeight:
                                                FontWeight.bold,
                                                fontSize:
                                                16,
                                              ),
                                            ),
                                            if(product.isOffer)
                                              Container(
                                                margin:
                                                const EdgeInsets.only(
                                                    right:8
                                                ),
                                                padding:
                                                const EdgeInsets.symmetric(
                                                  horizontal:6,
                                                  vertical:2,
                                                ),
                                                decoration:
                                                BoxDecoration(
                                                  color:
                                                  Colors.orange,
                                                  borderRadius:
                                                  BorderRadius.circular(5),
                                                ),
                                                child:
                                                const Text(
                                                  'عرض خاص',
                                                  style:
                                                  TextStyle(
                                                    color:
                                                    Colors.white,
                                                    fontSize:
                                                    11,
                                                    fontWeight:
                                                    FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
if (product.variants != null &&
    product.variants!.isNotEmpty)
  DropdownButton<String>(
    hint: const Text("اختر الصنف"),
    value: _selectedVariants[product.id],
    items: product.variants!.entries.map((entry) {
      return DropdownMenuItem<String>(
        value: entry.key,
        child: Text(
          "${entry.key} - ${entry.value} د.أ",
        ),
      );
    }).toList(),
    onChanged: (value) {
      setState(() {
        _selectedVariants[product.id] = value;
      });
    },
  )
else
  Text(
    '${product.price} د.أ / ${product.unit}',
    style: TextStyle(
      color: Colors.green[700],
    ),
  ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Row(
                                        children: [
                                          IconButton(
                                            icon:
                                            const Icon(
                                                Icons.remove
                                            ),
                                            onPressed: () {
                                              if(qty>1) {
                                                setCardState((){
                                                  qty--;
                                                });
                                              }
                                            },
                                          ),
                                          Text(
                                              qty.toInt().toString()
                                          ),
                                          IconButton(
                                            icon:
                                            const Icon(
                                                Icons.add
                                            ),
                                            onPressed: () {
                                              setCardState((){
                                                qty++;
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                      ElevatedButton(
onPressed: () {
  String? selectedVariant =
      _selectedVariants[product.id];
  if(product.variants != null &&
      product.variants!.isNotEmpty &&
      selectedVariant == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content:
        Text("اختر الصنف أولاً"),
      ),
    );
    return;
  }
  _addToCart(
    product,
    qty,
    selectedVariant,
  );
},
                                        child:
                                        const Text(
                                            'أضف للسلة'
                                        ),
                                      ),
                                      if (product.category == 'خضار' || product.category == 'فواكه')
                                        TextButton(
                                          onPressed: () {
                                            _showFixedPriceDialog(
                                                product
                                            );
                                          },
                                          child:
                                          const Text(
                                            'شراء بسعر محدد',
                                            style:
                                            TextStyle(
                                              color:
                                              Colors.green,
                                            ),
                                          ),
                                        )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                )
              ],
            );
          },
        ),
      ],
    ),
  ),
);
}
  // ==================================================
  // فلتر التصنيفات
  // ==================================================
  Widget _buildCategoryFilter(String category) {
    bool selected =
        _selectedCategory == category;
    return Padding(
      padding:
      const EdgeInsets.symmetric(
          horizontal:5
      ),
      child:
      ElevatedButton(
        style:
        ElevatedButton.styleFrom(
          backgroundColor:
          selected
              ?
          Colors.green[700]
              :
          Colors.grey[300],
          foregroundColor:
          selected
              ?
          Colors.white
              :
          Colors.black,
        ),
        onPressed: () {
          setState(() {
            _selectedCategory =
                category;
          });
        },
        child:
        Text(category),
      ),
    );
  } 
    // ==================================================
  // السلة
  // ==================================================
  void _openCart(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (context) {
        return Directionality(
          textDirection:
          TextDirection.rtl,
          child:
          SizedBox(
            height:
            MediaQuery.of(context)
                .size.height *
                0.75,
            child:
            Padding(
              padding:
              const EdgeInsets.all(15),
              child:
              Column(
                children: [
                  const Text(
                    '🛒 سلة مشتريات أسواق الشهم',
                    style:
                    TextStyle(
                      fontSize:18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  const Divider(),
                  Expanded(
                    child:
                    _cart.isEmpty
                        ?
                    const Center(
                        child:
                        Text(
                            'السلة فارغة'
                        )
                    )
                        :
                    ListView(
                      children:
                      _cart.entries.map((entry) {
                        String key =
                            entry.key;
                        Map<String,dynamic> item =
                            entry.value;
                        Product product =
                        item['product'];
                        return Card(
                          child:
                          ListTile(
                           title:
Text(
  item['variant'] != null
      ? "${product.name} (${item['variant']})"
      :
  product.name,
),
                            subtitle:
                            item['isFixedPrice'] == true
                                ?
                            Text(
                                'شراء بسعر محدد\n'
                                    '${item['fixedPrice'].toStringAsFixed(2)} د.أ'
                            )
                                :
                            Text(
                                'الكمية: ${item['qty'].toInt()}'
                            ),
                            trailing:
                            Row(
                              mainAxisSize:
                              MainAxisSize.min,
                              children: [
                                Text(
                                  item['isFixedPrice'] == true
                                      ?
                                  '${item['fixedPrice'].toStringAsFixed(2)} د.أ'
                                      :
                                  _getItemTotal(item)
                                      .toStringAsFixed(2)
                                      + ' د.أ',
                                  style:
                                  const TextStyle(
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon:
                                  const Icon(
                                    Icons.delete,
                                    color:
                                    Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _cart.remove(key);
                                    });
                                    Navigator.pop(context);
                                    _openCart(ctx);
                                  },
                                )
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                          'مجموع المنتجات'
                      ),
                      Text(
                          '${_calculateSubtotal().toStringAsFixed(2)} د.أ'
                      )
                    ],
                  ),
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                          'التوصيل'
                      ),
                      Text(
                          '${_deliveryFee.toStringAsFixed(2)} د.أ'
                      )
                    ],
                  ),
                  const Divider(),
                  Text(
                    'المجموع النهائي: '
                        '${_calculateFinalTotal().toStringAsFixed(2)} د.أ',
                    style:
                    TextStyle(
                      fontSize:18,
                      fontWeight:
                      FontWeight.bold,
                      color:
                      Colors.green[700],
                    ),
                  ),
                  const SizedBox(height:10),
                  ElevatedButton(
                    style:
                    ElevatedButton.styleFrom(
                      backgroundColor:
                      Colors.green[700],
                      minimumSize:
                      const Size(
                          double.infinity,
                          45
                      ),
                    ),
                    onPressed:
                    _cart.isEmpty
                        ?
                    null
                        :
                        () {
                      Navigator.pop(context);
                      _showCheckoutDialog(ctx);
                    },
                    child:
                    const Text(
                      'تأكيد الطلب',
                      style:
                      TextStyle(
                        color:
                        Colors.white,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  // ==================================================
  // حساب سعر العنصر
  // ==================================================
  double _getItemTotal(
      Map<String,dynamic> item) {
    Product product =
    item['product'];
    double price = 0;
    if(item['variant'] != null &&
        product.variants != null) {
      price =
          product.variants![item['variant']] ?? 0;
    } else {
      price =
          product.price ?? 0;
    }
    return price *
        item['qty'];
  }

}