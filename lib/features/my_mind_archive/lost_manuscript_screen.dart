import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/assets/dvs_assets.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'my_mind_screen.dart';

class _ManuscriptFragment {
  final int codexNum;
  final String titleEn;
  final String titleId;
  final String en;
  final String id;

  const _ManuscriptFragment({
    required this.codexNum,
    required this.titleEn,
    required this.titleId,
    required this.en,
    required this.id,
  });
}

const List<_ManuscriptFragment> _kManuscriptFragments = [
  // Act I — The Awakening (1..7)
  _ManuscriptFragment(
    codexNum: 1,
    titleEn: 'I. Curiositas — The First Candle',
    titleId: 'I. Curiositas — Lilin Pertama',
    en: 'Before ink touches parchment, the mind must learn to pause. Every secret of nature hides in plain sight, waiting not for haste, but for a steady eye.',
    id: 'Sebelum tinta menyentuh perkamen, pikiran harus belajar berhenti sejenak. Setiap rahasia alam bersembunyi di depan mata, menanti bukan ketergesa-gesaan, melainkan pandangan yang tenang.',
  ),
  _ManuscriptFragment(
    codexNum: 2,
    titleEn: 'II. Observatio — The Quiet Margin',
    titleId: 'II. Observatio — Tepi yang Sunyi',
    en: 'What others call coincidence is merely a law observed too briefly. Look twice at the smallest deviation; there lies the architect\'s fingerprint.',
    id: 'Apa yang orang sebut kebetulan hanyalah hukum yang diamati terlalu singkat. Lihat dua kali pada penyimpangan terkecil; di sanalah sidik jari sang arsitek berada.',
  ),
  _ManuscriptFragment(
    codexNum: 3,
    titleEn: 'III. Forma — Compass and Straightedge',
    titleId: 'III. Forma — Jangka dan Penggaris',
    en: 'No cathedral stands by ornament alone. Strip away the marble and you will find three honest lines, one circle, and an unbreakable angle.',
    id: 'Tak ada katedral yang berdiri hanya karena hiasan. Singkirkan marmernya, maka engkau akan menemukan tiga garis jujur, satu lingkaran, dan sudut yang tak tergoyahkan.',
  ),
  _ManuscriptFragment(
    codexNum: 4,
    titleEn: 'IV. Numerus — The Silent Choir',
    titleId: 'IV. Numerus — Paduan Suara Sunyi',
    en: 'Numbers do not shout; they step in measured intervals across the folio. Hear the distance between them and the next term speaks itself.',
    id: 'Angka tidak pernah berteriak; mereka melangkah dalam jarak terukur melintasi halaman. Dengarkan selisih di antara mereka, maka suku berikutnya akan menyebut dirinya sendiri.',
  ),
  _ManuscriptFragment(
    codexNum: 5,
    titleEn: 'V. Littera — Mirror Script',
    titleId: 'V. Littera — Tulisan Cermin',
    en: 'I write backward not to conceal truth from the worthy, but to ask whether the reader can turn the world around inside their own mind.',
    id: 'Aku menulis terbalik bukan untuk menyembunyikan kebenaran dari yang layak, melainkan untuk menguji apakah pembaca sanggup membalik dunia di dalam pikirannya sendiri.',
  ),
  _ManuscriptFragment(
    codexNum: 6,
    titleEn: 'VI. Chroma — Pigment and Engraving',
    titleId: 'VI. Chroma — Pigmen dan Ukiran',
    en: 'Color delights the eye, yet structure endures even when the candle dims. Beneath every pigment lies an engraving that speaks to all.',
    id: 'Warna memanjakan mata, namun struktur tetap abadi bahkan saat lilin meredup. Di balik setiap pigmen tersimpan ukiran yang berbicara kepada semua orang.',
  ),
  _ManuscriptFragment(
    codexNum: 7,
    titleEn: 'VII. Memoria — The Thread Retained',
    titleId: 'VII. Memoria — Benang yang Tersimpan',
    en: 'To remember is not to hoard facts, but to recognize a returning cadence when it crosses your threshold a second time.',
    id: 'Mengingat bukanlah menimbun fakta, melainkan mengenali irama yang kembali saat ia melintasi ambang pintumu untuk kedua kalinya.',
  ),
  // Act II — The Enlightenment (8..14)
  _ManuscriptFragment(
    codexNum: 8,
    titleEn: 'VIII. Logica — The Meshed Wheel',
    titleId: 'VIII. Logica — Roda yang Bertaut',
    en: 'One tooth turns another; one belt carries motion across silence. Trace every link without assumption and necessity will answer.',
    id: 'Satu gerigi memutar gerigi berikutnya; satu sabuk membawa gerak melintasi keheningan. Telusuri setiap tautan tanpa prasangka, maka kepastian akan menjawab.',
  ),
  _ManuscriptFragment(
    codexNum: 9,
    titleEn: 'IX. Symmetria — Mirror of the Arno',
    titleId: 'IX. Symmetria — Cermin Sungai Arno',
    en: 'When the river lies still at dawn, Florence doubles itself. Whatever is missing on the right shore is already drawn upon the left.',
    id: 'Saat sungai tenang di waktu fajar, Firenze menggandakan dirinya. Apa pun yang hilang di tepi kanan sesungguhnya telah tergambar di tepi kiri.',
  ),
  _ManuscriptFragment(
    codexNum: 10,
    titleEn: 'X. Perspectiva — The Vanishing Point',
    titleId: 'X. Perspectiva — Titik Hilang',
    en: 'Stand too close and parallel roads appear broken. Step back by one breath and every line converges upon a single quiet truth.',
    id: 'Berdiri terlalu dekat membuat jalan sejajar tampak patah. Mundurlah satu tarikan napas, maka seluruh garis akan bertemu pada satu kebenaran sunyi.',
  ),
  _ManuscriptFragment(
    codexNum: 11,
    titleEn: 'XI. Proportio — The Lever of Archimedes',
    titleId: 'XI. Proportio — Tuas Archimedes',
    en: 'A small weight placed far from the fulcrum rivals a great stone near the center. Balance is never brute force; it is distance understood.',
    id: 'Beban kecil di ujung tuas sanggup menandingi batu besar di dekat tumpuan. Keseimbangan bukan soal tenaga kasar, melainkan pemahaman atas jarak.',
  ),
  _ManuscriptFragment(
    codexNum: 12,
    titleEn: 'XII. Occultatio — The Veiled Pattern',
    titleId: 'XII. Occultatio — Pola Terselubung',
    en: 'Remove what is loud and the quiet invariant remains. The apprentice searches for complexity; the master strips away the noise.',
    id: 'Singkirkan yang gaduh, maka hukum yang tenang akan tersisa. Murid mencari kerumitan; sang empu justru mengikis kebisingan.',
  ),
  _ManuscriptFragment(
    codexNum: 13,
    titleEn: 'XIII. Illusio — Deception of the Eye',
    titleId: 'XIII. Illusio — Tipuan Pandangan',
    en: 'The eye is swift to judge and swift to err. Measure with the compass of reason before trusting first appearances.',
    id: 'Mata cepat menilai sekaligus cepat keliru. Ukurlah dengan jangka nalar sebelum mempercayai kesan pertama.',
  ),
  _ManuscriptFragment(
    codexNum: 14,
    titleEn: 'XIV. Aenigma — The Cipher Disk',
    titleId: 'XIV. Aenigma — Cakram Sandi',
    en: 'Every locked message carries its own keyhole. Shift the wheel steadily and the gibberish surrenders its Florentine voice.',
    id: 'Setiap pesan terkunci membawa lubang kuncinya sendiri. Putar cakramnya dengan sabar, maka huruf acak akan menyerahkan suaranya.',
  ),
  // Act III — The Transcendence (15..21)
  _ManuscriptFragment(
    codexNum: 15,
    titleEn: 'XV. Paradoxum — Two Truths at Once',
    titleId: 'XV. Paradoxum — Dua Kebenaran Sekaligus',
    en: 'When two laws appear to contradict, neither is false — you have merely found the border where a higher law begins.',
    id: 'Ketika dua hukum tampak bertentangan, bukan berarti keduanya salah — engkau baru saja menemukan perbatasan tempat hukum yang lebih tinggi dimulai.',
  ),
  _ManuscriptFragment(
    codexNum: 16,
    titleEn: 'XVI. Intuitio — The Unspoken Pulse',
    titleId: 'XVI. Intuitio — Denyut Tak Terucap',
    en: 'Long practice teaches the hand to know the cadence before the tongue can count it. Trust the stillness between beats.',
    id: 'Latihan panjang mengajarkan tangan mengenali irama sebelum lisan sempat menghitungnya. Percayalah pada jeda hening di antara ketukan.',
  ),
  _ManuscriptFragment(
    codexNum: 17,
    titleEn: 'XVII. Abstractio — Beyond the Ink',
    titleId: 'XVII. Abstractio — Melampaui Tinta',
    en: 'Whether written in polygons, bells, or weights, the same proportion governs them all. Form changes; relation endures.',
    id: 'Entah ditulis dalam poligon, lonceng, atau timbangan, proporsi yang sama memerintah semuanya. Bentuk berganti; relasi tetap kekal.',
  ),
  _ManuscriptFragment(
    codexNum: 18,
    titleEn: 'XVIII. Ingenium — Synthesis of Laws',
    titleId: 'XVIII. Ingenium — Sintesis Hukum',
    en: 'Invention is the marriage of two distant truths. Join number to geometry, rhythm to mirror, and a new instrument is born.',
    id: 'Penemuan adalah perjumpaan dua kebenaran yang berjauhan. Satukan angka dengan geometri, irama dengan cermin, maka instrumen baru pun lahir.',
  ),
  _ManuscriptFragment(
    codexNum: 19,
    titleEn: 'XIX. Chaos — Order in the Storm',
    titleId: 'XIX. Chaos — Keteraturan di Tengah Badai',
    en: 'Even swirling water obeys the spiral. Do not fear a crowded folio; find one anchor and the storm will unravel into lines.',
    id: 'Bahkan pusaran air tunduk pada spiral. Jangan gentar melihat halaman yang penuh; temukan satu jangkar, maka badai akan terurai menjadi garis.',
  ),
  _ManuscriptFragment(
    codexNum: 20,
    titleEn: 'XX. Mysterium — The Threshold of Dawn',
    titleId: 'XX. Mysterium — Ambang Fajar',
    en: 'Twenty seals now rest within your archive. One final leaf remains before the three gates of the Enigma open in stillness.',
    id: 'Dua puluh segel kini tersimpan dalam arsipmu. Satu lembar terakhir tersisa sebelum tiga gerbang Enigma terbuka dalam keheningan.',
  ),
  _ManuscriptFragment(
    codexNum: 21,
    titleEn: 'XXI. Infinitum — Equal Minds',
    titleId: 'XXI. Infinitum — Pikiran yang Setara',
    en: 'No mind stands above another; each merely illuminates a different facet of the same infinite manuscript. Carry the lantern forward.',
    id: 'Tak ada pikiran yang berdiri di atas pikiran lain; setiap jiwa hanya menerangi sisi berbeda dari manuskrip tak berbatas yang sama. Bawalah lenteranya melangkah maju.',
  ),
];

/// Full 21-Fragment Scroll Reader for The Lost Manuscript.
class LostManuscriptScreen extends ConsumerWidget {
  const LostManuscriptScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';
    final grantedSeals =
        ref.watch(grantedSealsProvider).value ?? const <String>{};

    var unlockedCount = 0;
    for (var i = 1; i <= 21; i++) {
      final sealKey = 'symbol_knowledge_${i.toString().padLeft(2, '0')}';
      if (i == 1 || grantedSeals.contains(sealKey)) unlockedCount++;
    }

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        enableParticles: false,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TouchLink(
                      onTap: () => context.safePop(),
                      child: Text(
                        '<- ${AppLocalizations.of(context)!.navArchive}',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '$unlockedCount / 21',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: p.accentSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isId ? 'The Lost Manuscript' : 'The Lost Manuscript',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  isId
                      ? 'Dua puluh satu fragmen catatan yang terbuka setiap kali sebuah Codex dituntaskan.'
                      : 'Twenty-one restored folio leaves revealed as each Codex is completed.',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 14.5,
                    color: p.inkSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: FadeScrollEdge(
                    child: ListView.separated(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: _kManuscriptFragments.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, idx) {
                        final frag = _kManuscriptFragments[idx];
                        final sealKey =
                            'symbol_knowledge_${frag.codexNum.toString().padLeft(2, '0')}';
                        final isUnlocked =
                            frag.codexNum == 1 ||
                            grantedSeals.contains(sealKey);
                        return ManuscriptCard(
                          palette: p,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    DvsAssets.knowledgeSeals[idx.clamp(0, 20)],
                                    width: 24,
                                    height: 24,
                                    colorFilter: ColorFilter.mode(
                                      isUnlocked
                                          ? p.accentSecondary
                                          : p.inkSecondary.withValues(
                                              alpha: 0.35,
                                            ),
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isId ? frag.titleId : frag.titleEn,
                                      style: TextStyle(
                                        fontFamily: 'CormorantGaramond',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 17.5,
                                        color: isUnlocked
                                            ? p.inkPrimary
                                            : p.inkSecondary.withValues(
                                                alpha: 0.65,
                                              ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isUnlocked
                                    ? '“${isId ? frag.id : frag.en}”'
                                    : (isId
                                          ? 'Tuntaskan Codex ${frag.codexNum} (50/50) untuk membuka lembaran manuskrip ini.'
                                          : 'Complete Codex ${frag.codexNum} (50/50) to restore this leaf.'),
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 15,
                                  height: 1.48,
                                  color: isUnlocked
                                      ? p.inkPrimary
                                      : p.inkSecondary.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
