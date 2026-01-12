import 'dart:io'; // 1. Import untuk File
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart'; // 2. Import Image Picker
import '../models/trip_model.dart';
import '../providers/trip_provider.dart';

class FormScreen extends StatefulWidget {
  final Trip? trip;
  const FormScreen({super.key, this.trip});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _dateController = TextEditingController();
  final _descController = TextEditingController();
  
  File? _selectedImage; // 3. Variabel untuk menampung foto

  @override
  void initState() {
    super.initState();
    // Jika ada data trip (Mode Edit), isi form secara otomatis
    if (widget.trip != null) {
      _titleController.text = widget.trip!.title;
      _locationController.text = widget.trip!.location;
      _dateController.text = widget.trip!.date;
      _descController.text = widget.trip!.description;
      
      // Load foto lama jika ada
      if (widget.trip!.imagePath != null) {
        _selectedImage = File(widget.trip!.imagePath!);
      }
    }
  }

  // --- 4. FUNGSI AMBIL FOTO DARI GALERI ---
  Future<void> _pickImage() async {
    final returnedImage = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (returnedImage == null) return;
    setState(() {
      _selectedImage = File(returnedImage.path);
    });
  }

  // --- LOGIKA SIMPAN & UPDATE ---
  Future<void> _saveTrip() async {
    if (!_formKey.currentState!.validate()) return; 

    final provider = Provider.of<TripProvider>(context, listen: false);

    // 5. Masukkan path foto ke Model
    final newTrip = Trip(
      id: widget.trip?.id,
      title: _titleController.text.trim(),
      location: _locationController.text.trim(),
      date: _dateController.text,
      description: _descController.text.trim(),
      imagePath: _selectedImage?.path, // Simpan lokasi file foto
    );

    bool isSuccess = false;

    if (widget.trip == null) {
      isSuccess = await provider.addTrip(newTrip);
    } else {
      isSuccess = await provider.updateTrip(newTrip);
    }

    if (!mounted) return;

    if (isSuccess) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.trip == null 
              ? "Jurnal berhasil disimpan!" 
              : "Jurnal berhasil diperbarui!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? "Gagal menyimpan data"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0072FF),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600),
      prefixIcon: Icon(icon, color: const Color(0xFF0072FF)),
      filled: true,
      fillColor: Colors.grey.shade100,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFF0072FF), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.trip != null;
    
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: Text(
            isEdit ? "Edit Kenangan" : "Tulis Cerita Baru",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // --- 6. AREA UPLOAD FOTO (Baru) ---
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300),
                    image: _selectedImage != null 
                      ? DecorationImage(
                          image: FileImage(_selectedImage!), 
                          fit: BoxFit.cover
                        )
                      : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: _selectedImage == null 
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.add_a_photo_outlined, size: 50, color: Colors.grey),
                          SizedBox(height: 10),
                          Text(
                            "Tekan untuk tambah foto",
                            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                          ),
                        ],
                      )
                    : null, // Jika ada gambar, child kosong karena sudah ada di decoration
                ),
              ),
              
              const SizedBox(height: 20),

              // KARTU FORM (Input Teks)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEdit ? "Perbarui Detail" : "Detail Perjalanan",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 20),
                      
                      TextFormField(
                        controller: _titleController,
                        decoration: _inputDecoration("Judul Perjalanan", Icons.beach_access),
                        validator: (val) => val == null || val.trim().isEmpty ? "Judul harus diisi" : null,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _locationController,
                        decoration: _inputDecoration("Lokasi Wisata", Icons.location_on),
                        validator: (val) => val == null || val.trim().isEmpty ? "Lokasi harus diisi" : null,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        decoration: _inputDecoration("Tanggal", Icons.calendar_month),
                        onTap: () => _selectDate(context),
                        validator: (val) => val!.isEmpty ? "Tanggal harus dipilih" : null,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _descController,
                        maxLines: 5,
                        decoration: _inputDecoration("Cerita Seru...", Icons.notes).copyWith(
                          alignLabelWithHint: true,
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? "Cerita tidak boleh kosong" : null,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 30),

              // TOMBOL SIMPAN
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _saveTrip,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0072FF).withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.save_rounded, color: Colors.white, size: 24),
                          const SizedBox(width: 10),
                          Text(
                            isEdit ? "SIMPAN PERUBAHAN" : "SIMPAN JURNAL",
                            style: const TextStyle(
                              color: Colors.white, 
                              fontWeight: FontWeight.bold, 
                              fontSize: 16
                            ),
                          ),
                        ],
                      ),
                    ),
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