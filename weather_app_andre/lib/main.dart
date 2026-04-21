import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const WeatherApp());
}

// ─── Weather Theme ────────────────────────────────────────────────────────────

class WeatherTheme {
  final Color bgTop;
  final Color bgBottom;
  final Color card;
  final Color accent;
  final Color accentSoft;
  final Color text;
  final Color muted;
  final IconData heroIcon;

  const WeatherTheme({
    required this.bgTop,
    required this.bgBottom,
    required this.card,
    required this.accent,
    required this.accentSoft,
    required this.text,
    required this.muted,
    required this.heroIcon,
  });

  static WeatherTheme of(String iconCode) {
    final isNight = iconCode.endsWith('n');
    final base = iconCode.length >= 2 ? iconCode.substring(0, 2) : '01';

    if (isNight) {
      return const WeatherTheme(
        bgTop: Color(0xFF060818),
        bgBottom: Color(0xFF0E1530),
        card: Color(0x22FFFFFF),
        accent: Color(0xFF7B8FFF),
        accentSoft: Color(0x337B8FFF),
        text: Colors.white,
        muted: Color(0xFF7A85AA),
        heroIcon: Icons.nights_stay_rounded,
      );
    }

    switch (base) {
      case '01':
        return const WeatherTheme(
          bgTop: Color(0xFF1A6EBF),
          bgBottom: Color(0xFF57C4F8),
          card: Color(0x33FFFFFF),
          accent: Color(0xFFFFD54F),
          accentSoft: Color(0x44FFD54F),
          text: Colors.white,
          muted: Color(0xCCFFFFFF),
          heroIcon: Icons.wb_sunny_rounded,
        );
      case '02':
      case '03':
        return const WeatherTheme(
          bgTop: Color(0xFF2E4A6E),
          bgBottom: Color(0xFF5B7FA6),
          card: Color(0x2BFFFFFF),
          accent: Color(0xFFB0D0F0),
          accentSoft: Color(0x44B0D0F0),
          text: Colors.white,
          muted: Color(0xAAFFFFFF),
          heroIcon: Icons.wb_cloudy_rounded,
        );
      case '04':
        return const WeatherTheme(
          bgTop: Color(0xFF2C2C3E),
          bgBottom: Color(0xFF4A4A60),
          card: Color(0xFF36364A),
          accent: Color(0xFF9090C0),
          accentSoft: Color(0x449090C0),
          text: Colors.white,
          muted: Color(0xFF8888AA),
          heroIcon: Icons.cloud_rounded,
        );
      case '09':
      case '10':
        return const WeatherTheme(
          bgTop: Color(0xFF0D1F35),
          bgBottom: Color(0xFF1A3A5C),
          card: Color(0xFF162840),
          accent: Color(0xFF5AC8FA),
          accentSoft: Color(0x445AC8FA),
          text: Colors.white,
          muted: Color(0xFF6A9AB8),
          heroIcon: Icons.water_drop_rounded,
        );
      case '11':
        return const WeatherTheme(
          bgTop: Color(0xFF0A0A14),
          bgBottom: Color(0xFF1A1A30),
          card: Color(0xFF14142A),
          accent: Color(0xFFAA88FF),
          accentSoft: Color(0x44AA88FF),
          text: Colors.white,
          muted: Color(0xFF7766BB),
          heroIcon: Icons.bolt_rounded,
        );
      case '13':
        return const WeatherTheme(
          bgTop: Color(0xFF2A3D5C),
          bgBottom: Color(0xFF6680A0),
          card: Color(0x33FFFFFF),
          accent: Color(0xFFE0F0FF),
          accentSoft: Color(0x44E0F0FF),
          text: Colors.white,
          muted: Color(0xAADDEEFF),
          heroIcon: Icons.ac_unit_rounded,
        );
      case '50':
        return const WeatherTheme(
          bgTop: Color(0xFF3A3A45),
          bgBottom: Color(0xFF5A5A68),
          card: Color(0xFF484850),
          accent: Color(0xFFB0B8C8),
          accentSoft: Color(0x44B0B8C8),
          text: Colors.white,
          muted: Color(0xFF8890A0),
          heroIcon: Icons.blur_on_rounded,
        );
      default:
        return const WeatherTheme(
          bgTop: Color(0xFF1A1A2E),
          bgBottom: Color(0xFF2A2A4A),
          card: Color(0xFF252540),
          accent: Color(0xFF6C63FF),
          accentSoft: Color(0x446C63FF),
          text: Colors.white,
          muted: Color(0xFF7777AA),
          heroIcon: Icons.cloud_rounded,
        );
    }
  }
}

// ─── Particle ─────────────────────────────────────────────────────────────────

class _Particle {
  double x, y, radius, speed, opacity;
  _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.opacity,
  });
}

class _ParticlesPainter extends CustomPainter {
  final List<_Particle> particles;
  final Color color;
  _ParticlesPainter(this.particles, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.radius,
        Paint()..color = color.withValues(alpha: p.opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter old) => true;
}

// ─── App ──────────────────────────────────────────────────────────────────────

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Skye',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E0E0E),
      ),
      home: const WeatherPage(),
    );
  }
}

// ─── Models ───────────────────────────────────────────────────────────────────

class Weather {
  final String city, country, description, icon;
  final double temp, feelsLike, tempMin, tempMax;

  const Weather({
    required this.city,
    required this.country,
    required this.description,
    required this.icon,
    required this.temp,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
  });
}

// ─── API ──────────────────────────────────────────────────────────────────────

class WeatherApi {
  static const _key = 'e2c93627ce1fe1ffdcdaaae297ba3249';
  static const _base = 'https://api.openweathermap.org/data/2.5';

  static Future<Weather> fetch(String city) async {
    final cur = await http
        .get(Uri.parse('$_base/weather?q=$city&appid=$_key&units=metric'));
    if (cur.statusCode != 200) {
      throw Exception(jsonDecode(cur.body)['message'] ?? 'City not found');
    }
    final c = jsonDecode(cur.body);

    return Weather(
      city: c['name'],
      country: c['sys']['country'],
      description: c['weather'][0]['description'],
      icon: c['weather'][0]['icon'],
      temp: (c['main']['temp'] as num).toDouble(),
      feelsLike: (c['main']['feels_like'] as num).toDouble(),
      tempMin: (c['main']['temp_min'] as num).toDouble(),
      tempMax: (c['main']['temp_max'] as num).toDouble(),
    );
  }
}

// ─── Page ─────────────────────────────────────────────────────────────────────

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});
  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage>
    with TickerProviderStateMixin {
  Weather? _weather;
  WeatherTheme _theme = WeatherTheme.of('01d');
  WeatherTheme? _prevTheme;

  bool _loading = false;
  String? _error;
  String _city = 'Jakarta';

  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();
  final _rng = math.Random();
  late List<_Particle> _particles;

  late AnimationController _bgCtrl;
  late AnimationController _contentCtrl;
  late AnimationController _particleCtrl;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _contentCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _contentFade =
        CurvedAnimation(parent: _contentCtrl, curve: Curves.easeIn);
    _contentSlide =
        Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(
            CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));

    _particles = List.generate(
      20,
      (_) => _Particle(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        radius: 1.2 + _rng.nextDouble() * 2.5,
        speed: 0.003 + _rng.nextDouble() * 0.005,
        opacity: 0.06 + _rng.nextDouble() * 0.14,
      ),
    );

    _particleCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat();

    _particleCtrl.addListener(() {
      for (final p in _particles) {
        p.y -= p.speed * 0.016;
        if (p.y < 0) {
          p.y = 1.0;
          p.x = _rng.nextDouble();
        }
      }
      if (mounted) setState(() {});
    });

    _load();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _contentCtrl.dispose();
    _particleCtrl.dispose();
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _focusNode.unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    _contentCtrl.reset();
    try {
      final w = await WeatherApi.fetch(_city);
      final next = WeatherTheme.of(w.icon);
      setState(() {
        _prevTheme = _theme;
        _weather = w;
        _theme = next;
        _loading = false;
      });
      _bgCtrl.forward(from: 0);
      _contentCtrl.forward();
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _doSearch() {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    _city = q;
    _ctrl.clear();
    _load();
  }

  String _dateStr() {
    final dt = DateTime.now();
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]}';
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (ctx, _) {
          final prev = _prevTheme ?? _theme;
          final t = _bgCtrl.value;
          final top = Color.lerp(prev.bgTop, _theme.bgTop, t)!;
          final bottom = Color.lerp(prev.bgBottom, _theme.bgBottom, t)!;

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [top, bottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Stack(
              children: [
                // Ambient floating particles
                CustomPaint(
                  painter: _ParticlesPainter(_particles, _theme.accent),
                  child: const SizedBox.expand(),
                ),
                // Main layout
                SafeArea(
                  child: Column(
                    children: [
                      // Top bar
                      _buildTopBar(),
                      // Content area
                      Expanded(
                        child: _loading
                            ? _buildLoader()
                            : _error != null
                                ? _buildError()
                                : _weather != null
                                    ? _buildMain()
                                    : const SizedBox(),
                      ),
                      // Search bar at the bottom
                      _buildSearchBar(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Top Bar ────────────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_weather != null)
                Text(
                  '${_weather!.city}, ${_weather!.country}',
                  style: TextStyle(
                      color: _theme.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3),
                ),
              Text(
                _dateStr(),
                style: TextStyle(color: _theme.muted, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Search Bar (Bottom) ────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _theme.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: _theme.accent.withValues(alpha: 0.35), width: 1),
              ),
              child: TextField(
                controller: _ctrl,
                focusNode: _focusNode,
                style: TextStyle(color: _theme.text, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search city...',
                  hintStyle: TextStyle(color: _theme.muted),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  prefixIcon:
                      Icon(Icons.search, color: _theme.muted, size: 20),
                ),
                onSubmitted: (_) => _doSearch(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _doSearch,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _theme.accent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  // ── Loader ─────────────────────────────────────────────────────────────────

  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.88, end: 1.12),
            duration: const Duration(milliseconds: 850),
            builder: (_, v, child) =>
                Transform.scale(scale: v, child: child),
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                  color: _theme.accentSoft, shape: BoxShape.circle),
              child: Icon(_theme.heroIcon, color: _theme.accent, size: 36),
            ),
          ),
          const SizedBox(height: 20),
          Text('Loading weather...',
              style: TextStyle(color: _theme.muted, fontSize: 14)),
        ],
      ),
    );
  }

  // ── Error ──────────────────────────────────────────────────────────────────

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, color: _theme.muted, size: 52),
            const SizedBox(height: 16),
            Text(_error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: _theme.text.withValues(alpha: 0.7), fontSize: 14)),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _load,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                    color: _theme.accent,
                    borderRadius: BorderRadius.circular(30)),
                child: const Text('Try again',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w500)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Main ───────────────────────────────────────────────────────────────────

  Widget _buildMain() {
    final w = _weather!;
    return FadeTransition(
      opacity: _contentFade,
      child: SlideTransition(
        position: _contentSlide,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: _heroCard(w),
          ),
        ),
      ),
    );
  }

  // ── Hero Card ──────────────────────────────────────────────────────────────

  Widget _heroCard(Weather w) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: _theme.card,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
            color: _theme.accent.withValues(alpha: 0.35), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon circle
          AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: _theme.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Image.network(
              'https://openweathermap.org/img/wn/${w.icon}@2x.png',
              width: 90,
              height: 90,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  Icon(_theme.heroIcon, color: _theme.accent, size: 56),
            ),
          ),
          const SizedBox(height: 28),

          // Temperature
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${w.temp.round()}',
                style: TextStyle(
                  color: _theme.text,
                  fontSize: 96,
                  fontWeight: FontWeight.w200,
                  height: 1,
                  letterSpacing: -4,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text('°C',
                    style: TextStyle(
                        color: _theme.accent,
                        fontSize: 30,
                        fontWeight: FontWeight.w300)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Condition badge
          AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: _theme.accentSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              w.description.toUpperCase(),
              style: TextStyle(
                  color: _theme.accent,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 28),

          // Min / Max / Feels row
          AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _miniStat('MIN', '${w.tempMin.round()}°',
                    const Color(0xFF5AC8FA)),
                _vDivider(),
                _miniStat('MAX', '${w.tempMax.round()}°',
                    const Color(0xFFFF7B7B)),
                _vDivider(),
                _miniStat('FEELS', '${w.feelsLike.round()}°', _theme.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(
      width: 1, height: 32, color: Colors.white.withValues(alpha: 0.12));

  Widget _miniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(
                color: _theme.muted, fontSize: 10, letterSpacing: 1)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 20, fontWeight: FontWeight.w500)),
      ],
    );
  }
}