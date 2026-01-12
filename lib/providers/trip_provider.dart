import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Untuk format waktu notif
import '../database/db_helper.dart';
import '../models/trip_model.dart';
import '../models/notification_model.dart';

class TripProvider with ChangeNotifier {
  List<Trip> _trips = [];
  List<Trip> get trips => _trips;

  // List untuk Notifikasi
  List<NotificationModel> _notifications = [];
  List<NotificationModel> get notifications => _notifications;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Cek apakah ada notif yang belum dibaca (untuk titik merah)
  bool get hasUnreadNotifications => _notifications.any((n) => n.isUnread == 1);

  // --- LOAD DATA AWAL ---
  Future<void> fetchTrips() async {
    _isLoading = true;
    notifyListeners();
    try {
      _trips = await DatabaseHelper.instance.readAllTrips();
      // Sekalian ambil notifikasi
      _notifications = await DatabaseHelper.instance.readAllNotifications();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = "Gagal memuat data: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNotifications() async {
    _notifications = await DatabaseHelper.instance.readAllNotifications();
    notifyListeners();
  }

  // --- LOGIKA UTAMA: TAMBAH TRIP & OTOMATIS TAMBAH NOTIF ---
  Future<bool> addTrip(Trip trip) async {
    try {
      await DatabaseHelper.instance.create(trip);
      
      // >>> OTOMATIS BUAT NOTIFIKASI <<<
      final notif = NotificationModel(
        title: "Perjalanan Baru!",
        message: "Kamu telah menambahkan '${trip.title}' di ${trip.location} ke jurnalmu.",
        time: DateFormat('dd MMM HH:mm').format(DateTime.now()), // Waktu sekarang
      );
      await DatabaseHelper.instance.createNotification(notif);

      await fetchTrips(); // Refresh semua data
      return true; 
    } catch (e) {
      _errorMessage = "Gagal menyimpan: $e";
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTrip(Trip trip) async {
    try {
      await DatabaseHelper.instance.update(trip);

      // >>> OTOMATIS BUAT NOTIFIKASI UPDATE <<<
      final notif = NotificationModel(
        title: "Perubahan Disimpan",
        message: "Catatan '${trip.title}' berhasil diperbarui.",
        time: DateFormat('dd MMM HH:mm').format(DateTime.now()),
      );
      await DatabaseHelper.instance.createNotification(notif);

      await fetchTrips();
      return true;
    } catch (e) {
      _errorMessage = "Gagal update: $e";
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTrip(int id) async {
    try {
      await DatabaseHelper.instance.delete(id);
      await fetchTrips();
      return true;
    } catch (e) {
      _errorMessage = "Gagal hapus: $e";
      notifyListeners();
      return false;
    }
  }

  // Tandai notif sudah dibaca (Titik merah hilang)
  Future<void> markNotificationsAsRead() async {
    await DatabaseHelper.instance.markAllAsRead();
    await fetchNotifications();
  }
}