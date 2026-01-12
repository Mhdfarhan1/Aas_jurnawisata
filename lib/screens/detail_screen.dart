import 'dart:io'; // WAJIB ADA: Untuk membaca file foto dari HP
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trip_model.dart';
import '../providers/trip_provider.dart';
import 'form_screen.dart';

class DetailScreen extends StatelessWidget {
  final Trip trip;
  const DetailScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    // Parsing Tanggal agar tampil cantik
    String day = "01", month = "Jan", year = "2024";
    try {
      DateTime dt = DateTime.parse(trip.date);
      day = dt.day.toString();
      month = _getMonthName(dt.month);
      year = dt.year.toString();
    } catch (e) {}

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD), // Background abu-abu muda
      body: Stack(
        children: [
          // 1. HEADER IMAGE BACKGROUND (Parallax Effect)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 350,
            // LOGIKA: Cek apakah ada foto? Jika ya tampilkan foto, jika tidak tampilkan gradasi
            child: trip.imagePath != null && File(trip.imagePath!).existsSync()
                ? Image.file(
                    File(trip.imagePath!),
                    fit: BoxFit.cover,
                  )
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF005BEA), Color(0xFF00C6FB)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Pattern Hiasan (Lingkaran Transparan)
                        Positioned(top: -50, right: -50, child: _buildCircle(200)),
                        Positioned(bottom: 50, left: -50, child: _buildCircle(150)),
                        
                        // Ikon Besar di Tengah (Hanya muncul jika tidak ada foto)
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.travel_explore, size: 80, color: Colors.white24),
                              const SizedBox(height: 10),
                              Text(
                                "Travel Memory",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 16,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.bold
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          // 2. TOMBOL BACK & EDIT (Floating di atas)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildGlassButton(
                  icon: Icons.arrow_back_ios_new,
                  onTap: () => Navigator.pop(context),
                ),
                _buildGlassButton(
                  icon: Icons.edit,
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => FormScreen(trip: trip)),
                    );
                  },
                ),
              ],
            ),
          ),

          // 3. KONTEN UTAMA (Draggable Scroll Sheet Style)
          Positioned.fill(
            top: 280, // Mulai dari bawah header
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Garis Handle Kecil
                    Center(
                      child: Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // JUDUL BESAR (Hero Animation)
                    Hero(
                      tag: 'title_${trip.id}',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          trip.title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2D3142),
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // INFO GRID (Lokasi & Tanggal)
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            icon: Icons.location_on,
                            color: Colors.orange,
                            title: "Lokasi",
                            value: trip.location,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildInfoCard(
                            icon: Icons.calendar_today,
                            color: Colors.blue,
                            title: "Tanggal",
                            value: "$day $month $year",
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),
                    const Divider(),
                    const SizedBox(height: 15),

                    // HEADER CERITA
                    const Text(
                      "Cerita Perjalanan",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ISI CERITA
                    Text(
                      trip.description,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.8,
                        color: Colors.grey.shade700,
                      ),
                      textAlign: TextAlign.justify,
                    ),

                    const SizedBox(height: 50),

                    // TOMBOL HAPUS (Minimalis)
                    Center(
                      child: TextButton.icon(
                        onPressed: () => _showDeleteDialog(context),
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        label: const Text(
                          "Hapus Jurnal Ini",
                          style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          backgroundColor: Colors.red.withOpacity(0.05),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPER ---

  // Lingkaran Hiasan Background
  Widget _buildCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
    );
  }

  // Tombol Glassmorphism (Transparan Blur)
  Widget _buildGlassButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3), // Sedikit gelap agar kontras dengan foto
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  // Kartu Info Kecil
  Widget _buildInfoCard({required IconData icon, required Color color, required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FD),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Jurnal?"),
        content: const Text("Kenangan ini akan dihapus permanen."),
        actions: [
          TextButton(child: const Text("Batal", style: TextStyle(color: Colors.grey)), onPressed: () => Navigator.pop(ctx)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
            onPressed: () {
              Provider.of<TripProvider>(context, listen: false).deleteTrip(trip.id!);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"];
    return months[month - 1];
  }
}