
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ZakatPerakScreen extends StatefulWidget {
  const ZakatPerakScreen({super.key});

  @override
  State<ZakatPerakScreen> createState() => _ZakatPerakScreenState();
}

class _ZakatPerakScreenState extends State<ZakatPerakScreen> {
  final TextEditingController beratController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();

  static const Color hijau = Color(0xFF1B8063);
  static const Color background = Color(0xFFF7F8F2);

  // Nisab perak
  static const double nisabPerak = 595;

  double? beratPerak;
  double? hargaPerGram;
  double? totalNilai;
  double? hasilZakat;

  bool memenuhiNisab = false;
  bool isLoading = false;

  List<Map<String, dynamic>> riwayat = [];

  @override
  void initState() {
    super.initState();
    ambilRiwayat();
  }

  @override
  void dispose() {
    beratController.dispose();
    hargaController.dispose();
    super.dispose();
  }

  // FORMAT RUPIAH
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

  // MENGHITUNG ZAKAT PERAK
  void hitungZakat() {
    final berat = double.tryParse(
      beratController.text.trim().replaceAll(',', '.'),
    );

    final harga = double.tryParse(
      hargaController.text.trim().replaceAll('.', '').replaceAll(',', ''),
    );

    if (berat == null ||
        harga == null ||
        berat <= 0 ||
        harga <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan berat dan harga perak yang valid!'),
        ),
      );
      return;
    }

    final nilai = berat * harga;
    final wajib = berat >= nisabPerak;

    setState(() {
      beratPerak = berat;
      hargaPerGram = harga;
      totalNilai = nilai;
      memenuhiNisab = wajib;
      hasilZakat = wajib ? nilai * 0.025 : 0;
    });
  }

  // SIMPAN RIWAYAT
  Future<void> simpanRiwayat() async {
    if (hasilZakat == null ||
        beratPerak == null ||
        hargaPerGram == null ||
        totalNilai == null) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final data = {
      'berat': beratPerak,
      'harga': hargaPerGram,
      'nilai': totalNilai,
      'zakat': hasilZakat,
      'nisab': memenuhiNisab,
      'tanggal': DateTime.now().toIso8601String(),
    };

    riwayat.insert(0, data);

    await prefs.setString(
      'riwayat_zakat_perak',
      jsonEncode(riwayat),
    );

    if (!mounted) return;

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Riwayat berhasil disimpan!'),
      ),
    );
  }

  // AMBIL RIWAYAT
  Future<void> ambilRiwayat() async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('riwayat_zakat_perak');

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

  // HAPUS RIWAYAT
  Future<void> hapusRiwayat(int index) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      riwayat.removeAt(index);
    });

    await prefs.setString(
      'riwayat_zakat_perak',
      jsonEncode(riwayat),
    );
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
            'Zakat Perak',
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
              'assets/images/zakat_perak.png',
              height: 150,
              fit: BoxFit.contain,

              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.monetization_on_rounded,
                  size: 100,
                  color: hijau,
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Hitung Zakat Perak',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF26352F),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Masukkan berat dan harga perak untuk '
            'menghitung estimasi zakat yang perlu dibayarkan.',
            style: TextStyle(
              color: Colors.grey,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          // BERAT PERAK
          const Text(
            'Berat Perak (gram)',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 9),

          TextField(
            controller: beratController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),

            decoration: InputDecoration(
              hintText: 'Contoh: 600',
              suffixText: 'gram',
              prefixIcon: const Icon(
                Icons.scale_outlined,
                color: hijau,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 18),

          // HARGA PERAK
          const Text(
            'Harga Perak per Gram',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 9),

          TextField(
            controller: hargaController,
            keyboardType: TextInputType.number,

            decoration: InputDecoration(
              hintText: 'Contoh: 20000',
              prefixText: 'Rp ',
              prefixIcon: const Icon(
                Icons.payments_outlined,
                color: hijau,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 18),

          // INFORMASI NISAB
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),

            decoration: BoxDecoration(
              color: const Color(0xFFE8F3ED),
              borderRadius: BorderRadius.circular(14),
            ),

            child: const Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: hijau,
                ),

                SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Nisab perak: 595 gram. '
                    'Kalkulator ini menggunakan patokan tersebut.',
                    style: TextStyle(
                      fontSize: 12,
                      color: hijau,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // TOMBOL HITUNG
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
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // HASIL PERHITUNGAN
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
                    'Hasil Perhitungan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    'Total Nilai Perak',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    formatRupiah(totalNilai!),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Divider(height: 25),

                  Text(
                    memenuhiNisab
                        ? 'Memenuhi Nisab'
                        : 'Belum Memenuhi Nisab',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: memenuhiNisab
                          ? hijau
                          : Colors.orange.shade800,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Estimasi Zakat Perak (2,5%)',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    formatRupiah(hasilZakat!),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: hijau,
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
              'Catatan: Perhitungan ini merupakan estimasi '
              'dengan asumsi haul telah terpenuhi. '
              'Ketentuan zakat dapat bergantung pada '
              'pedoman lembaga zakat yang digunakan.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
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
                Icons.monetization_on_rounded,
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
              'Berat: ${item['berat']} gram\n'
              'Nilai: ${formatRupiah((item['nilai'] as num).toDouble())}\n'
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
