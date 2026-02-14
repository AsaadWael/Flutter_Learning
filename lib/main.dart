import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadAppState();
  runApp(const MiniKatalogApp());
}

class MiniKatalogApp extends StatelessWidget {
  const MiniKatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Katalog',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Avenir',
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF1E3A8A),
          onPrimary: Colors.white,
          secondary: Color(0xFF0EA5E9),
          onSecondary: Colors.white,
          error: Color(0xFFDC2626),
          onError: Colors.white,
          background: Color(0xFFF6F7FB),
          onBackground: Color(0xFF0F172A),
          surface: Colors.white,
          onSurface: Color(0xFF0F172A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF0F172A),
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
          iconTheme: IconThemeData(color: Color(0xFF0F172A)),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(fontSize: 16, height: 1.4),
          bodyMedium: TextStyle(fontSize: 14, height: 1.4),
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E3A8A),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const UrunListesiEkrani(),
        '/favoriler': (context) => const FavorilerEkrani(),
        '/sepet': (context) => const SepetEkrani(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/detay') {
          final urun = settings.arguments as Urun;
          return MaterialPageRoute(
            builder: (_) => UrunDetayEkrani(urun: urun),
          );
        }
        return null;
      },
    );
  }
}

class Urun {
  final String id;
  final String ad;
  final String aciklama;
  final double fiyat;
  final String resimUrl;
  bool favoriMi;

  Urun({
    required this.id,
    required this.ad,
    required this.aciklama,
    required this.fiyat,
    required this.resimUrl,
    this.favoriMi = false,
  });
}

class SepetItem {
  final Urun urun;
  int adet;

  SepetItem({required this.urun, this.adet = 1});
}

final List<Urun> urunler = [
  Urun(
    id: '1',
    ad: 'Akilli Saat Pro',
    aciklama: 'Nabiz olcer, adim sayar ve 3 gun pil omru sunar.',
    fiyat: 2500.0,
    resimUrl: 'assets/images/saat.png',
  ),
  Urun(
    id: '2',
    ad: 'Kablosuz Kulaklik',
    aciklama: 'Gurultu engelleme ozellikli, yuksek bass kalitesi.',
    fiyat: 1200.0,
    resimUrl: 'assets/images/kulaklik.png',
  ),
  Urun(
    id: '3',
    ad: 'Laptop Cantasi',
    aciklama: 'Su gecirmez, 15.6 inc uyumlu sik sirt cantasi.',
    fiyat: 450.0,
    resimUrl: 'assets/images/canta.png',
  ),
  Urun(
    id: '4',
    ad: 'Oyun Klavyesi',
    aciklama: 'RGB aydinlatmali mekanik oyuncu klavyesi.',
    fiyat: 850.0,
    resimUrl: 'assets/images/klavye.png',
  ),
  Urun(
    id: '5',
    ad: 'Spor Ayakkabi',
    aciklama: 'Kosu ve yuruyus icin ortopedik tabanli ayakkabi.',
    fiyat: 1800.0,
    resimUrl: 'assets/images/ayakkabi.png',
  ),
  Urun(
    id: '6',
    ad: 'Gunes Gozlugu',
    aciklama: 'UV400 korumali polarize gunes gozlukleri.',
    fiyat: 600.0,
    resimUrl: 'assets/images/gozluk.png',
  ),
];

final List<SepetItem> sepet = [];

const String _kFavKey = 'favorite_ids';
const String _kCartKey = 'cart_map';

Future<void> loadAppState() async {
  final prefs = await SharedPreferences.getInstance();
  final favIds = prefs.getStringList(_kFavKey) ?? <String>[];
  for (final urun in urunler) {
    urun.favoriMi = favIds.contains(urun.id);
  }

  final cartJson = prefs.getString(_kCartKey);
  sepet.clear();
  if (cartJson != null && cartJson.isNotEmpty) {
    final Map<String, dynamic> cartMap = jsonDecode(cartJson);
    for (final entry in cartMap.entries) {
      final urun = urunler.firstWhere(
        (u) => u.id == entry.key,
        orElse: () => urunler.first,
      );
      if (urun.id == entry.key) {
        sepet.add(SepetItem(urun: urun, adet: entry.value as int));
      }
    }
  }
}

Future<void> saveFavorites() async {
  final prefs = await SharedPreferences.getInstance();
  final favIds = urunler.where((u) => u.favoriMi).map((u) => u.id).toList();
  await prefs.setStringList(_kFavKey, favIds);
}

Future<void> saveCart() async {
  final prefs = await SharedPreferences.getInstance();
  final map = <String, int>{
    for (final item in sepet) item.urun.id: item.adet,
  };
  await prefs.setString(_kCartKey, jsonEncode(map));
}

class UrunListesiEkrani extends StatefulWidget {
  const UrunListesiEkrani({super.key});

  @override
  State<UrunListesiEkrani> createState() => _UrunListesiEkraniState();
}

class _UrunListesiEkraniState extends State<UrunListesiEkrani> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Katalog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              Navigator.pushNamed(context, '/favoriler')
                  .then((_) => setState(() {}));
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.pushNamed(context, '/sepet')
                  .then((_) => setState(() {}));
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Yeni Urunler', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Senin icin secildi',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: const Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: urunler.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (ctx, index) {
                  final urun = urunler[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/detay',
                        arguments: urun,
                      ).then((_) => setState(() {}));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(18),
                                  ),
                                  child: Image.asset(
                                    urun.resimUrl,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                ),
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withOpacity(0.25),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.9),
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: Icon(
                                        urun.favoriMi
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: urun.favoriMi
                                            ? const Color(0xFFDC2626)
                                            : const Color(0xFF64748B),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          urun.favoriMi = !urun.favoriMi;
                                        });
                                        saveFavorites();
                                        ScaffoldMessenger.of(context)
                                            .hideCurrentSnackBar();
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              urun.favoriMi
                                                  ? 'Favorilere eklendi'
                                                  : 'Favorilerden cikarildi',
                                            ),
                                            duration:
                                                const Duration(seconds: 1),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 10,
                                  left: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${urun.fiyat} TL',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E3A8A),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  urun.ad,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  urun.aciklama,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FavorilerEkrani extends StatefulWidget {
  const FavorilerEkrani({super.key});

  @override
  State<FavorilerEkrani> createState() => _FavorilerEkraniState();
}

class _FavorilerEkraniState extends State<FavorilerEkrani> {
  @override
  Widget build(BuildContext context) {
    final favoriUrunler = urunler.where((u) => u.favoriMi).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorilerim')),
      body: favoriUrunler.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: Color(0xFFEFF4FF),
                      child: Icon(
                        Icons.favorite_border,
                        size: 40,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Henuz favorin yok',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Begendigin urunleri kalp ikonuyla kaydet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              itemCount: favoriUrunler.length,
              itemBuilder: (context, index) {
                final urun = favoriUrunler[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          urun.resimUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        urun.ad,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('${urun.fiyat} TL'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Color(0xFFDC2626)),
                        onPressed: () {
                          setState(() {
                            urun.favoriMi = false;
                          });
                          saveFavorites();
                        },
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/detay',
                          arguments: urun,
                        ).then((_) => setState(() {}));
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class UrunDetayEkrani extends StatefulWidget {
  final Urun urun;

  const UrunDetayEkrani({super.key, required this.urun});

  @override
  State<UrunDetayEkrani> createState() => _UrunDetayEkraniState();
}

class _UrunDetayEkraniState extends State<UrunDetayEkrani> {
  void _sepeteEkle() {
    final existingIndex =
        sepet.indexWhere((item) => item.urun.id == widget.urun.id);
    if (existingIndex >= 0) {
      setState(() {
        sepet[existingIndex].adet += 1;
      });
      saveCart();
    } else {
      setState(() {
        sepet.add(SepetItem(urun: widget.urun));
      });
      saveCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.urun.ad),
        actions: [
          IconButton(
            icon: Icon(
              widget.urun.favoriMi ? Icons.favorite : Icons.favorite_border,
              color: widget.urun.favoriMi ? Colors.red : Colors.grey,
            ),
            onPressed: () {
              setState(() {
                widget.urun.favoriMi = !widget.urun.favoriMi;
              });
              saveFavorites();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 320,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 18,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    widget.urun.resimUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.urun.ad,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${widget.urun.fiyat} TL',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Urun Aciklamasi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                widget.urun.aciklama,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _sepeteEkle();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${widget.urun.ad} sepete eklendi!'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Sepete Ekle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SepetEkrani extends StatefulWidget {
  const SepetEkrani({super.key});

  @override
  State<SepetEkrani> createState() => _SepetEkraniState();
}

class _SepetEkraniState extends State<SepetEkrani> {
  double _toplamTutar() {
    double toplam = 0;
    for (final item in sepet) {
      toplam += item.urun.fiyat * item.adet;
    }
    return toplam;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sepetim')),
      body: sepet.isEmpty
          ? const Center(
              child: Text(
                'Sepetiniz su an bos!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: sepet.length,
                    itemBuilder: (context, index) {
                      final item = sepet[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                item.urun.resimUrl,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              item.urun.ad,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle:
                                Text('${item.urun.fiyat} TL x ${item.adet}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () {
                                    setState(() {
                                      if (item.adet > 1) {
                                        item.adet -= 1;
                                      } else {
                                        sepet.removeAt(index);
                                      }
                                    });
                                    saveCart();
                                  },
                                ),
                                Text('${item.adet}'),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () {
                                    setState(() {
                                      item.adet += 1;
                                    });
                                    saveCart();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5FF),
                    border: Border(
                      top: BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Toplam',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_toplamTutar()} TL',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A),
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
