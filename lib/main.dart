import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'content.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(TrustApp(prefs: await SharedPreferences.getInstance()));
}

Future<void> _open(BuildContext context, String url, bool hindi) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(url),
        mode: LaunchMode.externalApplication);
  } on PlatformException {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(SnackBar(
        content: Text(const T('इसे खोलने के लिए कोई ऐप नहीं मिला।',
                'No app on this phone can open that.')
            .of(hindi))));
  }
}

class TrustApp extends StatefulWidget {
  const TrustApp({super.key, required this.prefs, this.now});

  final SharedPreferences prefs;

  /// Replaces the clock in tests.
  final DateTime Function()? now;

  @override
  State<TrustApp> createState() => _TrustAppState();
}

class _TrustAppState extends State<TrustApp> {
  late bool _hindi = widget.prefs.getBool('hindi') ?? true;
  int _tab = 0;

  ThemeData _theme(Brightness b) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFD35400), brightness: b),
      );

  void _switchLanguage() {
    setState(() => _hindi = !_hindi);
    widget.prefs.setBool('hindi', _hindi);
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      appName,
      const T('चित्र', 'Photos'),
      const T('जप माला', 'Jap counter'),
      const T('संपर्क', 'Contact'),
    ];
    const labels = [
      T('मुख्य', 'Home'),
      T('चित्र', 'Photos'),
      T('जप', 'Jap'),
      T('संपर्क', 'Contact'),
    ];
    const icons = [
      Icons.temple_hindu_outlined,
      Icons.photo_library_outlined,
      Icons.radio_button_checked,
      Icons.call_outlined,
    ];
    return MaterialApp(
      title: 'Baba Meherdas Trust',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: Scaffold(
        appBar: AppBar(
          title: Text(titles[_tab].of(_hindi)),
          actions: [
            TextButton(
              onPressed: _switchLanguage,
              child: Text(_hindi ? 'English' : 'हिन्दी'),
            ),
          ],
        ),
        body: SafeArea(
          child: switch (_tab) {
            0 => HomeTab(hindi: _hindi, now: widget.now ?? DateTime.now),
            1 => PhotosTab(hindi: _hindi),
            2 => JapTab(hindi: _hindi, prefs: widget.prefs),
            _ => ContactTab(hindi: _hindi),
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            for (var i = 0; i < 4; i++)
              NavigationDestination(
                  icon: Icon(icons[i]), label: labels[i].of(_hindi)),
          ],
        ),
      ),
    );
  }
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.hindi, required this.now});

  final bool hindi;
  final DateTime Function() now;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final Timer _timer =
      Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hindi = widget.hindi;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final t = jaipurTime(widget.now());
    final minute = t.hour * 60 + t.minute;
    final open = isOpen(minute);
    final next = nextSlot(minute);
    return ListView(children: [
      Image.asset(photos.first.asset,
          height: 200,
          fit: BoxFit.cover,
          semanticLabel: photos.first.caption.of(hindi)),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(place.of(hindi), style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            color: colors.primaryContainer,
            child: ListTile(
              textColor: colors.onPrimaryContainer,
              iconColor: colors.onPrimaryContainer,
              leading: Icon(open ? Icons.wb_sunny_outlined : Icons.nights_stay),
              title: Text((open
                      ? const T('समय के अनुसार मंदिर अभी खुला है',
                          'Open now, by the usual timings')
                      : const T('समय के अनुसार मंदिर अभी बंद है',
                          'Closed now, by the usual timings'))
                  .of(hindi)),
              subtitle: Text('${const T('आगे', 'Next').of(hindi)}: '
                  '${next.title.of(hindi)}, ${clock(next.start)}'),
            ),
          ),
          const SizedBox(height: 24),
          Text(const T('दैनिक कार्यक्रम', 'Daily programme').of(hindi),
              style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final s in programme)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 104,
                      child: Text(
                        s.end == null
                            ? clock(s.start)
                            : '${clock(s.start)}\n${clock(s.end!)}',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: colors.primary),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        s.title.of(hindi),
                        style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight:
                                identical(s, next) ? FontWeight.bold : null),
                      ),
                    ),
                  ]),
            ),
          const SizedBox(height: 8),
          Text(
            const T('त्योहारों पर समय बदल सकता है। आने से पहले फ़ोन करके पुष्टि करें।',
                    'Timings can change on festivals. Please call to confirm before you visit.')
                .of(hindi),
            style: theme.textTheme.bodySmall,
          ),
          for (final s in about) ...[
            const SizedBox(height: 24),
            Text(s.title.of(hindi), style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(s.body.of(hindi), style: theme.textTheme.bodyLarge),
          ],
        ]),
      ),
    ]);
  }
}

class PhotosTab extends StatelessWidget {
  const PhotosTab({super.key, required this.hindi});

  final bool hindi;

  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260, mainAxisSpacing: 8, crossAxisSpacing: 8),
        itemCount: photos.length,
        itemBuilder: (context, i) => Semantics(
          button: true,
          label: photos[i].caption.of(hindi),
          child: InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => PhotoPage(index: i, hindi: hindi))),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(photos[i].asset,
                  fit: BoxFit.cover, cacheWidth: 700),
            ),
          ),
        ),
      );
}

class PhotoPage extends StatefulWidget {
  const PhotoPage({super.key, required this.index, required this.hindi});

  final int index;
  final bool hindi;

  @override
  State<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends State<PhotoPage> {
  late int _index = widget.index;
  late final _pages = PageController(initialPage: widget.index);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(photos[_index].caption.of(widget.hindi)),
        ),
        body: PageView.builder(
          controller: _pages,
          onPageChanged: (i) => setState(() => _index = i),
          itemCount: photos.length,
          itemBuilder: (_, i) => InteractiveViewer(
            maxScale: 4,
            child: Center(child: Image.asset(photos[i].asset)),
          ),
        ),
      );
}

/// Counts repetitions on a 108-bead mala.
class JapTab extends StatefulWidget {
  const JapTab({super.key, required this.hindi, required this.prefs});

  final bool hindi;
  final SharedPreferences prefs;

  @override
  State<JapTab> createState() => _JapTabState();
}

class _JapTabState extends State<JapTab> {
  static const beads = 108;
  late int _count = widget.prefs.getInt('jap') ?? 0;

  void _set(int value) {
    setState(() => _count = value);
    widget.prefs.setInt('jap', value);
  }

  void _add() {
    _set(_count + 1);
    if (_count % beads == 0) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hindi = widget.hindi;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Text(
            '${const T('पूरी मालाएँ', 'Malas completed').of(hindi)}: ${_count ~/ beads}',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 32),
          Semantics(
            button: true,
            label: const T('एक जप जोड़ें', 'Add one').of(hindi),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _add,
              child: SizedBox.square(
                dimension: 260,
                child: Stack(fit: StackFit.expand, children: [
                  CircularProgressIndicator(
                    value: (_count % beads) / beads,
                    strokeWidth: 12,
                    backgroundColor: theme.colorScheme.primaryContainer,
                  ),
                  Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${_count % beads}',
                          style: theme.textTheme.displayLarge),
                      const Text('/ $beads'),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(const T('गिनने के लिए घेरे को छुएँ', 'Tap the circle to count')
              .of(hindi)),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _count == 0
                ? null
                : () {
                    final old = _count;
                    _set(0);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(const T('गिनती शून्य हो गई।',
                              'Counter set to zero.')
                          .of(hindi)),
                      action: SnackBarAction(
                        label: const T('वापस लाएँ', 'Undo').of(hindi),
                        onPressed: () {
                          if (mounted) _set(old);
                        },
                      ),
                    ));
                  },
            icon: const Icon(Icons.refresh),
            label: Text(const T('फिर से शुरू करें', 'Start again').of(hindi)),
          ),
        ]),
      ),
    );
  }
}

class ContactTab extends StatelessWidget {
  const ContactTab({super.key, required this.hindi});

  final bool hindi;

  @override
  Widget build(BuildContext context) {
    Widget row(IconData icon, T title, String? detail, String url) => ListTile(
          leading: Icon(icon),
          title: Text(title.of(hindi)),
          subtitle: detail == null ? null : Text(detail),
          onTap: () => _open(context, url, hindi),
        );
    return ListView(children: [
      row(Icons.call_outlined, const T('फ़ोन करें', 'Call the trust'),
          phoneShown, 'tel:$phone'),
      row(Icons.chat_outlined, const T('व्हाट्सऐप', 'WhatsApp'), phoneShown,
          whatsappUrl),
      row(Icons.place_outlined, const T('रास्ता देखें', 'Find the temple'),
          address.of(hindi), mapsUrl),
      row(Icons.facebook_outlined, const T('फ़ेसबुक पेज', 'Facebook page'),
          null, facebookUrl),
      row(Icons.photo_camera_outlined, const T('इंस्टाग्राम', 'Instagram'),
          '@babamehardas', instagramUrl),
      const Divider(),
      row(Icons.lock_outline, const T('गोपनीयता नीति', 'Privacy policy'),
            null, privacyUrl),
      ListTile(
        leading: const Icon(Icons.info_outline),
        title: Text(const T('ऐप के बारे में', 'About this app').of(hindi)),
        subtitle: Text(const T(
                'यह ऐप कोई निजी जानकारी नहीं लेता और दान स्वीकार नहीं करता। निर्माता: Vaibhav Hariramani',
                'This app collects no personal data and takes no donations. Made by Vaibhav Hariramani.')
            .of(hindi)),
      ),
    ]);
  }
}
