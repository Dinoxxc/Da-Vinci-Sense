import '../theme/app_theme.dart';

/// Central verified registry of all bundled visual SVG assets.
class DvsAssets {
  static const List<String> knowledgeSeals = [
    'assets/symbols/knowledge_seals/seal_k01_curiositas.svg',
    'assets/symbols/knowledge_seals/seal_k02_observatio.svg',
    'assets/symbols/knowledge_seals/seal_k03_forma.svg',
    'assets/symbols/knowledge_seals/seal_k04_numerus.svg',
    'assets/symbols/knowledge_seals/seal_k05_littera.svg',
    'assets/symbols/knowledge_seals/seal_k06_chroma.svg',
    'assets/symbols/knowledge_seals/seal_k07_memoria.svg',
    'assets/symbols/knowledge_seals/seal_k08_logica.svg',
    'assets/symbols/knowledge_seals/seal_k09_symmetria.svg',
    'assets/symbols/knowledge_seals/seal_k10_perspectiva.svg',
    'assets/symbols/knowledge_seals/seal_k11_proportio.svg',
    'assets/symbols/knowledge_seals/seal_k12_occultatio.svg',
    'assets/symbols/knowledge_seals/seal_k13_illusio.svg',
    'assets/symbols/knowledge_seals/seal_k14_aenigma.svg',
    'assets/symbols/knowledge_seals/seal_k15_paradoxum.svg',
    'assets/symbols/knowledge_seals/seal_k16_intuitio.svg',
    'assets/symbols/knowledge_seals/seal_k17_abstractio.svg',
    'assets/symbols/knowledge_seals/seal_k18_ingenium.svg',
    'assets/symbols/knowledge_seals/seal_k19_chaos.svg',
    'assets/symbols/knowledge_seals/seal_k20_mysterium.svg',
    'assets/symbols/knowledge_seals/seal_k21_infinitum.svg',
  ];

  static const Map<String, String> mindPersonalities = {
    'D01': 'assets/symbols/mind_personalities/mind_d01_the_logician.svg',
    'D02': 'assets/symbols/mind_personalities/mind_d02_the_philosopher.svg',
    'D03': 'assets/symbols/mind_personalities/mind_d03_the_strategist.svg',
    'D04': 'assets/symbols/mind_personalities/mind_d04_the_historian.svg',
    'D05': 'assets/symbols/mind_personalities/mind_d05_the_storyteller.svg',
    'D06': 'assets/symbols/mind_personalities/mind_d06_the_archivist.svg',
    'D07': 'assets/symbols/mind_personalities/mind_d07_the_oracle.svg',
    'D08': 'assets/symbols/mind_personalities/mind_d08_the_visionary.svg',
    'D09': 'assets/symbols/mind_personalities/mind_d09_the_seeker.svg',
    'D10': 'assets/symbols/mind_personalities/mind_d10_the_engineer.svg',
    'D11': 'assets/symbols/mind_personalities/mind_d11_the_artisan.svg',
    'D12': 'assets/symbols/mind_personalities/mind_d12_the_perfectionist.svg',
    'D13': 'assets/symbols/mind_personalities/mind_d13_the_inventor.svg',
    'D14': 'assets/symbols/mind_personalities/mind_d14_the_artist.svg',
    'D15': 'assets/symbols/mind_personalities/mind_d15_the_composer.svg',
    'D16': 'assets/symbols/mind_personalities/mind_d16_the_analyst.svg',
    'D17': 'assets/symbols/mind_personalities/mind_d17_the_illusionist.svg',
    'D18': 'assets/symbols/mind_personalities/mind_d18_the_observer.svg',
    'D19': 'assets/symbols/mind_personalities/mind_d19_the_mathematician.svg',
    'D20': 'assets/symbols/mind_personalities/mind_d20_the_alchemist.svg',
    'D21': 'assets/symbols/mind_personalities/mind_d21_the_calculator.svg',
    'D22': 'assets/symbols/mind_personalities/mind_d22_the_architect.svg',
    'D23': 'assets/symbols/mind_personalities/mind_d23_the_cartographer.svg',
    'D24': 'assets/symbols/mind_personalities/mind_d24_the_sculptor.svg',
  };

  static const Map<AppThemeMode, String> atelierThemes = {
    AppThemeMode.renaissance: 'assets/themes/theme_01_renaissance.svg',
    AppThemeMode.nocturne: 'assets/themes/theme_02_nocturne.svg',
    AppThemeMode.monochrome: 'assets/themes/theme_03_monochrome.svg',
    AppThemeMode.blueprint: 'assets/themes/theme_04_blueprint.svg',
    AppThemeMode.imperium: 'assets/themes/theme_05_imperium.svg',
    AppThemeMode.jade: 'assets/themes/theme_06_jade.svg',
    AppThemeMode.amethyst: 'assets/themes/theme_07_amethyst.svg',
    AppThemeMode.obsidian: 'assets/themes/theme_08_obsidian.svg',
    AppThemeMode.aureum: 'assets/themes/theme_09_aureum.svg',
  };

  static const List<String> folioCovers = [
    'assets/covers/cover_01_the_mirror_manuscript.svg',
    'assets/covers/cover_02_the_forbidden_numbers.svg',
    'assets/covers/cover_03_the_chamber_of_paradox.svg',
    'assets/covers/cover_04_the_geometry_of_chaos.svg',
    'assets/covers/cover_05_the_silent_alphabet.svg',
    'assets/covers/cover_06_the_infinite_mind.svg',
  ];

  static const Map<String, String> infinitumModes = {
    'zen': 'assets/symbols/modes/mode_zen.svg',
    'endless': 'assets/symbols/modes/mode_endless.svg',
    'madness': 'assets/symbols/modes/mode_madness.svg',
    'trials': 'assets/symbols/modes/mode_trials.svg',
  };

  static const List<String> masteryTrials = [
    'assets/symbols/trials/trial_01_geometry.svg',
    'assets/symbols/trials/trial_02_letters.svg',
    'assets/symbols/trials/trial_03_numbers.svg',
    'assets/symbols/trials/trial_04_color.svg',
    'assets/symbols/trials/trial_05_typography.svg',
    'assets/symbols/trials/trial_06_symbols.svg',
    'assets/symbols/trials/trial_07_graphs.svg',
    'assets/symbols/trials/trial_08_scales.svg',
    'assets/symbols/trials/trial_09_rhythm.svg',
  ];

  static const String florentineEngravingBg =
      'assets/textures/florentine_engraving_bg.svg';

  static const String enigmaSeal =
      'assets/symbols/act_and_enigma/seal_enigma_final.svg';

  static String actSealAsset(int act) {
    return switch (act) {
      1 => 'assets/symbols/act_and_enigma/seal_act1_awakening.svg',
      2 => 'assets/symbols/act_and_enigma/seal_act2_enlightenment.svg',
      _ => 'assets/symbols/act_and_enigma/seal_act3_transcendence.svg',
    };
  }

  static String mindPersonalityAsset(String? personalityId) {
    return mindPersonalities[personalityId] ?? 'assets/ui/ui_my_mind.svg';
  }
}
