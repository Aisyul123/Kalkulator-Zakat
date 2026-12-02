
import 'package:flutter/material.dart';

import 'package:kalkulator_zakat/screen/kalkulator_penghasilan_screen.dart';
import 'package:kalkulator_zakat/screen/zakat_emas_screen.dart';
import 'package:kalkulator_zakat/screen/zakat_perak_screen.dart';

class KalkulatorZakatScreen extends StatelessWidget {
  const KalkulatorZakatScreen({super.key});

  static const Color hijau = Color(0xFF1B8063);
  static const Color background = Color(0xFFF7F8F2);

  void bukaHalaman(BuildContext context, Widget halaman) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => halaman,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Kalkulator Zakat',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: hijau,
                  borderRadius: BorderRadius.circular(22),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(
                      Icons.mosque_rounded,
                      color: Colors.white,
                      size: 42,
                    ),

                    SizedBox(height: 16),

                    Text(
                      'Hitung Zakatmu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Pilih jenis zakat yang ingin kamu hitung '
                      'dengan mudah dan praktis.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Pilih Jenis Zakat',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF26352F),
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Silakan pilih salah satu kategori di bawah ini.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 18),

              // ZAKAT PENGHASILAN
              ZakatCard(
                title: 'Zakat Penghasilan',
                description: 'Hitung zakat dari penghasilan bulanan.',
                image: 'assets/images/icon_zakat_penghasilan.png',
                icon: Icons.account_balance_wallet_rounded,
                onTap: () {
                  bukaHalaman(
                    context,
                    const KalkulatorPenghasilanScreen(),
                  );
                },
              ),

              const SizedBox(height: 14),

              // ZAKAT EMAS
              ZakatCard(
                title: 'Zakat Emas',
                description: 'Hitung zakat berdasarkan berat emas.',
                image: 'assets/images/zakat_emas.png',
                icon: Icons.diamond_rounded,
                onTap: () {
                  bukaHalaman(
                    context,
                    const ZakatEmasScreen(),
                  );
                },
              ),

              const SizedBox(height: 14),

              // ZAKAT PERAK
              ZakatCard(
                title: 'Zakat Perak',
                description: 'Hitung zakat berdasarkan berat perak.',
                image: 'assets/images/zakat_perak.png',
                icon: Icons.monetization_on_rounded,
                onTap: () {
                  bukaHalaman(
                    context,
                    const ZakatPerakScreen(),
                  );
                },
              ),

              const SizedBox(height: 25),

              Center(
                child: Text(
                  'Kalkulator Zakat • Mudah dan Praktis',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// WIDGET CARD ZAKAT
class ZakatCard extends StatelessWidget {
  final String title;
  final String description;
  final String image;
  final IconData icon;
  final VoidCallback onTap;

  const ZakatCard({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),

        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE7EDE8),
            ),
          ),

          child: Row(
            children: [
              // GAMBAR
              ClipRRect(
                borderRadius: BorderRadius.circular(13),

                child: Image.asset(
                  image,
                  width: 85,
                  height: 85,
                  fit: BoxFit.cover,

                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 85,
                      height: 85,
                      color: const Color(0xFFE8F3ED),
                      child: Icon(
                        icon,
                        size: 38,
                        color: const Color(0xFF1B8063),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 15),

              // INFORMASI
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF26352F),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18,
                color: Color(0xFF1B8063),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
