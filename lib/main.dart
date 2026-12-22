import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const Esp32AluApp());
}

abstract final class AppColors {
  static const bg = Color(0xFFEDF7F5);
  static const card = Color(0xFFFFFFFF);
  static const soft = Color(0xFFF4FAF8);
  static const border = Color(0xFFDFECE8);
  static const ink = Color(0xFF0F2926);
  static const muted = Color(0xFF607773);
  static const petrol = Color(0xFF0C3330);
  static const lime = Color(0xFFD5F1AB);
  static const mint = Color(0xFFA8E4D8);
  static const coral = Color(0xFFF8C5C2);
  static const lavender = Color(0xFFC7CBF9);
  static const carryOn = Color(0xFFB45309);
  static const modeOn = Color(0xFF4338CA);
  static const switchTrackOff = Color(0xFFD1DFDA);
  static const barTrack = Color(0xFFE9F2EF);
  static const statusDemo = Color(0xFF0EA5E9);
  static const statusConnected = Color(0xFF22C55E);
  static const statusDisconnected = Color(0xFFEF4444);
}

class Esp32AluApp extends StatelessWidget {
  const Esp32AluApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ESP32 ALU Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.petrol,
          surface: AppColors.card,
        ),
      ),
      home: const AluHomePage(),
    );
  }
}

class NumberBox extends StatefulWidget {
  const NumberBox({
    super.key,
    required this.label,
    required this.badgeColor,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final Color badgeColor;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<NumberBox> createState() => _NumberBoxState();
}

class _NumberBoxState extends State<NumberBox> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(covariant NumberBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    final expected = widget.value.toString();
    if (_controller.text != expected) {
      _controller.value = TextEditingValue(
        text: expected,
        selection: TextSelection.collapsed(offset: expected.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: widget.badgeColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      widget.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: AppColors.petrol,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'قيمة ${widget.label} (0–15)',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              _MonoChip(text: '${toBin4(widget.value)}₂'),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _StepButton(
                  symbol: '−',
                  onTap: () => widget.onChanged(clamp4Bit(widget.value - 1)),
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 6),
                    ),
                    onChanged: (text) =>
                        widget.onChanged(text.isEmpty ? 0 : clamp4Bit(text)),
                  ),
                ),
                _StepButton(
                  symbol: '+',
                  onTap: () => widget.onChanged(clamp4Bit(widget.value + 1)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (int i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _BitButton(
                    label: widget.label,
                    bit: 3 - i,
                    on: ((widget.value >> (3 - i)) & 1) == 1,
                    onTap: () =>
                        widget.onChanged(widget.value ^ (1 << (3 - i))),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.symbol, required this.onTap});

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.soft,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Center(
            child: Text(
              symbol,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.petrol,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BitButton extends StatelessWidget {
  const _BitButton({
    required this.label,
    required this.bit,
    required this.on,
    required this.onTap,
  });

  final String label;
  final int bit;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: on ? AppColors.petrol : AppColors.card,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: on ? AppColors.petrol : AppColors.border,
            ),
          ),
          child: Text(
            '$label$bit: ${on ? '1' : '0'}',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: on ? Colors.white : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _LineButton extends StatelessWidget {
  const _LineButton({
    required this.label,
    required this.value,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final int value;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final on = value == 1;
    return Material(
      color: on ? activeColor : AppColors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? activeColor : AppColors.border),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: on ? Colors.white : AppColors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$value',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: on ? Colors.white : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonoChip extends StatelessWidget {
  const _MonoChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.petrol,
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _OutputBar extends StatelessWidget {
  const _OutputBar({
    required this.name,
    required this.value,
    required this.color,
    required this.hasResult,
  });

  final String name;
  final int? value;
  final Color color;
  final bool hasResult;

  @override
  Widget build(BuildContext context) {
    final on = value == 1;
    return Column(
      children: [
        Container(
          width: 32,
          height: 110,
          padding: const EdgeInsets.all(4),
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: AppColors.barTrack,
            borderRadius: BorderRadius.circular(999),
          ),
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            widthFactor: 1,
            heightFactor: on ? 0.90 : 0.22,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: on ? 1.0 : 0.35,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          hasResult ? '${value ?? 0}' : '—',
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          name,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class AluHomePage extends StatefulWidget {
  const AluHomePage({super.key});

  @override
  State<AluHomePage> createState() => _AluHomePageState();
}

class _AluHomePageState extends State<AluHomePage> {
  final TextEditingController _ipController =
      TextEditingController(text: '192.168.1.50');

  bool _connected = false;
  bool _demoMode = false;
  bool _loading = false;

  int _a = 0;
  int _b = 0;
  final List<int> _sBits = [0, 0, 0, 0]; // [S0, S1, S2, S3]
  int _cin = 0;
  int _m = 0;
  AluResult? _result;

  int get _sValue =>
      (_sBits[3] << 3) | (_sBits[2] << 2) | (_sBits[1] << 1) | _sBits[0];

  AluPayload get _payload =>
      AluPayload(a: _a, b: _b, s: _sValue, cin: _cin, m: _m);

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  void _toggleSBit(int index) {
    setState(() {
      _sBits[index] = _sBits[index] == 0 ? 1 : 0;
    });
  }

  Future<void> _showAlert(String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, textAlign: TextAlign.right),
        content: Text(message, textAlign: TextAlign.right),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حسنًا'),
          ),
        ],
      ),
    );
  }

  Future<void> _onConnect() async {
    if (_demoMode) {
      setState(() => _connected = true);
      return;
    }
    setState(() => _loading = true);
    try {
      final data = await pingEsp32(_ipController.text, payload: _payload);
      if (!mounted) return;
      setState(() {
        _connected = true;
        _result = data;
      });
      await _showAlert('تم الاتصال', 'تم الاتصال بالـ ESP32 بنجاح');
    } catch (err) {
      if (!mounted) return;
      setState(() => _connected = false);
      await _showAlert(
        'فشل الاتصال',
        err.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _onSend() async {
    final payload = _payload;
    if (_demoMode) {
      setState(() => _result = simulateAlu(payload));
      return;
    }
    setState(() => _loading = true);
    try {
      final data = await sendAluJson(_ipController.text, payload);
      if (!mounted) return;
      setState(() {
        _connected = true;
        _result = data;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _connected = false);
      await _showAlert(
        'خطأ في الإرسال',
        err.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _demoMode
        ? AppColors.statusDemo
        : _connected
            ? AppColors.statusConnected
            : AppColors.statusDisconnected;
    final statusText = _demoMode
        ? 'تجربة'
        : _connected
            ? 'متصل'
            : 'غير متصل';

    final outBits = [
      (name: 'F3', val: _result?.f3, color: AppColors.lime),
      (name: 'F2', val: _result?.f2, color: AppColors.mint),
      (name: 'F1', val: _result?.f1, color: AppColors.lavender),
      (name: 'F0', val: _result?.f0, color: AppColors.mint),
      (name: 'Cout', val: _result?.cout, color: AppColors.coral),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // العنوان وحالة الاتصال
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.petrol,
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          'ALU',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'ESP32 4-Bit ALU',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          statusText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // الاتصال بالواي فاي
              _buildCard(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                    decoration: BoxDecoration(
                      color: AppColors.soft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ipController,
                            keyboardType: TextInputType.url,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 14,
                              color: AppColors.ink,
                            ),
                            decoration: const InputDecoration(
                              hintText: '192.168.1.50',
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _loading ? null : _onConnect,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.petrol,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                AppColors.petrol.withValues(alpha: 0.75),
                            elevation: 0,
                            minimumSize: const Size(86, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Connect',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'تشغيل وضع التجربة بدون ESP32',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Switch(
                        value: _demoMode,
                        onChanged: (v) => setState(() => _demoMode = v),
                        activeThumbColor: AppColors.petrol,
                        activeTrackColor: AppColors.mint,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: AppColors.switchTrackOff,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // كروت الملخص
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: 'A',
                      value: '$_a',
                      color: AppColors.lime,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _KpiCard(
                      label: 'B',
                      value: '$_b',
                      color: AppColors.mint,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _KpiCard(
                      label: 'S / Cin',
                      value: '$_sValue/$_cin',
                      color: AppColors.coral,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _KpiCard(
                      label: 'F / Cout',
                      value: _result != null
                          ? '${_result!.f}/${_result!.cout}'
                          : '—',
                      color: AppColors.lavender,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // المدخلات A و B و S0-S3 و Cin
              _buildCard(
                children: [
                  NumberBox(
                    label: 'A',
                    badgeColor: AppColors.lime,
                    value: _a,
                    onChanged: (v) => setState(() => _a = v),
                  ),
                  const SizedBox(height: 12),
                  NumberBox(
                    label: 'B',
                    badgeColor: AppColors.mint,
                    value: _b,
                    onChanged: (v) => setState(() => _b = v),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.soft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'خطوط الاختيار S0–S3 و Cin و M',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            _MonoChip(text: 'S=${toBin4(_sValue)} · M=$_m'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (int i = 3; i >= 0; i--) ...[
                              Expanded(
                                child: _LineButton(
                                  label: 'S$i',
                                  value: _sBits[i],
                                  activeColor: AppColors.petrol,
                                  onTap: () => _toggleSBit(i),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: _LineButton(
                                label: 'Cin',
                                value: _cin,
                                activeColor: AppColors.carryOn,
                                onTap: () =>
                                    setState(() => _cin = _cin == 0 ? 1 : 0),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _LineButton(
                                label: 'M',
                                value: _m,
                                activeColor: AppColors.modeOn,
                                onTap: () =>
                                    setState(() => _m = _m == 0 ? 1 : 0),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loading ? null : _onSend,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.petrol,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          AppColors.petrol.withValues(alpha: 0.75),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Send — إرسال JSON وقراءة النتيجة',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'JSON: ${jsonEncode(_payload.toJson())}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // عرض النتيجة الفعلية F0-F3 و Cout
              _buildCard(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'النتيجة الفعلية (F0–F3 و Cout)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.petrol,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _result != null
                              ? 'F = ${_result!.f} (${toBin4(_result!.f)})'
                              : 'F = —',
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final item in outBits)
                        _OutputBar(
                          name: item.name,
                          value: item.val,
                          color: item.color,
                          hasResult: _result != null,
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
