import 'package:flutter/material.dart';
import '../data/local_preferences_repository.dart';
import '../models/user_preferences.dart';

class ProfileScreen extends StatefulWidget {
  final LocalPreferencesRepository? repository;

  const ProfileScreen({
    super.key,
    this.repository,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final LocalPreferencesRepository _repository;

  UserPreferences _preferences = UserPreferences.defaults;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? LocalPreferencesRepository();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final loaded = await _repository.load();
      if (!mounted) return;
      setState(() {
        _preferences = loaded;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat preferensi belajar dari penyimpanan lokal.';
      });
    }
  }

  Future<void> _savePreferences() async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await _repository.save(_preferences);
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preferensi belajar berhasil disimpan.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Preferensi belum berhasil disimpan. Silakan coba lagi.';
      });
    }
  }

  Future<void> _resetPreferences() async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await _repository.clear();
      if (!mounted) return;
      setState(() {
        _preferences = UserPreferences.defaults;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preferensi dikembalikan ke pengaturan awal.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Gagal mereset preferensi lokal.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Preferensi'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: _buildBody(context),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    // 1. State Loading saat membaca data awal
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Memuat preferensi belajar...'),
          ],
        ),
      );
    }

    // 2. State Success / Form Utama (termasuk banner error & recovery jika simpan gagal)
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 44),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Mahasiswa Teknik Informatika',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Semester 7 • Fakultas Teknologi Industri',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[700],
                ),
          ),
          const SizedBox(height: 20),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.badge_outlined),
                  title: Text('Program Studi'),
                  subtitle: Text('S1 Teknik Informatika'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.book_outlined),
                  title: Text('Beban Studi Aktif'),
                  subtitle: Text('21 SKS'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Kartu Pengaturan Preferensi Belajar (Bab 5)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preferensi Belajar',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Target Belajar Harian: ${_preferences.dailyTargetMinutes} menit',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Slider(
                    value: _preferences.dailyTargetMinutes.toDouble(),
                    min: 15,
                    max: 180,
                    divisions: 11,
                    label: '${_preferences.dailyTargetMinutes} menit',
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _preferences = _preferences.copyWith(
                                dailyTargetMinutes: value.round(),
                              );
                            });
                          },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aktifkan Pengingat Belajar'),
                    subtitle: Text(
                      _preferences.reminderEnabled
                          ? 'Pengingat harian aktif'
                          : 'Pengingat harian nonaktif',
                    ),
                    value: _preferences.reminderEnabled,
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _preferences = _preferences.copyWith(
                                reminderEnabled: value,
                              );
                            });
                          },
                  ),

                  // Recovery Path jika terjadi error
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Theme.of(context).colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _isSaving ? null : _loadPreferences,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isSaving ? null : _savePreferences,
                          icon: _isSaving
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                            _isSaving ? 'Menyimpan...' : 'Simpan Preferensi',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _isSaving ? null : _resetPreferences,
                        icon: const Icon(Icons.restore),
                        label: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Kembali ke Beranda'),
          ),
        ],
      ),
    );
  }
}