import 'package:material_ui/material_ui.dart';
import 'package:fsp_branding/fsp_branding.dart';

import '../../lines/views/lines_view.dart';

class MapSimpleMenuOverlay extends StatelessWidget {
  final bool isOpen;
  final VoidCallback onClose;

  const MapSimpleMenuOverlay({
    super.key,
    required this.isOpen,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final panelWidth = screenWidth * 0.86 > 360 ? 360.0 : screenWidth * 0.86;

    return Stack(
      children: [
        if (isOpen)
          Positioned.fill(
            child: GestureDetector(
              onTap: onClose,
              child: Container(color: Colors.black54),
            ),
          ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          top: 0,
          bottom: 0,
          right: isOpen ? 0 : -panelWidth,
          width: panelWidth,
          child: Material(
            color: const Color(0xFFF8FAFC),
            elevation: 14,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              bottomLeft: Radius.circular(18),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 8, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Menú',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF334155),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          color: const Color(0xFF64748B),
                          onPressed: onClose,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0x1ADC2626),
                          foregroundColor: Color(0xFFDC2626),
                          child: Icon(Icons.directions_bus),
                        ),
                        title: const Text(
                          'Líneas de autobús',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text('Ver líneas y recorridos'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          onClose();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const LinesView(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Divider(height: 1),
                  const FspCopyrightFooter(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
