import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  final int currentSeconds;

  const SettingsScreen({super.key, required this.currentSeconds});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedMinutes = 5;
  int _selectedSeconds = 0;

  // Preset time options in minutes
  static const List<int> _presetMinutes = [1, 2, 3, 5, 10, 15, 20, 30, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    _selectedMinutes = widget.currentSeconds ~/ 60;
    _selectedSeconds = widget.currentSeconds % 60;
  }

  void _saveAndReturn() {
    final totalSeconds = (_selectedMinutes * 60) + _selectedSeconds;
    if (totalSeconds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Waktu harus lebih dari 0 detik!'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    Navigator.pop(context, totalSeconds);
  }

  void _decrementMinutes() {
    if (_selectedMinutes > 0) {
      setState(() => _selectedMinutes--);
    }
  }

  void _incrementMinutes() {
    if (_selectedMinutes < 180) {
      setState(() => _selectedMinutes++);
    }
  }

  void _decrementSeconds() {
    if (_selectedSeconds > 0) {
      setState(() => _selectedSeconds--);
    }
  }

  void _incrementSeconds() {
    if (_selectedSeconds < 59) {
      setState(() => _selectedSeconds++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withAlpha(13),
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Pengaturan Waktu',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),

                    // Preset buttons section
                    const Text(
                      'PILIH WAKTU CEPAT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white38,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _presetMinutes.map((m) {
                        final isSelected = _selectedMinutes == m && _selectedSeconds == 0;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedMinutes = m;
                              _selectedSeconds = 0;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF4CAF50)
                                  : Colors.white.withAlpha(13),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF4CAF50)
                                    : Colors.white.withAlpha(26),
                                width: 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF4CAF50).withAlpha(77),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              m >= 60 ? '${m ~/ 60}h ${m % 60}m' : '${m}m',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.black : Colors.white70,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 40),

                    // Custom time section
                    const Text(
                      'WAKTU KUSTOM',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white38,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Minutes & Seconds pickers — vertical layout to avoid overflow
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(10),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withAlpha(18)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Minutes picker
                          _buildPickerColumn(
                            label: 'Menit',
                            value: _selectedMinutes,
                            onDecrement: _decrementMinutes,
                            onIncrement: _incrementMinutes,
                            canDecrement: _selectedMinutes > 0,
                            canIncrement: _selectedMinutes < 180,
                          ),
                          // Colon separator
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              ':',
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w300,
                                color: Colors.white.withAlpha(77),
                              ),
                            ),
                          ),
                          // Seconds picker
                          _buildPickerColumn(
                            label: 'Detik',
                            value: _selectedSeconds,
                            onDecrement: _decrementSeconds,
                            onIncrement: _incrementSeconds,
                            canDecrement: _selectedSeconds > 0,
                            canIncrement: _selectedSeconds < 59,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Preview
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50).withAlpha(26),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          'Total: ${_formatPreview()}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF81C784),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Save button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveAndReturn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 8,
                    shadowColor: const Color(0xFF4CAF50).withAlpha(102),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_rounded, size: 22),
                      SizedBox(width: 10),
                      Text(
                        'Simpan & Kembali',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a vertical column picker: [+] button on top, value in middle, [-] button on bottom
  Widget _buildPickerColumn({
    required String label,
    required int value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    required bool canDecrement,
    required bool canIncrement,
  }) {
    return SizedBox(
      width: 120,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white38,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 12),
          // Increment button
          _buildStepButton(
            icon: Icons.keyboard_arrow_up_rounded,
            onPressed: canIncrement ? onIncrement : null,
          ),
          const SizedBox(height: 8),
          // Value display
          Text(
            value.toString().padLeft(2, '0'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          // Decrement button
          _buildStepButton(
            icon: Icons.keyboard_arrow_down_rounded,
            onPressed: canDecrement ? onDecrement : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStepButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    final isEnabled = onPressed != null;
    return SizedBox(
      width: 56,
      height: 44,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled
              ? Colors.white.withAlpha(20)
              : Colors.white.withAlpha(5),
          foregroundColor: isEnabled ? Colors.white : Colors.white24,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isEnabled
                  ? Colors.white.withAlpha(30)
                  : Colors.white.withAlpha(10),
            ),
          ),
          padding: EdgeInsets.zero,
          elevation: 0,
        ),
        child: Icon(icon, size: 28),
      ),
    );
  }

  String _formatPreview() {
    final totalSec = (_selectedMinutes * 60) + _selectedSeconds;
    final h = totalSec ~/ 3600;
    final m = (totalSec % 3600) ~/ 60;
    final s = totalSec % 60;
    if (h > 0) {
      return '${h}j ${m}m ${s}d';
    }
    return '$m menit $s detik';
  }
}
