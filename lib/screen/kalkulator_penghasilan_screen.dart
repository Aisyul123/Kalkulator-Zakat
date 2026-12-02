
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KalkulatorPenghasilanScreen extends StatefulWidget {
  const KalkulatorPenghasilanScreen({super.key});

  @override
  State<KalkulatorPenghasilanScreen> createState() =>
      _KalkulatorPenghasilanScreenState();
}

class _KalkulatorPenghasilanScreenState
    extends State<KalkulatorPenghasilanScreen> {
  final TextEditingController penghasilanController =
      TextEditingController();

  static const Color hijau = Color(0xFF1B8063);
  static const Color background = Color(0xFFF7F8F2);

  double? hasilZakat;
  double? penghasilan;
  bool isLoading = false;

  List<Map<String, dynamic>> riwayat = [];

  @override
  void initState() {
    super.initState();
    ambilRiwayat();
  }

  @override
  void dispose() {
    penghasilanController.dispose();
    super.dispose();
  }

  // MENGHITUNG ZAKAT
  void hitungZakat() {
    final input = penghasilanController.text
        .trim()
        .replaceAll('.', '')
        .replaceAll(',', '');

    final nilai = double.tryParse(input);

    if (nilai == null || nilai <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan penghasilan yang valid!'),
        ),
      );
      return;
    }

    setState(() {
      penghasilan = nilai;
      hasilZakat = nilai * 0.025;
    });
  }

  // MENYIMPAN RIWAYAT
  Future<void> simpanRiwayat() async {
    if (hasilZakat == null || penghasilan == null) return;

    final prefs = await SharedPreferences.getInstance();

    final data = {
      'penghasilan': penghasilan,
      'zakat': hasilZakat,
      'tanggal': DateTime.now().toIso8601String(),
    };

    riwayat.insert(0, data);

    await prefs.setString(
      'riwayat_zakat_penghasilan',
      jsonEncode(riwayat),
    );

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perhitungan berhasil disimpan!'),
      ),
    );
  }

  // MENGAMBIL RIWAYAT
  Future<void> ambilRiwayat() async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final data =
          prefs.getString('riwayat_zakat_penghasilan');

      if (data != null) {
        final decoded = jsonDecode(data) as List;

        riwayat = decoded
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    } catch (e) {
      riwayat = [];
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // MENGHAPUS RIWAYAT
  Future<void> hapusRiwayat(int index) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      riwayat.removeAt(index);
    });

    await prefs.setString(
      'riwayat_zakat_penghasilan',
      jsonEncode(riwayat),
    );
  }

  String formatRupiah(double angka) {
    final nilai = angka.toStringAsFixed(0);
    final chars = nilai.split('').reversed.toList();

    final hasil = <String>[];

    for (int i = 0; i < chars.length; i++) {
      if (i > 0 && i % 3 == 0) {
        hasil.add('.');
      }
      hasil.add(chars[i]);
    }

    return 'Rp ${hasil.reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,

      child: Scaffold(
        backgroundColor: background,

        appBar: AppBar(
          backgroundColor: hijau,
          foregroundColor: Colors.white,
          elevation: 0,

          title: const Text(
            'Zakat Penghasilan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(
                icon: Icon(Icons.calculate_outlined),
                text: 'Kalkulator',
              ),
              Tab(
                icon: Icon(Icons.history),
                text: 'Riwayat',
              ),
            ],
          ),
        ),

        body: TabBarView(
          children: [
            halamanKalkulator(),
            halamanRiwayat(),
          ],
        ),
      ),
    );
  }

  // HALAMAN KALKULATOR
  Widget halamanKalkulator() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Image.asset(
              'assets/images/zakat_penghasilan.png',
              height: 150,
              fit: BoxFit.contain,

              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 100,
                  color: hijau,
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Hitung Zakat Penghasilan',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF26352F),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Masukkan jumlah penghasilan bulananmu '
            'untuk menghitung estimasi zakat.',
            style: TextStyle(
              color: Colors.grey,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Penghasilan Bulanan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: penghasilanController,
            keyboardType: TextInputType.number,

            decoration: InputDecoration(
              hintText: 'Contoh: 5000000',
              prefixIcon: const Icon(
                Icons.payments_outlined,
                color: hijau,
              ),
              prefixText: 'Rp ',
              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 52,

            child: ElevatedButton(
              onPressed: hitungZakat,

              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),

              child: const Text(
                'Hitung Zakat',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),

          if (hasilZakat != null) ...[
            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFDCE9DF),
                ),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimasi Zakat Penghasilan',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    formatRupiah(hasilZakat!),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: hijau,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Penghasilan: ${formatRupiah(penghasilan!)}',
                    style: const TextStyle(
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Persentase perhitungan: 2,5%',
                    style: TextStyle(
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,

                    child: OutlinedButton.icon(
                      onPressed: simpanRiwayat,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Simpan Riwayat'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: hijau,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'Catatan: Hasil ini merupakan estimasi '
              '2,5% dari penghasilan bulanan. Kewajiban '
              'zakat perlu mempertimbangkan nisab, haul '
              'sesuai ketentuan yang digunakan, dan '
              'panduan lembaga zakat terpercaya.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // HALAMAN RIWAYAT
  Widget halamanRiwayat() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: hijau,
        ),
      );
    }

    if (riwayat.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 75,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada riwayat perhitungan',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: riwayat.length,

      itemBuilder: (context, index) {
        final item = riwayat[index];

        final tanggal = DateTime.parse(item['tanggal']);

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(
              color: Color(0xFFE7EDE8),
            ),
          ),

          child: ListTile(
            contentPadding: const EdgeInsets.all(12),

            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE8F3ED),
              child: Icon(
                Icons.account_balance_wallet,
                color: hijau,
              ),
            ),

            title: Text(
              formatRupiah(
                (item['zakat'] as num).toDouble(),
              ),
              style: const TextStyle(
                color: hijau,
                fontWeight: FontWeight.bold,
              ),
            ),

            subtitle: Text(
              'Penghasilan: ${formatRupiah((item['penghasilan'] as num).toDouble())}\n'
              '${tanggal.day}/${tanggal.month}/${tanggal.year}',
            ),

            isThreeLine: true,

            trailing: IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              onPressed: () => hapusRiwayat(index),
            ),
          ),
        );
      },
    );
  }
}
