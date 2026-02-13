import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; 
import 'package:qr_skanner/model/tickets.dart';
import 'package:qr_skanner/services/api_services.dart';
import 'package:qr_skanner/view/generator_page.dart';
import 'package:qr_skanner/view/scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final ApiServices _api = ApiServices();
  TabController? _tabController; // Pakai nullable biar aman
  List<Ticket> _tickets = [];
  bool _loading = true;

  // Warna fixed HEX (Anti TypeError withOpacity)
  static const Color primaryColor = Color(0xFF6366F1);
  static const Color secondaryColor = Color(0xFFA855F7);
  static const Color backgroundColor = Color(0xFF0F172A);

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller di awal banget
    _tabController = TabController(length: 2, vsync: this);
    _fetchTickets();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _fetchTickets() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final data = await _api.getTickets();
      if (mounted) setState(() => _tickets = data);
    } catch (_) {
      if (mounted) setState(() => _tickets = []);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteTicket(String id) async {
    await _api.deleteTicket(id);
    _fetchTickets();
  }

  @override
  Widget build(BuildContext context) {
    // Safety check: Kalau controller belum siap, kasih loading dulu
    if (_tabController == null) {
      return const Scaffold(backgroundColor: backgroundColor, body: Center(child: CircularProgressIndicator()));
    }

    final unredeemed = _tickets.where((t) => t.status == 'active').toList();
    final redeemed = _tickets.where((t) => t.status != 'active').toList();

    return Scaffold(
      backgroundColor: backgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('SEKEN QYUAR', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
        actions: [
          _buildCircleAction(Icons.qr_code_2_rounded, () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const GeneratorPage()));
          }),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primaryColor,
          tabs: const [
            Tab(text: 'ALL TICKETS'),
            Tab(text: 'REDEEM STATUS'),
          ],
        ),
      ),
      body: Stack(
        children: [
          Positioned(top: -100, left: -50, child: _buildGlow(const Color(0x336366F1), 350)),
          Positioned(bottom: -50, right: -50, child: _buildGlow(const Color(0x26A855F7), 400)),
          
          SafeArea(
            child: _loading 
              ? const Center(child: CircularProgressIndicator(color: primaryColor))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: List
                    _tickets.isEmpty 
                      ? _EmptyState(onRefresh: _fetchTickets)
                      : RefreshIndicator(
                          onRefresh: _fetchTickets,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 150),
                            itemCount: _tickets.length,
                            itemBuilder: (_, i) => _TicketCard(
                              ticket: _tickets[i], 
                              primaryColor: primaryColor,
                              onDelete: () => _deleteTicket(_tickets[i].id),
                            ),
                          ),
                        ),
                    // Tab 2: Status
                    RefreshIndicator(
                      onRefresh: _fetchTickets,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 150),
                        children: [
                          _buildStatCard("Belum Check-in", unredeemed.length, Colors.orangeAccent),
                          _buildStatCard("Sudah Check-in", redeemed.length, Colors.greenAccent),
                          const SizedBox(height: 20),
                          ..._tickets.map((t) => _buildSimpleUserTile(t)).toList(),
                        ],
                      ),
                    ),
                  ],
                ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _ScanButton(
        colors: const [primaryColor, secondaryColor],
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const ScannerPage()));
          _fetchTickets();
        },
      ),
    );
  }

  // --- Helpers ---
  Widget _buildStatCard(String title, int count, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.2)), // Aman karena color dari parameter Material
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white)),
          Text(count.toString(), style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSimpleUserTile(Ticket t) {
    bool isDone = t.status != 'active';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: const Color(0x0DFFFFFF), borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, color: isDone ? Colors.greenAccent : Colors.white24),
        title: Text(t.name, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildCircleAction(IconData icon, VoidCallback onPress) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      decoration: const BoxDecoration(color: Color(0x1AFFFFFF), shape: BoxShape.circle),
      child: IconButton(icon: Icon(icon, color: Colors.white), onPressed: onPress),
    );
  }

  Widget _buildGlow(Color color, double size) {
    return Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, Colors.transparent])));
  }
}

// --- Widget Card & Button (Tetap di bawah) ---
class _TicketCard extends StatelessWidget {
  final Ticket ticket;
  final Color primaryColor;
  final VoidCallback onDelete;
  const _TicketCard({required this.ticket, required this.primaryColor, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final bool isDone = ticket.status != 'active';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0x0DFFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x1AFFFFFF)),
      ),
      child: ListTile(
        title: Text(ticket.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(ticket.status, style: TextStyle(color: isDone ? Colors.greenAccent : Colors.white38)),
        trailing: IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRefresh;
  const _EmptyState({required this.onRefresh});
  @override
  Widget build(BuildContext context) {
    return Center(child: TextButton(onPressed: onRefresh, child: const Text("Data Kosong. Refresh?", style: TextStyle(color: Colors.white))));
  }
}

class _ScanButton extends StatelessWidget {
  final VoidCallback onTap;
  final List<Color> colors;
  const _ScanButton({required this.onTap, required this.colors});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60, width: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(colors: colors),
          boxShadow: [BoxShadow(color: colors.first.withOpacity(0.3), blurRadius: 20)],
        ),
        child: const Center(child: Text('SCAN QR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      ),
    );
  }
}