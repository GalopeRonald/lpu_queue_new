import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/shared_widgets.dart';

// --- CASHIER VIEW SCREEN (Recreates cashier_view.html) ---
class CashierViewScreen extends StatefulWidget {
  const CashierViewScreen({super.key});

  @override
  State<CashierViewScreen> createState() => _CashierViewScreenState();
}

class _CashierViewScreenState extends State<CashierViewScreen> {
  int _currentServingNumber = AuthService.currentQueueNumber;

  void _callNext() {
    setState(() {
      _currentServingNumber++;
      AuthService.currentQueueNumber = _currentServingNumber;
    });
    // Confirmation message replaces HTML alert()
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Smart Contract Call: Serving A-$_currentServingNumber. Transaction Verified.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/cashier'),
      appBar: AppBar(
        title: const Text('Cashier View', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Use 800 or 600 as breakpoint depending on preference
            bool isMobile = constraints.maxWidth < 800;

            // --- LEFT PANEL CONTENT (Serving Card + Ledger) ---
            Widget leftPanel = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Serving Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text("Currently Serving", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                        const SizedBox(height: 10),
                        Text("A-$_currentServingNumber", style: const TextStyle(fontSize: 96, fontWeight: FontWeight.w800, color: AppTheme.textMain)),
                        const SizedBox(height: 30),
                        ElevatedButton.icon(
                          onPressed: _callNext,
                          icon: const Icon(Icons.arrow_forward_ios, size: 18),
                          label: const Text("CALL NEXT", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.lpuGold,
                            foregroundColor: AppTheme.textMain,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Blockchain Ledger
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Removed LedgerHeader here as requested
                        // Only displaying the table now
                        LedgerTable(data: AuthService.queueLedger.reversed.toList()),
                      ],
                    ),
                  ),
                ),
              ],
            );

            // --- RIGHT PANEL CONTENT (Next in Line) ---
            Widget rightPanel = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PanelHeader(icon: Icons.people_outline, title: 'Next In Line'),
                const SizedBox(height: 16),
                // Display waiting tickets
                ...AuthService.queueLedger
                    .where((item) => item['status'] == 'WAITING')
                    .map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: QueueItem(ticket: item['ticket'], id: item['id']),
                ))
                    .toList(),
              ],
            );

            // --- RESPONSIVE LAYOUT LOGIC ---
            if (isMobile) {
              // Mobile: Vertical Stack (NO EXPANDED WIDGETS HERE to avoid unbounded height error)
              return Column(
                children: [
                  leftPanel,
                  const SizedBox(height: 24),
                  rightPanel,
                ],
              );
            } else {
              // Desktop: Horizontal Row (Expanded is okay here because Row width is constrained)
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: leftPanel,
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 1,
                    child: rightPanel,
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }
}