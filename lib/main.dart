import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const AbsensiApp());
}

class AbsensiApp extends StatefulWidget {
  const AbsensiApp({super.key});

  @override
  State<AbsensiApp> createState() => _AbsensiAppState();
}

class _AbsensiAppState extends State<AbsensiApp> {
  ThemeMode themeMode = ThemeMode.system;

  void toggleTheme() {
    setState(() {
      themeMode =
          themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
      ),
      home: AbsensiForm(onToggleTheme: toggleTheme),
    );
  }
}

class AbsensiForm extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const AbsensiForm({super.key, required this.onToggleTheme});

  @override
  State<AbsensiForm> createState() => _AbsensiFormState();
}

class _AbsensiFormState extends State<AbsensiForm> {
  final formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final nimController = TextEditingController();
  final kelasController = TextEditingController();
  final deviceController = TextEditingController();

  String? genderSelected;
  bool loading = false;

  Future<void> submitAbsensi() async {
    if (!formKey.currentState!.validate()) return;

    if (genderSelected == null) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Peringatan"),
          content: const Text("Silakan pilih jenis kelamin terlebih dahulu."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => loading = true);

    final url = Uri.parse(
        'https://absensi-mobile.primakarauniversity.ac.id/api/absensi');

    final body = {
      "nama": namaController.text,
      "kelas": kelasController.text,
      "nim": nimController.text,
      "jenis_kelamin": genderSelected,
      "device": deviceController.text,
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final result = jsonDecode(response.body);

      if (result["status"] == "success") {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text("Berhasil"),
              ],
            ),
            content: Text(result["message"]),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      } else {
        final message = result["message"];
        String errorText = "";

        if (message is Map) {
          message.forEach((key, value) {
            errorText += "$key: ${value.join(', ')}\n";
          });
        } else {
          errorText = message.toString();
        }

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.error, color: Colors.red),
                SizedBox(width: 8),
                Text("Error"),
              ],
            ),
            content: Text(errorText),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Error"),
          content: Text(e.toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text("Form Absensi",
                style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                onPressed: widget.onToggleTheme,
                icon: const Icon(Icons.brightness_6),
              )
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: formKey,
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        const Text(
                          "Silakan Isi Form Absensi",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        // NAMA
                        TextFormField(
                          controller: namaController,
                          decoration: const InputDecoration(
                            labelText: "Nama",
                            filled: true,
                          ),
                          validator: (v) =>
                              v!.isEmpty ? "Nama wajib diisi" : null,
                        ),

                        const SizedBox(height: 12),

                        // NIM
                        TextFormField(
                          controller: nimController,
                          decoration: const InputDecoration(
                            labelText: "NIM",
                            filled: true,
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v!.isEmpty) return "NIM wajib diisi";
                            if (!RegExp(r'^[0-9]+$').hasMatch(v)) {
                              return "NIM harus berupa angka";
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        // KELAS
                        TextFormField(
                          controller: kelasController,
                          decoration: const InputDecoration(
                            labelText: "Kelas",
                            filled: true,
                          ),
                          validator: (v) =>
                              v!.isEmpty ? "Kelas wajib diisi" : null,
                        ),

                        const SizedBox(height: 12),

                        // DROPDOWN
                        DropdownButtonFormField<String>(
                          value: genderSelected,
                          items: const [
                            DropdownMenuItem(
                              value: "Laki-Laki",
                              child: Text("Laki-Laki"),
                            ),
                            DropdownMenuItem(
                              value: "Perempuan",
                              child: Text("Perempuan"),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() => genderSelected = value);
                          },
                          decoration: const InputDecoration(
                            labelText: "Jenis Kelamin",
                            filled: true,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // DEVICE
                        TextFormField(
                          controller: deviceController,
                          decoration: const InputDecoration(
                            labelText: "Device",
                            filled: true,
                          ),
                          validator: (v) =>
                              v!.isEmpty ? "Device wajib diisi" : null,
                        ),

                        const SizedBox(height: 25),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton(
                            onPressed: submitAbsensi,
                            child: const Text(
                              "Submit",
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // LOADING OVERLAY
        if (loading)
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withOpacity(0.3),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const CircularProgressIndicator(),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
