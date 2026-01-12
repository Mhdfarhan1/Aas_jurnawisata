import 'dart:io'; // WAJIB ADA: Untuk akses File
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/trip_provider.dart';
import '../models/trip_model.dart';
import '../models/notification_model.dart'; 
import 'form_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<TripProvider>(context, listen: false).fetchTrips());
    
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await Provider.of<TripProvider>(context, listen: false).fetchTrips();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Data diperbarui"), duration: Duration(seconds: 1)),
    );
  }

  void _showNotifications(BuildContext context) {
    Provider.of<TripProvider>(context, listen: false).markNotificationsAsRead();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildNotificationSheet(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: Stack(
        children: [
          Container(
            height: 320,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF005BEA), Color(0xFF00C6FB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          Column(
            children: [
              _buildHeaderContent(),
              Expanded(
                child: Consumer<TripProvider>(
                  builder: (context, provider, child) {
                    final allTrips = provider.trips;
                    final trips = allTrips.where((trip) {
                      return trip.title.toLowerCase().contains(_searchQuery) ||
                             trip.location.toLowerCase().contains(_searchQuery);
                    }).toList();

                    int totalTrips = allTrips.length;
                    int uniqueLocs = allTrips.map((e) => e.location.toLowerCase()).toSet().length;

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          child: Row(
                            children: [
                              _buildStatCard("Total Jurnal", "$totalTrips", Icons.book, Colors.white, Colors.blue.shade800),
                              const SizedBox(width: 15),
                              _buildStatCard("Lokasi Unik", "$uniqueLocs", Icons.map, Colors.white, Colors.orange.shade800),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: _refreshData,
                            child: trips.isEmpty 
                              ? _buildEmptyState() 
                              : ListView.builder(
                                  padding: const EdgeInsets.only(top: 10, bottom: 90, left: 20, right: 20),
                                  itemCount: trips.length,
                                  itemBuilder: (context, index) {
                                    final trip = trips[index];
                                    return _buildModernTripCard(context, trip, provider);
                                  },
                                ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF005BEA).withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          backgroundColor: const Color(0xFF005BEA),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FormScreen()),
            );
          },
        ),
      ),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildStatCard(String label, String count, IconData icon, Color bgColor, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(count, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderContent() {
    return Padding(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Selamat Datang", style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
                  const SizedBox(height: 5),
                  const Text("Jurnal Perjalanan", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                ],
              ),
              GestureDetector(
                onTap: () => _showNotifications(context),
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(15)),
                      child: const Icon(Icons.notifications_none, color: Colors.white, size: 28),
                    ),
                    Consumer<TripProvider>(
                      builder: (context, provider, child) {
                        return provider.hasUnreadNotifications
                            ? Positioned(
                                right: 12, top: 10,
                                child: Container(
                                  width: 10, height: 10,
                                  decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                                ),
                              )
                            : const SizedBox();
                      },
                    )
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari kenangan...",
                hintStyle: TextStyle(color: Colors.grey.shade400),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF005BEA)),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSheet(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30))),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 15, bottom: 20),
            width: 50, height: 5,
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Notifikasi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Tutup", style: TextStyle(color: Color(0xFF005BEA))),
                )
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: Consumer<TripProvider>(
              builder: (context, provider, child) {
                final notifs = provider.notifications;
                if (notifs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined, size: 50, color: Colors.grey.shade300),
                        const SizedBox(height: 10),
                        const Text("Belum ada notifikasi", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: notifs.length,
                  itemBuilder: (context, index) => _buildNotificationItem(notifs[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notif) {
    bool isUnread = notif.isUnread == 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUnread ? const Color(0xFFF0F4FF) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: isUnread ? Border.all(color: Colors.blue.withOpacity(0.1)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.history_edu, color: Colors.blue, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notif.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isUnread ? Colors.black : Colors.grey.shade700)),
                const SizedBox(height: 5),
                Text(notif.message, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                const SizedBox(height: 5),
                Text(notif.time, style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- CARD DENGAN THUMBNAIL FOTO ---
  Widget _buildModernTripCard(BuildContext context, Trip trip, TripProvider provider) {
    String day = "01", month = "JAN";
    try {
      DateTime dt = DateTime.parse(trip.date);
      day = dt.day.toString().padLeft(2, '0');
      month = ["JAN", "FEB", "MAR", "APR", "MEI", "JUN", "JUL", "AGU", "SEP", "OKT", "NOV", "DES"][dt.month - 1];
    } catch (e) { day = "--"; }

    // Cek apakah ada foto
    bool hasImage = trip.imagePath != null && File(trip.imagePath!).existsSync();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailScreen(trip: trip)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. KOTAK KIRI (TANGGAL ATAU FOTO)
              Container(
                width: 70, height: 70, // Sedikit diperlebar
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4FF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF005BEA).withOpacity(0.1)),
                  // JIKA ADA FOTO -> JADI BACKGROUND
                  image: hasImage 
                    ? DecorationImage(
                        image: FileImage(File(trip.imagePath!)),
                        fit: BoxFit.cover,
                      ) 
                    : null,
                ),
                // JIKA TIDAK ADA FOTO -> TAMPILKAN TANGGAL
                child: hasImage 
                  ? null 
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(day, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF005BEA))),
                        Text(month, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                      ],
                    ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Animation pada Judul
                    Hero(
                      tag: 'title_${trip.id}',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          trip.title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)),
                          maxLines: 1, 
                          overflow: TextOverflow.ellipsis
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Baris Lokasi (dan Tanggal jika foto aktif)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on, size: 12, color: Colors.orange),
                          const SizedBox(width: 4),
                          Flexible(child: Text(trip.location, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          
                          // Jika ada foto di kiri, tanggal hilang. Munculkan tanggal kecil di sini
                          if (hasImage) ...[
                            const SizedBox(width: 8),
                            Text("• $day $month", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          ]
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(trip.description, style: TextStyle(color: Colors.grey.shade400, fontSize: 12, height: 1.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 8.0),
                child: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10))]),
              child: const Icon(Icons.travel_explore, size: 60, color: Color(0xFF005BEA)),
            ),
            const SizedBox(height: 24),
            const Text("Mulai Petualanganmu!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
            const SizedBox(height: 8),
            Text("Belum ada catatan perjalanan.\nTekan tombol + di bawah.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}