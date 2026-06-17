import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ParkTRApp());
}

class ParkTRApp extends StatelessWidget {
  const ParkTRApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ParkTR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1976D2),
              Color(0xFFF4F6F8),
            ],
          ),
        ),
        child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                  ),
                ],
              ),
              child: const Icon(
                Icons.local_parking,
                size: 70,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'ParkTR',
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Akıllı Otopark Rehberi',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 30),
           Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color:Colors.black12,
                  blurRadius: 15,
                ),
              ],
            ),
            child: Column(
              children: [
              TextField(
              controller: loginEmailController,
              decoration: const InputDecoration(
                labelText: 'E-posta',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: loginPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Şifre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                try {
                  await FirebaseAuth.instance.signInWithEmailAndPassword(
                    email: loginEmailController.text.trim(),
                    password: loginPasswordController.text.trim(),
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Giriş hatası: $e')));
                }
              },
              child: const Text('Giriş Yap'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RegisterScreen(),
                  ),
                );
              },
              child: const Text('Hesabın yok mu? Kayıt Ol'),
           ),
          ],
        ),
        ),
          ],
        ),
      ),
    ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordAgainController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kayıt Ol')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_add, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            const Text(
              'Yeni Hesap Oluştur',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'E-posta',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Şifre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordAgainController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Şifre Tekrar',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (passwordController.text != passwordAgainController.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Şifreler eşleşmiyor')),
                  );
                  return;
                }

                try {
                  await FirebaseAuth.instance.createUserWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kayıt başarılı')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Hata: $e')));
                }
              },
              child: const Text('Kayıt Ol'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<Position> getCurrentLocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('Konum servisi kapalı');
  }
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    throw Exception('Konum izni kalıcı olarak reddedildi');
  }
  return await Geolocator.getCurrentPosition();
}

Future<List<Map<String, dynamic>>> fetchParkingsFromCSV() async {
  final rawData = await rootBundle.loadString('assets/ispark_parking.csv');

  final csvTable = const CsvToListConverter(
    fieldDelimiter: ',',
    eol: '\n',
  ).convert(rawData);
  print(csvTable[1]);

  final parkings = <Map<String, dynamic>>[];

  for (int i = 1; i < csvTable.length; i++) {
    final row = csvTable[i];

    if (row.length < 9) {
      continue;
    }

    parkings.add({
      'name': '${row[1]} Otoparkı',
      'address': row[0].toString(),
      'type': row[3].toString(),
      'capacity': int.tryParse(row[4].toString()) ?? 0,
      'workingTime': row[5].toString(),
      'county': row[6].toString(),
      'longitude': double.tryParse(row[7].toString()) ?? 0,
      'latitude': double.tryParse(row[8].toString()) ?? 0,
      'occupied': 0,
      'price': 0,
      'source': 'İSPARK',
    });
  }

  return parkings;
}
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Map<String, dynamic>>> parkingFuture;
  String searchText = '';
  Set<String> favoriteParkings = {};
  int selectedIndex = 0;
 @override
void initState() {
  super.initState();
  parkingFuture = fetchParkingsFromCSV();
  loadFavorites();
}
  Future<void> loadFavorites() async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) return;

  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();

  final data = doc.data();

  if (data != null && data['favorites'] != null) {
    setState(() {
      favoriteParkings = Set<String>.from(data['favorites']);
    });
  }
}

Future<void> saveFavorites() async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) return;

  await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .set({
    'favorites': favoriteParkings.toList(),
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
     onTap: (index) {
      setState(() {
selectedIndex = index;
      });
      if (index == 1) {
        parkingFuture.then((parkings) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: ( context ) => MapScreen(
                parkings: parkings,
              ),
            ),
          );
        });
      }
     },
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
           BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Harita',
           ),
            BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favoriler',
            ),
             BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
             ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: parkingFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
  return Center(
    child: Text('Hata: ${snapshot.error}'),
  );
}

if (!snapshot.hasData) {
  return const Center(child: CircularProgressIndicator());
}
          final parkingLots = snapshot.data!;
          final filteredParkings = parkingLots.where((parking) {
  final matchesSearch = parking['name']
      .toString()
      .toLowerCase()
      .contains(searchText);
      final isFavorite = favoriteParkings.contains(parking['name']);
      if(selectedIndex == 2) {
        return matchesSearch && isFavorite;
      }
      return matchesSearch;
}).toList();
         if (selectedIndex == 3) {
  final user = FirebaseAuth.instance.currentUser;

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.person,
            size: 80,
            color: Colors.blue,
          ),
          const SizedBox(height: 20),
          const Text(
            'Profil',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user?.email ?? 'Kullanıcı bulunamadı',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Çıkış Yap'),
            ),
          ),
        ],
      ),
    ),
  );
}
          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1565C0),
                      Color(0xFF42A5F5),
                    ],                  
                    ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Text(
      '👋 Hoş Geldin',
      style: TextStyle(
        color: Colors.white70,
        fontSize: 16,
      ),
    ),
    const SizedBox(height: 12),
    const Text(
      'ParkTR',
      style: TextStyle(
        color: Colors.white,
        fontSize: 34,
        fontWeight: FontWeight.bold,
      ),
    ),
    const SizedBox(height: 8),
    const Text(
      'Akıllı Otopark Rehberi',
      style: TextStyle(
        color: Colors.white70,
        fontSize: 16,
      ),
    ),
    const SizedBox(height: 14),
    Text(
      '📍Yakınında ${parkingLots.length} Otopark Bulundu',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ],
),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
searchText = value.toLowerCase();
                  });
                  },
                  decoration: InputDecoration(
                    hintText: 'Otopark Ara...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border:OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
                    Expanded(
  child: ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: filteredParkings.length,
    itemBuilder: (context, index) {
      final parking = filteredParkings[index];

return GestureDetector(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ParkingDetailScreen(parking: parking),
      ),
    );
  },
  child: Container(
    margin: const EdgeInsets.only(bottom: 18),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 14,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.local_parking,
                color: Colors.blue,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
  child: Text(
    parking['name'],
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  ),
),

IconButton(
  onPressed: () async {
  setState(() {
    if (favoriteParkings.contains(parking['name'])) {
      favoriteParkings.remove(parking['name']);
    } else {
      favoriteParkings.add(parking['name']);
    }
  });

  await saveFavorites();
},
  icon: Icon(
    favoriteParkings.contains(parking['name'])
        ? Icons.favorite
        : Icons.favorite_border,
    color: Colors.red,
  ),
),
          ],
        ),

        const SizedBox(height: 14),

        Text(
          '📍 ${parking['address']}',
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),

        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${parking['capacity']} Araç',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            InkWell(
              onTap: () async {
                final latitude = parking['latitude'];
                final longitude = parking['longitude'];

                final url = Uri.parse(
                  'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
                );

                await launchUrl(
                  url,
                  mode: LaunchMode.externalApplication,
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.directions,
                      color: Colors.blue,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Yol Tarifi',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class MapScreen extends StatelessWidget {
  final List<Map<String, dynamic>> parkings;

  const MapScreen({super.key, required this.parkings});

  @override
  Widget build(BuildContext context) {
    final firstParking = parkings.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Haritada Göster')),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(
            firstParking['latitude'],
            firstParking['longitude'],
          ),
          initialZoom: 14,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          ),
          MarkerLayer(
            markers: parkings.map((parking) {
              return Marker(
                point: LatLng(parking['latitude'], parking['longitude']),
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.local_parking,
                  color: Colors.blue,
                  size: 36,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class ParkingDetailScreen extends StatelessWidget {
  final Map<String, dynamic> parking;

  const ParkingDetailScreen({
    super.key,
    required this.parking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Otopark Detayı'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF42A5F5),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.local_parking,
                    color: Colors.white,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    parking['name'] ?? 'Otopark',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
  

            const SizedBox(height: 24),

            _infoCard(
              icon: Icons.location_on,
              title: 'Adres',
              value: parking['address'] ?? '-',
            ),
            const SizedBox(height: 24),

SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    onPressed: () async {
      final latitude = parking['latitude'];
      final longitude = parking['longitude'];

      final url = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
      );

      await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
    },
    icon: const Icon(Icons.directions),
    label: const Text('Yol Tarifi Al'),
  ),
),

            const SizedBox(height: 12),

            _infoCard(
              icon: Icons.garage,
              title: 'Otopark Türü',
              value: parking['type'] ?? '-',
            ),

            const SizedBox(height: 12),

            _infoCard(
              icon: Icons.location_city,
              title: 'İlçe',
              value: parking['county'] ?? '-',
            ),

            const SizedBox(height: 12),

            _infoCard(
              icon: Icons.directions_car,
              title: 'Kapasite',
              value: '${parking['capacity']} Araç',
            ),

            const SizedBox(height: 12),

            _infoCard(
              icon: Icons.access_time,
              title: 'Çalışma Saatleri',
              value: parking['workingTime'] ?? '-',
            ),

            const SizedBox(height: 12),

            _infoCard(
              icon: Icons.storage,
              title: 'Veri Kaynağı',
              value: parking['source'] ?? '-',
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.blue,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}