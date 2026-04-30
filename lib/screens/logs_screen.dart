import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/vpn_provider.dart';

class LogsScreen extends StatefulWidget {
  final VoidCallback onBack;
  const LogsScreen({super.key, required this.onBack});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<VpnProvider>();
    _scrollToBottom();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFF1E1E1E), width: 1),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.chevron_left_rounded,
                        color: Color(0xFFE4E3E0), size: 22),
                    padding: const EdgeInsets.all(8),
                  ),
                  const Icon(Icons.terminal_rounded,
                      color: Color(0xFF22C55E), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'XRAY-CORE V1.8.4',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFE4E3E0),
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.download_rounded,
                        color: Color(0xFF6B7280), size: 18),
                    padding: const EdgeInsets.all(8),
                  ),
                  IconButton(
                    onPressed: vpn.clearLogs,
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Color(0xFF6B7280), size: 18),
                    padding: const EdgeInsets.all(8),
                  ),
                ],
              ),
            ),

            Expanded(
              child: vpn.logs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.terminal_rounded,
                            size: 48,
                            color: Color(0xFF2A2A2A),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'WAITING FOR CORE STARTUP...',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 11,
                              color: const Color(0xFF3A3A3A),
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.all(12),
                      itemCount: vpn.logs.length,
                      itemBuilder: (_, i) {
                        final log = vpn.logs[i];
                        Color levelColor = const Color(0xFF22C55E);
                        if (log.contains('[ERROR]') || log.contains('[ERR]')) {
                          levelColor = const Color(0xFFEF4444);
                        } else if (log.contains('[WARN]')) {
                          levelColor = const Color(0xFFF59E0B);
                        } else if (log.contains('[DEBUG]')) {
                          levelColor = const Color(0xFF60A5FA);
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _extractTimestamp(log),
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 10,
                                  color: const Color(0xFF4B4B4B),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 42,
                                child: Text(
                                  _extractLevel(log),
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: levelColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _extractMessage(log),
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 10,
                                    color: const Color(0xFF9CA3AF),
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFF1E1E1E), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF22C55E),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'CORE: ACTIVE',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 9,
                      color: const Color(0xFF4B4B4B),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    'MEMORY: 14.2MB',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 9,
                      color: const Color(0xFF4B4B4B),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'PID: 4821',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 9,
                      color: const Color(0xFF4B4B4B),
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _extractTimestamp(String log) {
    final m = RegExp(r'\[(\d+:\d+:\d+)\]').firstMatch(log);
    return m != null ? '[${m.group(1)}]' : '';
  }

  String _extractLevel(String log) {
    final m = RegExp(r'\[(INFO|ERROR|WARN|DEBUG|ERR)\]').firstMatch(log);
    return m != null ? m.group(1)! : 'INFO';
  }

  String _extractMessage(String log) {
    return log.replaceAll(RegExp(r'\[\d+:\d+:\d+\] \[.*?\] '), '').trim();
  }
}
