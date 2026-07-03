import 'package:flutter/material.dart';
import 'package:cherry_toast/cherry_toast.dart';
import 'package:cherry_toast/resources/arrays.dart';
import 'package:just_audio/just_audio.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

// P10 - TabLayout menggunakan TabController dengan 2 tab: Profil & Media
class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  // ── Tab Controller (P10) ──────────────────────────────
  late TabController _tabController;

  // ── Audio Player (P13) - just_audio, web-compatible ──
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = false;

  final String _audioUrl =
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';

  // ── State Profil (TIDAK DIUBAH dari UTS) ─────────────
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  bool _isSubmitted = false;
  String _desc = "";
  bool _isMale = false;
  bool _isFemale = false;
  String _gender = "";
  String? _selectedHobby;
  final List<String> _hobbies = ["Coding", "Gaming", "Music", "Reading"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _audioPlayer = AudioPlayer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    // Listen duration
    _audioPlayer.durationStream.listen((d) {
      if (mounted && d != null) setState(() => _duration = d);
    });
    // Listen position
    _audioPlayer.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    // Listen player state
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          _isLoading =
              state.processingState == ProcessingState.loading ||
              state.processingState == ProcessingState.buffering;
        });
        // Reset posisi saat selesai
        if (state.processingState == ProcessingState.completed) {
          setState(() {
            _isPlaying = false;
            _position = Duration.zero;
          });
          _audioPlayer.seek(Duration.zero);
          _audioPlayer.pause();
        }
      }
    });
  }

  // ── Audio Methods (P13) ───────────────────────────────
  Future<void> _togglePlay() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        // Set URL jika belum di-load
        if (_audioPlayer.duration == null) {
          setState(() => _isLoading = true);
          await _audioPlayer.setUrl(_audioUrl);
        }
        await _audioPlayer.play();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memutar audio: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    await _audioPlayer.seek(Duration.zero);
    setState(() {
      _isPlaying = false;
      _position = Duration.zero;
    });
  }

  Future<void> _seekTo(double value) async {
    await _audioPlayer.seek(Duration(seconds: value.toInt()));
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Profil Methods (TIDAK DIUBAH dari UTS) ───────────
  void _submitData() {
    if (_descController.text.isEmpty ||
        (!_isMale && !_isFemale) ||
        _selectedHobby == null) {
      CherryToast.warning(
        title: const Text("Peringatan",
            style: TextStyle(fontWeight: FontWeight.bold)),
        description:
            const Text("Lengkapi semua data termasuk Gender & Hobi"),
        animationType: AnimationType.fromTop,
      ).show(context);
      return;
    }
    setState(() {
      _desc = _descController.text;
      _gender = _isMale ? "Laki-laki" : "Perempuan";
      _isSubmitted = true;
    });
    CherryToast.success(
      title: const Text("Berhasil",
          style: TextStyle(fontWeight: FontWeight.bold)),
      description: const Text("Profil diperbarui"),
      animationType: AnimationType.fromRight,
    ).show(context);
  }

  void _deleteData() {
    setState(() {
      _descController.clear();
      _addressController.clear();
      _isMale = false;
      _isFemale = false;
      _gender = "";
      _desc = "";
      _selectedHobby = null;
      _isSubmitted = false;
    });
    CherryToast.error(
      title: const Text("Data Dihapus",
          style: TextStyle(fontWeight: FontWeight.bold)),
      description: const Text("Semua data di profile telah dikosongkan"),
      animationType: AnimationType.fromTop,
    ).show(context);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioPlayer.dispose();
    _descController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // ── BUILD ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        top: false,
        bottom: false,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 60),
                  _buildProfileTitle(),
                  const SizedBox(height: 25),
                  _buildInfoCard(),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            // P10 - TabBar sticky
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF1A237E),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF1A237E),
                  indicatorWeight: 3,
                  labelStyle:
                      const TextStyle(fontWeight: FontWeight.bold),
                  tabs: const [
                    Tab(icon: Icon(Icons.person_outline), text: 'Profil'),
                    Tab(
                        icon: Icon(Icons.music_note_outlined),
                        text: 'Media'),
                  ],
                ),
              ),
            ),
          ],
          // P10 - TabBarView
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildProfilTab(),
              _buildMediaTab(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab 1: Profil (100% sama dengan UTS) ─────────────
  Widget _buildProfilTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 120),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _isSubmitted ? _buildDisplayData() : _buildForm(),
      ),
    );
  }

  // ── Tab 2: Media Player (P13) ─────────────────────────
  Widget _buildMediaTab() {
    final maxSeconds = _duration.inSeconds.toDouble() > 0
        ? _duration.inSeconds.toDouble()
        : 1.0;
    final currentSeconds =
        _position.inSeconds.toDouble().clamp(0.0, maxSeconds);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Audio Player',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Ikon animasi
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A237E).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: _isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF1A237E),
                          ),
                        )
                      : Icon(
                          _isPlaying
                              ? Icons.graphic_eq_rounded
                              : Icons.music_note_rounded,
                          color: const Color(0xFF1A237E),
                          size: 40,
                        ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Musik Latihan',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Text(
                  'SoundHelix Demo Track',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 20),
                // Slider progress
                Slider(
                  activeColor: const Color(0xFF1A237E),
                  inactiveColor: Colors.grey.shade200,
                  min: 0,
                  max: maxSeconds,
                  value: currentSeconds,
                  onChanged: _seekTo,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatDuration(_position),
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      Text(_formatDuration(_duration),
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Tombol kontrol
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Stop
                    IconButton(
                      onPressed: _stopAudio,
                      icon: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.stop_rounded,
                            color: Colors.grey, size: 26),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Play / Pause utama
                    GestureDetector(
                      onTap: _isLoading ? null : _togglePlay,
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: _isLoading
                              ? Colors.grey.shade400
                              : const Color(0xFF1A237E),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Replay
                    IconButton(
                      onPressed: () => _seekTo(0),
                      icon: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.replay_rounded,
                            color: Colors.grey, size: 26),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Widget UTS yang TIDAK DIUBAH ──────────────────────
  Widget _buildHeader() {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 180,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3F51B5), Color(0xFF1A237E)],
            ),
            borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(40)),
          ),
        ),
        const Positioned(
          bottom: -65,
          child: CircleAvatar(
            radius: 70,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 65,
              backgroundImage: AssetImage('assets/profile.jpeg'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Lengkapi Profil",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E))),
          const SizedBox(height: 15),
          _customTextField(
              _descController, "Tentang Saya", Icons.edit_note_outlined),
          const SizedBox(height: 15),
          const Text("Jenis Kelamin",
              style: TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: [
              Checkbox(
                  value: _isMale,
                  onChanged: (val) => setState(
                      () => {_isMale = val!, _isFemale = !val})),
              const Text("Laki-laki"),
              const SizedBox(width: 20),
              Checkbox(
                  value: _isFemale,
                  onChanged: (val) => setState(
                      () => {_isFemale = val!, _isMale = !val})),
              const Text("Perempuan"),
            ],
          ),
          const SizedBox(height: 15),
          const Text("Hobi Terfavorit",
              style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            children: _hobbies
                .map((hobby) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Radio<String>(
                          value: hobby,
                          groupValue: _selectedHobby,
                          onChanged: (val) =>
                              setState(() => _selectedHobby = val),
                        ),
                        Text(hobby),
                      ],
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          _customTextField(
              _addressController, "Alamat", Icons.location_on_outlined),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _submitData,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A237E),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("Simpan Perubahan",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDisplayData() {
    return Container(
      margin: const EdgeInsets.all(25),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Biodata Lengkap",
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  IconButton(
                    onPressed: () =>
                        setState(() => _isSubmitted = false),
                    icon: const Icon(Icons.edit, color: Colors.blue),
                  ),
                  IconButton(
                    onPressed: _deleteData,
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 30),
          _infoRow(Icons.face, "Jenis Kelamin", _gender),
          _infoRow(Icons.star, "Hobi Utama", _selectedHobby ?? "-"),
          _infoRow(Icons.description, "Deskripsi", _desc),
          _infoRow(Icons.home, "Alamat", _addressController.text),
        ],
      ),
    );
  }

  Widget _buildProfileTitle() => const Column(
        children: [
          Text("Ginda Praja Kusuma",
              style:
                  TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text("NIM: 241011701287",
              style: TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      );

  Widget _buildInfoCard() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 25),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStaticStat("Kelas", "04SIFE008"),
            _buildStaticStat("Prodi", "Sistem Informasi"),
          ],
        ),
      );

  Widget _buildStaticStat(String label, String value) => Column(
        children: [
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text(value,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      );

  Widget _infoRow(IconData icon, String label, String value) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.indigo),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 11)),
                Text(value,
                    style:
                        const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      );

  Widget _customTextField(TextEditingController controller,
          String label, IconData icon) =>
      TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15)),
        ),
      );
}

// Helper untuk TabBar yang sticky saat scroll
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _StickyTabBarDelegate(this.tabBar);

  @override
  Widget build(BuildContext context, double shrinkOffset,
          bool overlapsContent) =>
      Container(color: Colors.grey.shade50, child: tabBar);

  @override
  double get maxExtent => tabBar.preferredSize.height;
  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) => false;
}