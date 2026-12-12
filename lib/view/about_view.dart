import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/apple_music_theme.dart';
import '../controller/download_controller.dart';
import '../controller/play_history_controller.dart';
import '../controller/player_controller.dart';
import '../dao/backup_dao.dart';
import '../dao/update_dao.dart';
import 'olympus_view.dart';

/// Personal "Información" screen for Alex Music.
class AboutView extends StatefulWidget {
  final PlayerController? player;
  final PlayHistoryController? history;
  final DownloadController? downloads;
  final String userName;

  const AboutView({
    super.key,
    this.player,
    this.history,
    this.downloads,
    this.userName = '',
  });

  static Future<void> open(
    BuildContext context, {
    PlayerController? player,
    PlayHistoryController? history,
    DownloadController? downloads,
    String userName = '',
  }) {
    return Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => AboutView(
          player: player,
          history: history,
          downloads: downloads,
          userName: userName,
        ),
      ),
    );
  }

  @override
  State<AboutView> createState() => _AboutViewState();
}

class _AboutViewState extends State<AboutView> {
  static const String _ytmRsRepoUrl = 'https://github.com/grapedjuice/ytm-rs';
  bool _copied = false;
  bool _backingUp = false;
  String? _backupStatus;

  int _logoTaps = 0;
  DateTime _lastLogoTap = DateTime(2000);
  String? _logoHint;

  static const int _tapsToWake = 7;

  void _onLogoTap() {
    final now = DateTime.now();
    if (now.difference(_lastLogoTap) > const Duration(seconds: 2)) {
      _logoTaps = 0;
    }
    _lastLogoTap = now;
    _logoTaps++;
    HapticFeedback.selectionClick();
    final left = _tapsToWake - _logoTaps;
    if (left <= 0) {
      _logoTaps = 0;
      setState(() => _logoHint = null);
      HapticFeedback.heavyImpact();
      OlympusView.open(
        context,
        player: widget.player,
        history: widget.history,
        downloads: widget.downloads,
        userName: widget.userName,
      );
      return;
    }
    setState(() {
      _logoHint = _logoTaps < 4
          ? null
          : left == 1
          ? 'Un toque más y despiertas la sorpresa…'
          : 'Estás a $left toques de algo especial';
    });
  }

  Future<void> _backupNow() async {
    if (_backingUp) return;
    setState(() {
      _backingUp = true;
      _backupStatus = 'Respaldando...';
    });
    final info = await BackupDao.backupAll(reason: 'manual');
    if (!mounted) return;
    setState(() {
      _backingUp = false;
      _backupStatus = info != null
          ? 'Copia guardada en:\n${info.backupPath}\nMúsica: ${info.musicBasePath}'
          : 'No se pudo completar el respaldo';
    });
  }

  Future<void> _copyRepoUrl() async {
    await Clipboard.setData(const ClipboardData(text: _ytmRsRepoUrl));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppleMusicTheme.bg(context);
    final surface = AppleMusicTheme.surface(context);
    final primary = AppleMusicTheme.labelPrimary(context);
    final secondary = AppleMusicTheme.labelSecondary(context);
    final tertiary = AppleMusicTheme.labelTertiary(context);
    final isDark = AppleMusicTheme.isDark(context);

    return CupertinoPageScaffold(
      backgroundColor: bg,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Información'),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: 108, bottom: 140),
        children: [
          // Alex Music Hero
          Column(
            children: [
              GestureDetector(
                onTap: _onLogoTap,
                child: AnimatedScale(
                  scale: 1 + (_logoTaps.clamp(0, 6)) * 0.025,
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutBack,
                  child: const _AlexMusicBadge(),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child: _logoHint == null
                    ? const SizedBox(height: 0, width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          _logoHint!,
                          style: const TextStyle(
                            color: AppleMusicTheme.accentSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 18),
              SvgPicture.asset(
                isDark
                    ? 'iconos-svg/app/icono-app-con-nombre-light.svg'
                    : 'iconos-svg/app/icono-app-con-nombre.svg',
                height: 50,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Text(
                  'Reproductor personal para iPhone · Sin telemetría, sin anuncios.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: secondary,
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppleMusicTheme.accentSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0x55FF6A4D),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  'Edición Personal · v${UpdateDao.currentVersion}',
                  style: const TextStyle(
                    color: AppleMusicTheme.accentSecondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Local Data & Backup Section
          CupertinoListSection.insetGrouped(
            backgroundColor: bg,
            header: Text(
              'DATOS Y RESPALDO LOCAL',
              style: TextStyle(
                color: secondary,
                fontSize: 12,
                letterSpacing: 0.6,
              ),
            ),
            footer: Text(
              'Toda tu música, letras, historial y perfiles se guardan únicamente en este dispositivo.',
              style: TextStyle(color: secondary, fontSize: 12),
            ),
            children: [
              CupertinoListTile.notched(
                backgroundColor: surface,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                leadingSize: 40,
                onTap: _backingUp ? null : _backupNow,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0x3330D158),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    CupertinoIcons.cloud_upload_fill,
                    color: CupertinoColors.systemGreen,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Respaldar datos y música',
                  style: TextStyle(
                    color: primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  _backupStatus ??
                      'Guarda copia local de listas, historial y configuración',
                  style: TextStyle(color: secondary, fontSize: 12.5),
                ),
                trailing: _backingUp
                    ? const CupertinoActivityIndicator(radius: 9)
                    : Icon(
                        CupertinoIcons.chevron_forward,
                        color: secondary,
                        size: 18,
                      ),
              ),
            ],
          ),

          // Credits & Attribution to ytm-rs (open-source backend base)
          CupertinoListSection.insetGrouped(
            backgroundColor: bg,
            header: Text(
              'CRÉDITOS OPEN SOURCE',
              style: TextStyle(
                color: secondary,
                fontSize: 12,
                letterSpacing: 0.6,
              ),
            ),
            footer: Text(
              'Alex Music utiliza la lógica de resolución y letras adaptada de ytm-rs (licencia GPL-3.0).',
              style: TextStyle(color: secondary, fontSize: 12),
            ),
            children: [
              CupertinoListTile(
                backgroundColor: surface,
                leading: const Icon(
                  CupertinoIcons.sparkles,
                  color: AppleMusicTheme.accent,
                ),
                title: Text(
                  'Motor Base',
                  style: TextStyle(color: primary),
                ),
                additionalInfo: const Text(
                  'ytm-rs',
                  style: TextStyle(
                    color: AppleMusicTheme.accentSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              CupertinoListTile.notched(
                backgroundColor: surface,
                onTap: _copyRepoUrl,
                leading: const Icon(
                  CupertinoIcons.link,
                  color: CupertinoColors.systemBlue,
                ),
                title: Text(
                  'Repositorio oficial de ytm-rs',
                  style: TextStyle(color: primary),
                ),
                subtitle: const Text(
                  _ytmRsRepoUrl,
                  style: TextStyle(
                    color: CupertinoColors.systemBlue,
                    fontSize: 12.5,
                  ),
                ),
                trailing: Icon(
                  _copied
                      ? CupertinoIcons.checkmark_alt
                      : CupertinoIcons.doc_on_doc,
                  size: 18,
                  color: _copied ? CupertinoColors.systemGreen : secondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Text(
                  'Alex Music · Edición Personal',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: secondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Optimizado para iPhone · 100% privado en tu dispositivo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tertiary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlexMusicBadge extends StatelessWidget {
  const _AlexMusicBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66C13CE0),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: SvgPicture.asset(
        'iconos-svg/app/icono-app.svg',
        width: 96,
        height: 96,
      ),
    );
  }
}
