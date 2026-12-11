import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../l10n/app_localizations.dart';

enum LegalDocType {
  privacyPolicy,
  termsOfService,
  aboutCredits,
  openSourceLicenses,
  supportFaq,
}

class _LegalSection {
  final String heading;
  final String body;

  const _LegalSection({required this.heading, required this.body});
}

/// Full-screen formal legal, attribution, and support reader compliant with
/// Google Play Store and Apple App Store review requirements.
class LegalDocumentScreen extends ConsumerStatefulWidget {
  final LegalDocType docType;

  const LegalDocumentScreen({super.key, required this.docType});

  @override
  ConsumerState<LegalDocumentScreen> createState() =>
      _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends ConsumerState<LegalDocumentScreen> {
  static const String _studioName = 'Versa Morph';
  static const String _supportEmail = 'support@versamorph.id';
  static const String _appVersion = '1.3.0';
  static const String _effectiveDateEn = 'December 11, 2026';
  static const String _effectiveDateId = '11 Desember 2026';

  String? _copiedNotice;

  Future<void> _copySupportEmail(bool isId) async {
    await Clipboard.setData(const ClipboardData(text: _supportEmail));
    if (!mounted) return;
    setState(() {
      _copiedNotice = isId
          ? 'Email $_supportEmail disalin ke papan klip.'
          : 'Copied $_supportEmail to clipboard.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';

    final eyebrow = _eyebrow(widget.docType, isId);
    final title = _title(widget.docType, isId);
    final subtitle = _subtitle(widget.docType, isId);
    final sections = _sections(widget.docType, isId);

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        enableParticles: false,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 18, 26, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TouchLink(
                      onTap: () => context.safePop(),
                      child: Text(
                        '<- ${AppLocalizations.of(context)!.actionBack}',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    Text(
                      eyebrow,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 14.5,
                    color: p.inkSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  thickness: 0.7,
                  color: p.borderHairline.withValues(alpha: 0.7),
                ),
                Expanded(
                  child: FadeScrollEdge(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      children: [
                        for (final sec in sections) ...[
                          Text(
                            sec.heading,
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontWeight: FontWeight.w700,
                              fontSize: 18.5,
                              color: p.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sec.body,
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontSize: 16,
                              height: 1.52,
                              color: p.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        if (widget.docType == LegalDocType.aboutCredits)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: TouchLink(
                              onTap: () => context.push(
                                '/legal',
                                extra: LegalDocType.openSourceLicenses,
                              ),
                              child: Text(
                                isId
                                    ? 'Pemberitahuan Pihak Ketiga & Lisensi Open-Source ->'
                                    : 'Third-Party & Open-Source Notices ->',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 15,
                                  color: p.accentSecondary,
                                ),
                              ),
                            ),
                          ),
                        if (widget.docType == LegalDocType.openSourceLicenses)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: OutlinedButton(
                              onPressed: () => showLicensePage(
                                context: context,
                                applicationName: 'Da Vinci Sense',
                                applicationVersion: _appVersion,
                                applicationLegalese:
                                    'Copyright (c) 2026 $_studioName. All Rights Reserved.',
                              ),
                              child: Text(
                                isId
                                    ? 'Lihat Teks Lisensi Lengkap Paket Flutter'
                                    : 'View Verbatim Flutter Package Licenses',
                              ),
                            ),
                          ),
                        if (widget.docType == LegalDocType.supportFaq ||
                            widget.docType == LegalDocType.privacyPolicy ||
                            widget.docType == LegalDocType.termsOfService)
                          ManuscriptCard(
                            palette: p,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isId
                                      ? 'KONTAK RESMI PENGEMBANG'
                                      : 'OFFICIAL DEVELOPER CONTACT',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$_studioName · $_supportEmail',
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 17,
                                    color: p.inkPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TouchLink(
                                  onTap: () => _copySupportEmail(isId),
                                  child: Text(
                                    isId
                                        ? 'Salin Alamat Email ->'
                                        : 'Copy Email Address ->',
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 15.5,
                                      color: p.accentSecondary,
                                    ),
                                  ),
                                ),
                                if (_copiedNotice != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    _copiedNotice!,
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 13.5,
                                      color: p.stateCorrect,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        Text(
                          'Copyright (c) 2026 $_studioName. All Rights Reserved.',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 13.5,
                            color: p.inkSecondary,
                          ),
                        ),
                      ],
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

  String _eyebrow(LegalDocType type, bool isId) {
    switch (type) {
      case LegalDocType.privacyPolicy:
        return isId ? 'DOKUMEN PRIVASI' : 'PRIVACY DOCUMENT';
      case LegalDocType.termsOfService:
        return isId ? 'KETENTUAN LAYANAN' : 'LEGAL TERMS';
      case LegalDocType.aboutCredits:
        return 'COLOPHON · v$_appVersion';
      case LegalDocType.openSourceLicenses:
        return isId ? 'LISENSI & ATRIBUSI' : 'ATTRIBUTIONS';
      case LegalDocType.supportFaq:
        return isId ? 'DUKUNGAN & FAQ' : 'SUPPORT & FAQ';
    }
  }

  String _title(LegalDocType type, bool isId) {
    switch (type) {
      case LegalDocType.privacyPolicy:
        return isId ? 'Kebijakan Privasi' : 'Privacy Policy';
      case LegalDocType.termsOfService:
        return isId ? 'Ketentuan Layanan (EULA)' : 'Terms of Service (EULA)';
      case LegalDocType.aboutCredits:
        return isId ? 'Tentang & Kredit' : 'About & Credits';
      case LegalDocType.openSourceLicenses:
        return isId ? 'Lisensi Open-Source' : 'Open-Source Licenses';
      case LegalDocType.supportFaq:
        return isId ? 'Bantuan & Dukungan' : 'Support & FAQ';
    }
  }

  String _subtitle(LegalDocType type, bool isId) {
    switch (type) {
      case LegalDocType.privacyPolicy:
        return isId
            ? 'Berlaku efektif $_effectiveDateId · Diterbitkan oleh $_studioName'
            : 'Effective $_effectiveDateEn · Published by $_studioName';
      case LegalDocType.termsOfService:
        return isId
            ? 'Perjanjian Lisensi Pengguna Akhir · $_studioName'
            : 'End User License Agreement · $_studioName';
      case LegalDocType.aboutCredits:
        return isId
            ? 'Da Vinci Sense v$_appVersion · Dikembangkan oleh $_studioName'
            : 'Da Vinci Sense v$_appVersion · Crafted by $_studioName';
      case LegalDocType.openSourceLicenses:
        return isId
            ? 'Perangkat lunak pihak ketiga dan atribusi tipografi'
            : 'Third-party software packages and typography attributions';
      case LegalDocType.supportFaq:
        return isId
            ? 'Panduan penggunaan offline, pembelian, dan kontak $_studioName'
            : 'Offline play guide, purchases, and $_studioName support';
    }
  }

  List<_LegalSection> _sections(LegalDocType type, bool isId) {
    switch (type) {
      case LegalDocType.privacyPolicy:
        return isId ? _privacyId : _privacyEn;
      case LegalDocType.termsOfService:
        return isId ? _termsId : _termsEn;
      case LegalDocType.aboutCredits:
        return isId ? _aboutId : _aboutEn;
      case LegalDocType.openSourceLicenses:
        return isId ? _licensesId : _licensesEn;
      case LegalDocType.supportFaq:
        return isId ? _supportId : _supportEn;
    }
  }

  static const List<_LegalSection> _privacyEn = [
    _LegalSection(
      heading: '1. Scope & Publisher Identity',
      body:
          'This Privacy Policy explains how $_studioName ("we", "our", or "us") handles information when you use the mobile application Da Vinci Sense (the "Application"). By installing or using the Application, you acknowledge the practices described in this document.',
    ),
    _LegalSection(
      heading: '2. Offline-First Local Storage Architecture',
      body: 'Da Vinci Sense is engineered as a 100% offline-first singleplayer experience with no dedicated game servers and no mandatory user accounts or logins. All gameplay records — including Chronicle progress, Codex frontiers, Insight wallet ledger, Knowledge XP, Collectible Seals, procedural history, and Geometria Mentis qualitative snapshots — are stored strictly on your device inside a local SQLite database and standard device preferences.',
    ),
    _LegalSection(
      heading: '3. Zero PII & Non-Psychometric Commitment',
      body: 'We do not require or collect Personally Identifiable Information (PII) such as your legal name, email address, phone number, precise geolocation, contacts, or personal photos. Internal Geometria Mentis qualitative signals remain strictly local on your device, are never transmitted to external servers, and are never represented as numerical IQ scores, clinical diagnostics, or public rankings.',
    ),
    _LegalSection(
      heading: '4. Local Export & Device Media Access',
      body: 'When you explicitly tap "Save" or "Share" on a Keepsake Portrait card or Personal Mind Portrait PDF, the Application renders the image or PDF locally on your device and saves it to your standard Pictures or Downloads directory via the operating system MediaStore API, or hands it to the native OS Share Sheet. We never upload your exported images or PDFs to any server.',
    ),
    _LegalSection(
      heading: '5. Optional Third-Party Services (Ads, Billing & Diagnostics)',
      body: 'Network access is used strictly on an optional basis when enabled for: (a) Advertising & Consent Management (Google AdMob and Google User Messaging Platform / UMP, or Apple App Tracking Transparency on iOS) to present capped interstitials and opt-in rewarded ads; (b) Platform In-App Purchases processed directly by Google Play Billing or Apple App Store — we never receive or store your credit card or payment credentials; and (c) Consent-aware crash diagnostics (such as Firebase Crashlytics) strictly excluding PII and purchase tokens. You may play the core game offline without granting advertising consent.',
    ),
    _LegalSection(
      heading: '6. Children\'s Privacy',
      body:
          'Da Vinci Sense is designed for a general intellectual puzzle audience and does not knowingly collect personal data from children under 13 (or the applicable age of digital consent in your jurisdiction). If you believe personal data was inadvertently provided through a support inquiry, please contact us at $_supportEmail for immediate deletion.',
    ),
    _LegalSection(
      heading: '7. Data Retention, Deletion & Your Rights',
      body:
          'Because gameplay data resides solely on your device, you have full, immediate control over retention and deletion. You may permanently erase all local gameplay progress at any time via Settings -> Reset Progress, or by uninstalling the Application. Users in the EEA, UK, California (CCPA/CPRA), Indonesia (UU PDP), and other jurisdictions may also exercise consent withdrawal and privacy inquiries by contacting $_supportEmail.',
    ),
    _LegalSection(
      heading: '8. Policy Updates & Contact',
      body:
          'We may update this Privacy Policy to reflect new features or regulatory requirements. Material revisions will update the Effective Date above. For privacy questions or data requests, contact $_studioName at $_supportEmail.',
    ),
  ];

  static const List<_LegalSection> _privacyId = [
    _LegalSection(
      heading: '1. Ruang Lingkup & Identitas Penerbit',
      body:
          'Kebijakan Privasi ini menjelaskan bagaimana $_studioName ("kami") menangani informasi saat Anda menggunakan aplikasi mobile Da Vinci Sense ("Aplikasi"). Dengan memasang atau menggunakan Aplikasi, Anda menyetujui praktik yang dijelaskan dalam dokumen ini.',
    ),
    _LegalSection(
      heading: '2. Arsitektur Penyimpanan Lokal Offline-First',
      body: 'Da Vinci Sense dirancang sebagai pengalaman singleplayer 100% offline-first tanpa server game khusus dan tanpa kewajiban akun atau login. Seluruh data permainan — termasuk progres Chronicle, batas Codex, saldo & riwayat Insight, Knowledge XP, Segel Koleksi, riwayat prosedural, dan potret kualitatif Geometria Mentis — disimpan sepenuhnya secara lokal di perangkat Anda melalui database SQLite dan preferensi perangkat standar.',
    ),
    _LegalSection(
      heading: '3. Komitmen Tanpa PII & Non-Psikometrik',
      body: 'Kami tidak meminta maupun mengumpulkan Informasi Identitas Pribadi (PII) seperti nama lengkap, alamat email, nomor telepon, lokasi presisi, kontak, atau foto pribadi. Sinyal kualitatif Geometria Mentis hanya diproses secara lokal di perangkat Anda, tidak pernah dikirim ke server eksternal, serta tidak pernah disajikan sebagai skor IQ numerik, diagnosis klinis, maupun peringkat publik.',
    ),
    _LegalSection(
      heading: '4. Ekspor Lokal & Akses Media Perangkat',
      body: 'Saat Anda secara sadar mengetuk tombol "Simpan" atau "Bagikan" pada kartu Keepsake Portrait atau PDF Personal Mind Portrait, Aplikasi merender gambar atau dokumen PDF secara lokal dan menyimpannya ke folder Pictures atau Downloads melalui MediaStore API sistem operasi, atau meneruskannya ke Share Sheet bawaan perangkat. Kami tidak pernah mengunggah file hasil ekspor Anda ke server mana pun.',
    ),
    _LegalSection(
      heading:
          '5. Layanan Pihak Ketiga Opsional (Iklan, Pembayaran & Diagnostik)',
      body: 'Koneksi internet hanya digunakan secara opsional bila aktif untuk: (a) Iklan & Manajemen Persetujuan (Google AdMob dan Google UMP, atau Apple App Tracking Transparency di iOS) untuk menampilkan iklan interstitial terbatas dan iklan berhadiah sukarela; (b) Pembelian Dalam Aplikasi (IAP) yang diproses langsung oleh Google Play Billing atau Apple App Store — kami tidak pernah melihat atau menyimpan data kartu pembayaran Anda; serta (c) Diagnostik crash berbasis persetujuan tanpa PII dan tanpa token pembelian. Permainan inti tetap dapat dimainkan sepenuhnya offline.',
    ),
    _LegalSection(
      heading: '6. Privasi Anak',
      body:
          'Da Vinci Sense ditujukan bagi audiens teka-teki umum dan tidak secara sadar mengumpulkan data pribadi dari anak di bawah usia 13 tahun (atau batas usia persetujuan digital yang berlaku di yurisdiksi Anda). Jika ada data yang terkirim secara tidak sengaja melalui email dukungan, hubungi $_supportEmail untuk penghapusan segera.',
    ),
    _LegalSection(
      heading: '7. Retensi, Penghapusan Data, & Hak Pengguna',
      body:
          'Karena data permainan tersimpan secara lokal di perangkat Anda, Anda memegang kendali penuh atas penghapusan data kapan saja melalui menu Pengaturan -> Atur Ulang Progres, atau dengan menghapus instalasi Aplikasi. Pengguna di Indonesia (UU PDP), EEA/UK (GDPR), California (CCPA), dan wilayah lain dapat menyampaikan permintaan privasi melalui $_supportEmail.',
    ),
    _LegalSection(
      heading: '8. Pembaruan Kebijakan & Kontak',
      body:
          'Kami dapat memperbarui Kebijakan Privasi ini sesuai perkembangan fitur atau regulasi. Perubahan penting akan memperbarui Tanggal Berlaku di atas. Untuk pertanyaan privasi, hubungi $_studioName di $_supportEmail.',
    ),
  ];

  static const List<_LegalSection> _termsEn = [
    _LegalSection(
      heading: '1. Acceptance & End User License',
      body:
          'These Terms of Service constitute a legal agreement between you and $_studioName governing your use of Da Vinci Sense. Subject to your compliance with these Terms, $_studioName grants you a limited, non-exclusive, non-transferable, revocable license to download and use the Application for personal, non-commercial entertainment on compatible devices.',
    ),
    _LegalSection(
      heading: '2. Intellectual Property',
      body:
          'All artwork, visual puzzle designs, procedural algorithms, SVG symbols, Renaissance manuscript copy, audio compositions, UI layouts, and source code within Da Vinci Sense are the exclusive intellectual property of $_studioName or its licensors, protected by applicable copyright and intellectual property laws.',
    ),
    _LegalSection(
      heading: '3. Virtual Currency ("Insight") & Gameplay Economy',
      body:
          'The Application includes an in-game utility balance called "Insight" earned through gameplay or optional rewarded advertisements. Insight has zero real-world monetary value, cannot be redeemed for cash, and cannot be transferred or traded outside the Application. $_studioName reserves the right to balance gameplay rewards and utility costs to preserve fair game design.',
    ),
    _LegalSection(
      heading: '4. In-App Purchases, Pricing & Refunds',
      body: 'Optional non-consumable digital items — including Atelier palettes, Collector\'s Folios, Silence of the Atelier (ad removal), Personal Mind Portrait PDF, and The Collector\'s Edition bundle — are processed securely by Google Play or the Apple App Store. All billing, taxes, and refund requests are governed by the respective store\'s refund policies.',
    ),
    _LegalSection(
      heading: '5. Restoring Purchases',
      body: 'Eligible non-consumable purchases linked to your Google Play or Apple ID may be restored on compatible devices using the "Restore Previous Purchases" action in The Patronage screen.',
    ),
    _LegalSection(
      heading: '6. Prohibited Conduct',
      body: 'You agree not to reverse-engineer, decompile, tamper with local billing entitlements, distribute unauthorized modified builds, or use automated tools to exploit advertising or monetization mechanisms.',
    ),
    _LegalSection(
      heading: '7. Disclaimer & Limitation of Liability',
      body:
          'Da Vinci Sense is provided "AS IS" and "AS AVAILABLE" without warranties of any kind. Geometria Mentis is an artistic, qualitative reflection of gameplay style and is expressly not a scientific, clinical, or IQ assessment. To the fullest extent permitted by law, $_studioName shall not be liable for indirect, incidental, or consequential damages arising from use of the Application.',
    ),
    _LegalSection(
      heading: '8. Contact & Amendments',
      body:
          '$_studioName may revise these Terms periodically. Continued use of the Application following an update signifies acceptance of the revised Terms. Questions may be directed to $_supportEmail.',
    ),
  ];

  static const List<_LegalSection> _termsId = [
    _LegalSection(
      heading: '1. Persetujuan & Lisensi Pengguna Akhir',
      body:
          'Ketentuan Layanan ini merupakan perjanjian hukum antara Anda dan $_studioName terkait penggunaan Da Vinci Sense. $_studioName memberikan lisensi terbatas, non-eksklusif, tidak dapat dipindahtangankan, dan dapat dicabut untuk mengunduh serta menggunakan Aplikasi bagi hiburan pribadi non-komersial pada perangkat yang kompatibel.',
    ),
    _LegalSection(
      heading: '2. Hak Kekayaan Intelektual',
      body:
          'Seluruh karya visual, desain teka-teki, algoritma prosedural, simbol SVG, naskah manuskrip, komposisi audio, tata letak antarmuka, dan kode sumber di dalam Da Vinci Sense merupakan kekayaan intelektual milik $_studioName atau pemberi lisensinya yang dilindungi undang-undang hak cipta.',
    ),
    _LegalSection(
      heading: '3. Mata Uang Virtual ("Insight") & Ekonomi Permainan',
      body:
          'Aplikasi menyediakan saldo utilitas dalam game bernama "Insight" yang diperoleh dari permainan atau iklan berhadiah sukarela. Insight tidak memiliki nilai uang tunai di dunia nyata, tidak dapat diuangkan, dan tidak dapat dipindahtangankan ke luar Aplikasi. $_studioName berhak menyesuaikan keseimbangan ekonomi demi keadilan permainan.',
    ),
    _LegalSection(
      heading: '4. Pembelian Dalam Aplikasi (IAP) & Pengembalian Dana',
      body: 'Item digital opsional non-konsumabel — termasuk palet The Atelier, Collector\'s Folios, Silence of the Atelier (bebas iklan), Personal Mind Portrait PDF, dan paket Collector\'s Edition — diproses secara aman oleh Google Play atau Apple App Store. Seluruh penagihan, pajak, dan permintaan pengembalian dana tunduk pada kebijakan resmi toko aplikasi terkait.',
    ),
    _LegalSection(
      heading: '5. Pemulihan Pembelian',
      body: 'Pembelian non-konsumabel yang tertaut pada akun Google Play atau Apple ID Anda dapat dipulihkan pada perangkat yang kompatibel melalui tombol "Pulihkan Pembelian Sebelumnya" di layar The Patronage.',
    ),
    _LegalSection(
      heading: '6. Tindakan yang Dilarang',
      body: 'Anda setuju untuk tidak melakukan rekayasa balik (reverse-engineering), dekompilasi, manipulasi hak pembelian lokal, mendistribusikan versi modifikasi tidak resmi, atau mengeksploitasi sistem iklan secara otomatis.',
    ),
    _LegalSection(
      heading: '7. Penafian & Batasan Tanggung Jawab',
      body:
          'Da Vinci Sense disediakan "SEBAGAIMANA ADANYA" tanpa jaminan tersurat maupun tersirat. Geometria Mentis adalah refleksi artistik kualitatif atas gaya bermain dan secara tegas bukan tes psikometrik, medis, ataupun pengukur IQ. Sejauh diizinkan hukum, $_studioName tidak bertanggung jawab atas kerugian tidak langsung atau insidental akibat penggunaan Aplikasi.',
    ),
    _LegalSection(
      heading: '8. Kontak & Perubahan Ketentuan',
      body:
          '$_studioName dapat memperbarui Ketentuan ini sewaktu-waktu. Penggunaan Aplikasi secara berkelanjutan menandakan persetujuan Anda terhadap versi terbaru. Hubungi kami di $_supportEmail untuk pertanyaan lebih lanjut.',
    ),
  ];

  static const List<_LegalSection> _aboutEn = [
    _LegalSection(
      heading: 'Product & Edition',
      body:
          'Da Vinci Sense — Version $_appVersion\nPublished & Engineered by $_studioName\nTagline: Observe. Think. Discover.\nPhilosophy: Finite Story. Infinite Knowledge. Equal Minds.',
    ),
    _LegalSection(
      heading: 'Design Philosophy',
      body: 'Inspired by Florentine Renaissance notebooks and Vitruvian geometric inquiry, Da Vinci Sense invites calm visual deduction without frantic timers or intrusive clutter. Every study is crafted around nine foundational visual primitives — geometry, letters, numbers, color & pattern, typography, symbols, graphs, scales, and rhythm — playable with accessible 1–2 tap controls.',
    ),
    _LegalSection(
      heading: 'Scope of the Manuscript',
      body: '• Chronicle: 3 Acts, 21 Sequential Codices, and 1,050 Story Experiments.\n• Procedural Sense Engine: 27 deterministic, unique-solution-verified templates across all 9 primitives.\n• Infinitum: Zen Mode, Endless Ascent, Brain Madness, 9 Primitive Mastery Trials, Final Enigma (3 Stages), and Offline Challenge Codes.\n• Geometria Mentis: 24 strictly equal qualitative mind personalities with offline Keepsake & A4 PDF Portrait export.\n• The Atelier: 24 handcrafted paper-and-ink color palettes.',
    ),
    _LegalSection(
      heading: 'Studio Credits',
      body:
          'Creative Direction, Game Design & Architecture: $_studioName\nSense Engine & Flutter Engineering: $_studioName\nVisual Minimalism, Sacred Geometry & Typography: $_studioName\nSoundscape & Renaissance Acoustic Direction: $_studioName\nLocalization (English & Bahasa Indonesia): $_studioName',
    ),
    _LegalSection(
      heading: 'Support & Correspondence',
      body:
          'For press inquiries, feedback, bug reports, or purchase assistance, write to $_studioName at $_supportEmail.',
    ),
  ];

  static const List<_LegalSection> _aboutId = [
    _LegalSection(
      heading: 'Produk & Edisi',
      body:
          'Da Vinci Sense — Versi $_appVersion\nDiterbitkan & Dikembangkan oleh $_studioName\nSemboyan: Amati. Pikirkan. Temukan.\nFilosofi: Kisah Terbatas. Pengetahuan Tak Terbatas. Pikiran yang Setara.',
    ),
    _LegalSection(
      heading: 'Filosofi Desain',
      body: 'Terinspirasi dari buku catatan Renaisans Firenze dan studi geometri Vitruvian, Da Vinci Sense menghadirkan ruang deduksi visual yang tenang tanpa batas waktu paksa. Setiap eksperimen dibangun di atas sembilan primitif visual — geometri, huruf, angka, warna & pola, tipografi, simbol, graf roda gigi, timbangan, dan irama — dengan kontrol 1–2 ketukan yang inklusif.',
    ),
    _LegalSection(
      heading: 'Cakupan Manuskrip',
      body: '• Chronicle: 3 Babak, 21 Codex Berurutan, dan 1.050 Eksperimen Cerita.\n• Sense Engine Prosedural: 27 template deterministik terverifikasi solusi tunggal lintas 9 primitif.\n• Infinitum: Mode Zen, Endless Ascent, Brain Madness, 9 Ujian Penguasaan Primitif, Final Enigma (3 Tahap), dan Kode Tantangan Offline.\n• Geometria Mentis: 24 kepribadian pikiran kualitatif yang setara dengan ekspor Keepsake PNG & PDF A4 offline.\n• The Atelier: 24 palet kertas dan tinta kuratorial.',
    ),
    _LegalSection(
      heading: 'Kredit Studio',
      body:
          'Arahan Kreatif, Desain Game & Arsitektur: $_studioName\nRekayasa Sense Engine & Flutter: $_studioName\nMinimalisme Visual, Geometri Sakral & Tipografi: $_studioName\nLanskap Audio & Arahan Akustik Renaisans: $_studioName\nLokalisasi (Bahasa Inggris & Bahasa Indonesia): $_studioName',
    ),
    _LegalSection(
      heading: 'Dukungan & Korespondensi',
      body:
          'Untuk masukan, laporan bug, pers, atau bantuan pembelian, hubungi $_studioName melalui $_supportEmail.',
    ),
  ];

  static const List<_LegalSection> _licensesEn = [
    _LegalSection(
      heading: 'Typography Attribution',
      body: 'Cormorant Garamond — Designed by Christian Thalmann (Catharsis Fonts). Licensed under the SIL Open Font License, Version 1.1 (OFL-1.1).',
    ),
    _LegalSection(
      heading: 'Core Framework & Dart Packages',
      body: '• Flutter SDK (Google LLC) — BSD 3-Clause License\n• flutter_riverpod — MIT License\n• go_router — BSD 3-Clause License\n• drift & drift_flutter — MIT License\n• sqlite3_flutter_libs — MIT License\n• audioplayers — MIT License\n• flutter_svg — MIT License\n• shared_preferences — BSD 3-Clause License\n• crypto & intl — BSD 3-Clause License',
    ),
    _LegalSection(
      heading: 'Verbatim License Texts',
      body: 'Tap the button below to inspect the complete verbatim copyright notices and license texts bundled with every Flutter and Dart package used in this build.',
    ),
  ];

  static const List<_LegalSection> _licensesId = [
    _LegalSection(
      heading: 'Atribusi Tipografi',
      body: 'Cormorant Garamond — Dirancang oleh Christian Thalmann (Catharsis Fonts). Dilisensikan di bawah SIL Open Font License, Versi 1.1 (OFL-1.1).',
    ),
    _LegalSection(
      heading: 'Kerangka Kerja Inti & Paket Dart',
      body: '• Flutter SDK (Google LLC) — Lisensi BSD 3-Clause\n• flutter_riverpod — Lisensi MIT\n• go_router — Lisensi BSD 3-Clause\n• drift & drift_flutter — Lisensi MIT\n• sqlite3_flutter_libs — Lisensi MIT\n• audioplayers — Lisensi MIT\n• flutter_svg — Lisensi MIT\n• shared_preferences — Lisensi BSD 3-Clause\n• crypto & intl — Lisensi BSD 3-Clause',
    ),
    _LegalSection(
      heading: 'Teks Lisensi Lengkap',
      body: 'Ketuk tombol di bawah untuk melihat seluruh teks lisensi asli dari setiap paket Flutter dan Dart yang disertakan dalam aplikasi ini.',
    ),
  ];

  static const List<_LegalSection> _supportEn = [
    _LegalSection(
      heading: 'Does Da Vinci Sense require an internet connection?',
      body: 'No. Chronicle, Quick Play, Infinitum, Mastery Trials, Archive, Compendium, My Mind, Keepsake export, Mind Portrait PDF, and Challenge Codes all operate 100% offline on your device.',
    ),
    _LegalSection(
      heading: 'How do Insight, Daily Free Hint, and penalties work?',
      body: 'Solving a study on your first attempt awards +5 Insight (+3 on 2nd, +1 on 3rd). Your first wrong attempt is free; starting from the 2nd wrong attempt, 2 Insight is deducted (never below 0, and Zen Mode has zero deduction). You receive 1 Free Hint every UTC day; additional hints cost 25 Insight and skips cost 60 Insight. Procedural modes award up to 30 Insight per UTC day.',
    ),
    _LegalSection(
      heading: 'How does Geometria Mentis determine my Mind Personality?',
      body: 'Your qualitative identity awakens as you solve studies across Chronicle and Infinitum and reveals once sufficient balanced evidence is observed across all 8 dimensions. All 24 personalities are strictly equal — there are no numeric scores or rankings.',
    ),
    _LegalSection(
      heading: 'How do I restore purchases or reset progress?',
      body: 'To restore eligible non-consumable purchases on a new device, open The Patronage (tap your Insight balance on the Atelier screen) and tap "Restore Previous Purchases". To start fresh, open Settings -> Reset Progress (owned themes and purchases remain safe).',
    ),
  ];

  static const List<_LegalSection> _supportId = [
    _LegalSection(
      heading: 'Apakah Da Vinci Sense membutuhkan koneksi internet?',
      body: 'Tidak. Chronicle, Quick Play, Infinitum, Mastery Trials, Archive, Compendium, My Mind, ekspor Keepsake PNG, PDF Mind Portrait, dan Kode Tantangan berjalan 100% offline di perangkat Anda.',
    ),
    _LegalSection(
      heading: 'Bagaimana cara kerja Insight, Hint gratis, dan penalti?',
      body: 'Menjawab benar pada percobaan ke-1 memberi +5 Insight (+3 pada ke-2, +1 pada ke-3). Kesalahan pertama gratis; mulai kesalahan ke-2 saldo berkurang 2 Insight (mentok di 0, dan Mode Zen bebas penalti). Anda mendapat 1x Hint Gratis setiap hari UTC; Hint berikutnya 25 Insight dan Skip 60 Insight. Mode prosedural memberi hingga 30 Insight per hari UTC.',
    ),
    _LegalSection(
      heading:
          'Bagaimana Geometria Mentis menentukan Kepribadian Pikiran saya?',
      body: 'Identitas kualitatif Anda tumbuh seiring eksperimen yang diselesaikan di Chronicle dan Infinitum, lalu terungkap setelah bukti seimbang terkumpul di 8 dimensi. Seluruh 24 kepribadian setara tanpa skor numerik atau peringkat.',
    ),
    _LegalSection(
      heading: 'Bagaimana cara memulihkan pembelian atau mengulang progres?',
      body: 'Untuk memulihkan pembelian non-konsumabel di perangkat baru, buka The Patronage (ketuk saldo Insight di layar Atelier) lalu pilih "Pulihkan Pembelian Sebelumnya". Untuk memulai ulang cerita, buka Pengaturan -> Atur Ulang Progres (tema & pembelian Anda tetap aman).',
    ),
  ];
}
