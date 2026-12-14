import 'package:flutter/material.dart';

void main() => runApp(const NexoraApp());

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nexora',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF635BFF)),
        fontFamily: 'Roboto',
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: const Color(0xFF635BFF), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('NEXORA', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                    Text('Your money, in control', style: TextStyle(color: Color(0xFF85889A), fontSize: 12)),
                  ]),
                  const Spacer(),
                  IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
                  CircleAvatar(backgroundColor: const Color(0xFFE7E5FF), child: const Text('R', style: TextStyle(color: Color(0xFF5148D8), fontWeight: FontWeight.bold))),
                ],
              ),
              const SizedBox(height: 28),
              const Text('Good morning, Rohit 👋', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text('Here is your financial overview.', style: TextStyle(color: Color(0xFF85889A))),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF635BFF), Color(0xFF3931B8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: const Color(0xFF635BFF).withOpacity(.22), blurRadius: 22, offset: const Offset(0, 10))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [const Text('TOTAL BALANCE', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)), const Spacer(), const Icon(Icons.more_horiz, color: Colors.white)]),
                  const SizedBox(height: 12),
                  const Text('₹ 2,45,680.00', style: TextStyle(color: Colors.white, fontSize: 31, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 20),
                  Row(children: [
                    _balanceMeta(Icons.arrow_downward_rounded, 'INCOME', '₹ 48,500'),
                    const SizedBox(width: 28),
                    _balanceMeta(Icons.arrow_upward_rounded, 'EXPENSE', '₹ 18,240'),
                  ]),
                ]),
              ),
              const SizedBox(height: 24),
              Row(children: [
                const Text('Quick actions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const Spacer(),
                Text('See all', style: TextStyle(color: const Color(0xFF635BFF), fontWeight: FontWeight.w700, fontSize: 12)),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                _quickAction(Icons.add_rounded, 'Add expense', const Color(0xFFFFEFEA), const Color(0xFFE56D4D)),
                const SizedBox(width: 10),
                _quickAction(Icons.call_received_rounded, 'Add income', const Color(0xFFE7F8F0), const Color(0xFF1DAD72)),
                const SizedBox(width: 10),
                _quickAction(Icons.upload_file_rounded, 'Import file', const Color(0xFFECEBFF), const Color(0xFF635BFF)),
              ]),
              const SizedBox(height: 26),
              Row(children: [
                const Text('Spending overview', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const Spacer(),
                Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: const Row(children: [Text('This month', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)), SizedBox(width: 5), Icon(Icons.keyboard_arrow_down, size: 16)])),
              ]),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('₹ 18,240', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Total expenses this month', style: TextStyle(color: Color(0xFF85889A), fontSize: 12)),
                  const SizedBox(height: 20),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(7, (i) {
                    final heights = [35.0, 58.0, 43.0, 76.0, 52.0, 88.0, 62.0];
                    return Column(children: [
                      Container(width: 24, height: heights[i], decoration: BoxDecoration(color: i == 5 ? const Color(0xFF635BFF) : const Color(0xFFE9E8FF), borderRadius: BorderRadius.circular(7))),
                      const SizedBox(height: 8),
                      Text(['M','T','W','T','F','S','S'][i], style: const TextStyle(color: Color(0xFF9A9CAB), fontSize: 10)),
                    ]);
                  })),
                ]),
              ),
              const SizedBox(height: 25),
              Row(children: [const Text('Recent transactions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)), const Spacer(), Text('View all', style: TextStyle(color: const Color(0xFF635BFF), fontWeight: FontWeight.w700, fontSize: 12))]),
              const SizedBox(height: 12),
              _transaction(Icons.shopping_bag_outlined, 'Shopping', 'Amazon • Today, 10:42 AM', '- ₹2,499', const Color(0xFFFFF0E9), const Color(0xFFE57B4F)),
              _transaction(Icons.restaurant_outlined, 'Food & drinks', 'Cafe Coffee Day • Yesterday', '- ₹420', const Color(0xFFFFF5DF), const Color(0xFFD99A27)),
              _transaction(Icons.account_balance_wallet_outlined, 'Salary credited', 'Bank transfer • 12 Dec', '+ ₹35,000', const Color(0xFFE6F7EF), const Color(0xFF20A36B), positive: true),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFEDEBFF), borderRadius: BorderRadius.circular(18)),
                child: Row(children: [const Icon(Icons.auto_awesome, color: Color(0xFF635BFF)), const SizedBox(width: 12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('AI money insights', style: TextStyle(fontWeight: FontWeight.w800)), SizedBox(height: 3), Text('Smart spending analysis is coming soon.', style: TextStyle(fontSize: 11, color: Color(0xFF66618E)))])), const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: Color(0xFF635BFF))]),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE9E7FF),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Rules'),
        ],
      ),
    );
  }

  Widget _balanceMeta(IconData icon, String label, String value) => Row(children: [
    Container(width: 27, height: 27, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(9)), child: Icon(icon, color: Colors.white, size: 16)),
    const SizedBox(width: 8),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w700)), Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))]),
  ]);

  Widget _quickAction(IconData icon, String label, Color bg, Color fg) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: [Container(width: 40, height: 40, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: fg)), const SizedBox(height: 9), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))]),
  ));

  Widget _transaction(IconData icon, String title, String subtitle, String amount, Color bg, Color fg, {bool positive = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Container(width: 43, height: 43, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: fg)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: Color(0xFF9699A8), fontSize: 10))])),
        Text(amount, style: TextStyle(fontWeight: FontWeight.w800, color: positive ? const Color(0xFF20A36B) : const Color(0xFF272938), fontSize: 13)),
      ]),
    ),
  );
}
