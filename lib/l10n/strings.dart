/// Interface texts in the five languages of the app.
///
/// Prayer content (mysteries, Via Sacra, guide) lives in JSON files:
/// `assets/data/` (Portuguese) and `assets/i18n/<code>/` (translations).
/// Every simple text is a required constructor argument, so a language that
/// misses one does not compile.
library;

import 'package:flutter/widgets.dart';

import '../data/lumen_settings.dart';

final class S {
  const S({
    required this.code,
    required this.languageName,
    required this.tabHome,
    required this.tabMysteries,
    required this.tabViaSacra,
    required this.tabSettings,
    required this.onboarding,
    required this.skip,
    required this.next,
    required this.start,
    required this.greetingMorning,
    required this.greetingAfternoon,
    required this.greetingEvening,
    required this.weekdays,
    required this.months,
    required this.guide,
    required this.continueSection,
    required this.withTheSaints,
    required this.saintsSubtitle,
    required this.toContemplate,
    required this.fourteenStationsWithJesus,
    required this.todaysMysteries,
    required this.settings,
    required this.textSize,
    required this.textSample,
    required this.theme,
    required this.themeDark,
    required this.themeLight,
    required this.themeAuto,
    required this.language,
    required this.languageAuto,
    required this.showIntro,
    required this.showTutorial,
    required this.contemplateMysteries,
    required this.creditsAndWorks,
    required this.talkOnWhatsApp,
    required this.whatsAppGreeting,
    required this.whatsAppError,
    required this.footer,
    required this.credits,
    required this.anthology,
    required this.texts,
    required this.paintings,
    required this.comingSoon,
    required this.typography,
    required this.fontsLine,
    required this.changeMysteries,
    required this.tapForAnotherJaculatory,
    required this.mysteries,
    required this.today,
    required this.todayTag,
    required this.mysteriesSubtitle,
    required this.guideSubtitle,
    required this.guideEyebrow,
    required this.readFullLetter,
    required this.viaSacraSubtitle,
    required this.fourteenStations,
    required this.prefaceAndReadings,
    required this.viaSacraShort,
    required this.startWithOpeningPrayer,
    required this.openingPrayer,
    required this.closingPrayer,
    required this.preface,
    required this.versicle,
    required this.portugueseOnly,
    required this.tutorialNextWork,
    required this.tutorialThumbnails,
    required this.tutorialNextMystery,
    required this.tutorialChangeMysteries,
    required this.tutorialImmersive,
    required this.tutorialStationSwipe,
    required this.tutorialStationTap,
    required this.tutorialStationPull,
    required this.gotIt,
    required this.skipTutorial,
    required this.tutorialDone,
  });

  /// `pt`, `la`, `it`, `fr` or `es`; also the folder of translated content.
  final String code;
  final String languageName;

  final String tabHome, tabMysteries, tabViaSacra, tabSettings;

  /// Introduction pages: (eyebrow, title, body).
  final List<(String, String, String)> onboarding;
  final String skip, next, start;

  final String greetingMorning, greetingAfternoon, greetingEvening;

  /// Monday first.
  final List<String> weekdays;
  final List<String> months;
  final String guide, continueSection, withTheSaints, saintsSubtitle;
  final String toContemplate, fourteenStationsWithJesus, todaysMysteries;

  final String settings, textSize, textSample, theme;
  final String themeDark, themeLight, themeAuto;
  final String language, languageAuto, showIntro, showTutorial;
  final String contemplateMysteries, creditsAndWorks, talkOnWhatsApp;
  final String whatsAppGreeting, whatsAppError, footer;
  final String credits, anthology, texts, paintings, comingSoon;
  final String typography, fontsLine;

  final String changeMysteries, tapForAnotherJaculatory, mysteries;
  final String today, todayTag, mysteriesSubtitle, guideSubtitle;
  final String guideEyebrow, readFullLetter;

  final String viaSacraSubtitle, fourteenStations, prefaceAndReadings;
  final String viaSacraShort, startWithOpeningPrayer;
  final String openingPrayer, closingPrayer, preface;

  /// ℣/℟ said before each station.
  final String versicle;

  /// Shown above a text that has no translation in this language.
  final String portugueseOnly;

  final String tutorialNextWork, tutorialThumbnails, tutorialNextMystery;
  final String tutorialChangeMysteries, tutorialImmersive;
  final String tutorialStationSwipe, tutorialStationTap, tutorialStationPull;
  final String gotIt, skipTutorial, tutorialDone;

  static const all = [pt, la, it, fr, es];

  static S forCode(String code) =>
      all.firstWhere((s) => s.code == code, orElse: () => pt);

  /// The language chosen in Ajustes, or the phone's when it is one of ours.
  static S of(BuildContext context) =>
      forCode(LumenScope.of(context).resolvedLanguage);

  // ---- Texts with numbers or names -------------------------------------

  String longDate(DateTime d) {
    final w = weekdays[d.weekday - 1], m = months[d.month - 1];
    return switch (code) {
      'la' => '$w, ${d.day} $m',
      'it' || 'fr' => '$w ${d.day} $m',
      'es' => '$w, ${d.day} de $m',
      _ => '$w, ${d.day} de $m',
    };
  }

  /// "IV estação".
  String station(String roman) => switch (code) {
    'la' => 'Statio $roman',
    'it' => '$roman stazione',
    'fr' => 'Station $roman',
    'es' => '$roman estación',
    _ => '$roman estação',
  };

  String stationEyebrow(String roman) => station(roman).toUpperCase();

  String viaSacraAt(String roman) => '$tabViaSacra · ${station(roman)}';

  String continueAt(String roman) => switch (code) {
    'la' => 'Perge a statione $roman',
    'it' => 'Continua dalla $roman stazione',
    'fr' => 'Reprendre à la station $roman',
    'es' => 'Continuar en la $roman estación',
    _ => 'Continuar na $roman estação',
  };

  String continueDot(String roman) => switch (code) {
    'la' => 'Perge · ${station(roman)}',
    'it' => 'Continua · ${station(roman)}',
    'fr' => 'Reprendre · ${station(roman)}',
    'es' => 'Continuar · ${station(roman)}',
    _ => 'Continuar · ${station(roman)}',
  };

  String viaSacraBy(String author) => '$tabViaSacra · $author';

  /// Licence line in the credits, in the app language (CC0 stays CC0).
  String licence(String raw) {
    if (raw.toUpperCase().startsWith('CC')) return raw.split(' [').first;
    return switch (code) {
      'la' => 'Dominium publicum',
      'it' => 'Pubblico dominio',
      'fr' => 'Domaine public',
      'es' => 'Dominio público',
      _ => 'Domínio público',
    };
  }

  /// Heading before the numbered points of a station (São Josemaria).
  String get meditationPoints => switch (code) {
    'la' => 'Puncta meditationis',
    'it' => 'Punti di meditazione',
    'fr' => 'Points de méditation',
    'es' => 'Puntos de meditación',
    _ => 'Pontos de meditação',
  };

  /// Shown once the whole Via Sacra has been prayed.
  String get viaDone => switch (code) {
    'la' => 'Perfecta',
    'it' => 'Conclusa',
    'fr' => 'Terminé',
    'es' => 'Concluida',
    _ => 'Concluída',
  };

  String get prayAgain => switch (code) {
    'la' => 'Iterum ora',
    'it' => 'Prega di nuovo',
    'fr' => 'Prier à nouveau',
    'es' => 'Rezar de nuevo',
    _ => 'Rezar novamente',
  };

  String get finish => switch (code) {
    'la' => 'Perfice',
    'it' => 'Concludi',
    'fr' => 'Terminer',
    'es' => 'Concluir',
    _ => 'Concluir',
  };

  /// "2 DE 5 · MISTÉRIOS GOZOSOS".
  String mysteryOf(int i, int n, String setTitle) {
    final of = switch (code) {
      'la' => 'EX',
      'it' => 'DI',
      'fr' => 'SUR',
      'es' => 'DE',
      _ => 'DE',
    };
    return '$i $of $n · ${setTitle.toUpperCase()}';
  }

  /// "1º mistério".
  String mysteryOrdinal(int n) => switch (code) {
    'la' => 'Mysterium ${_roman(n)}',
    'it' => '$nº mistero',
    'fr' => n == 1 ? '1er mystère' : '${n}e mystère',
    'es' => '$n.º misterio',
    _ => '$nº mistério',
  };

  String mysteryEyebrow(int n) => mysteryOrdinal(n).toUpperCase();

  String saintsEntryEyebrow(String setTitle, int n) =>
      '${setTitle.toUpperCase()} · ${switch (code) {
        'la' => _roman(n),
        'fr' => n == 1 ? '1er' : '${n}e',
        'es' => '$n.º',
        _ => '$nº',
      }}';

  String daysForSet(String setId) => switch ((code, setId)) {
    ('la', 'joyful') => 'Feria secunda et sabbato',
    ('la', 'sorrowful') => 'Feria tertia et sexta',
    ('la', 'luminous') => 'Feria quinta',
    ('la', _) => 'Feria quarta et dominica',
    ('it', 'joyful') => 'Lunedì e sabato',
    ('it', 'sorrowful') => 'Martedì e venerdì',
    ('it', 'luminous') => 'Giovedì',
    ('it', _) => 'Mercoledì e domenica',
    ('fr', 'joyful') => 'Lundi et samedi',
    ('fr', 'sorrowful') => 'Mardi et vendredi',
    ('fr', 'luminous') => 'Jeudi',
    ('fr', _) => 'Mercredi et dimanche',
    ('es', 'joyful') => 'Lunes y sábado',
    ('es', 'sorrowful') => 'Martes y viernes',
    ('es', 'luminous') => 'Jueves',
    ('es', _) => 'Miércoles y domingo',
    (_, 'joyful') => 'Segunda e sábado',
    (_, 'sorrowful') => 'Terça e sexta',
    (_, 'luminous') => 'Quinta-feira',
    _ => 'Quarta e domingo',
  };

  String anthologyCredit(String organizer) => switch (code) {
    'la' =>
      'Collectio a $organizer ordinata. Viae Crucis S. Alfonsi, Newman, '
          'Matris Teresiae, Ernestinae de Champourcin et Fr. Asinello ex hac '
          'collectione sumuntur.',
    'it' =>
      'A cura di $organizer. Le Vie Crucis di sant’Alfonso, Newman, Madre '
          'Teresa, Ernestina de Champourcin e fra Asinello provengono da '
          'questa raccolta.',
    'fr' =>
      'Recueil établi par $organizer. Les chemins de croix de saint Alphonse, '
          'Newman, Mère Teresa, Ernestina de Champourcin et frère Asinello en '
          'sont tirés.',
    'es' =>
      'Organizada por $organizer. Los vía crucis de san Alfonso, Newman, '
          'Madre Teresa, Ernestina de Champourcin y fray Asinello proceden de '
          'esta colección.',
    _ =>
      'Organização do $organizer. As Vias Sacras de Santo Afonso, Newman, '
          'Madre Teresa, Ernestina de Champourcin e Frei Asinello vêm desta '
          'coletânea.',
  };

  String organizedBy(String organizer) => switch (code) {
    'la' => 'cur. $organizer',
    'it' => 'a cura di $organizer',
    'fr' => 'dir. $organizer',
    'es' => 'org. $organizer',
    _ => 'org. $organizer',
  };

  String onInstagram(String handle) => switch (code) {
    'la' => '$handle in Instagram',
    'it' => '$handle su Instagram',
    'es' => '$handle en Instagram',
    'fr' => '$handle sur Instagram',
    _ => '$handle no Instagram',
  };

  String textsToPrepare(int n) => switch (code) {
    'la' => '$n textus ad animum praeparandum',
    'it' => '$n testi per preparare l’anima',
    'fr' => '$n textes pour préparer l’âme',
    'es' => '$n textos para preparar el alma',
    _ => '$n textos para preparar a alma',
  };

  String reading(int i) => switch (code) {
    'la' => 'LECTIO $i',
    'it' => 'LETTURA $i',
    'fr' => 'LECTURE $i',
    'es' => 'LECTURA $i',
    _ => 'LEITURA $i',
  };

  /// "2 de 6" under the tutorial card.
  String tutorialStep(int i, int n) => switch (code) {
    'la' => '$i ex $n',
    'it' => '$i di $n',
    'fr' => '$i sur $n',
    'es' => '$i de $n',
    _ => '$i de $n',
  };

  static String _roman(int n) =>
      const ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'][n -
          1];

  // ---- Languages ---------------------------------------------------------

  static const pt = S(
    code: 'pt',
    languageName: 'Português',
    tabHome: 'Início',
    tabMysteries: 'Mistérios',
    tabViaSacra: 'Via Sacra',
    tabSettings: 'Ajustes',
    onboarding: [
      (
        'BEM-VINDO AO LUMEN',
        'Contemplar a vida de Cristo',
        'Com os olhos de Maria, diante das grandes obras da arte sacra. '
            'Cada dia, os mistérios do dia.',
      ),
      (
        'AS OBRAS',
        'Várias pinturas para cada mistério',
        'Deslize para o lado para mudar de mistério. Toque nas bordas da '
            'tela ou nas miniaturas para ver outras obras. Toque no meio para '
            'ficar só com a imagem.',
      ),
      (
        'JACULATÓRIAS',
        'Uma frase para levar consigo',
        'Toque na jaculatória para ver outra. Guarde uma no coração e '
            'repita-a ao longo do dia.',
      ),
      (
        'VIA SACRA E OS SANTOS',
        'Acompanhar Jesus até o Calvário',
        'Faça a Via Sacra com São Josemaria, o Papa Francisco e outros '
            'santos, e leia o que eles escreveram sobre cada mistério.',
      ),
    ],
    skip: 'Pular',
    next: 'Próximo',
    start: 'Começar',
    greetingMorning: 'Bom dia',
    greetingAfternoon: 'Boa tarde',
    greetingEvening: 'Boa noite',
    weekdays: [
      'Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Quinta-feira', //
      'Sexta-feira', 'Sábado', 'Domingo',
    ],
    months: [
      'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', //
      'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
    ],
    guide: 'Guia',
    continueSection: 'Continuar',
    withTheSaints: 'Com os santos',
    saintsSubtitle: 'Um texto para cada um dos 20 mistérios',
    toContemplate: 'Para contemplar',
    fourteenStationsWithJesus: '14 estações para acompanhar Jesus',
    todaysMysteries: 'MISTÉRIOS DE HOJE',
    settings: 'Ajustes',
    textSize: 'Tamanho do texto',
    textSample: '“Senhor, ensina-nos a rezar.”',
    theme: 'Tema',
    themeDark: 'Escuro',
    themeLight: 'Claro',
    themeAuto: 'Automático',
    language: 'Idioma',
    languageAuto: 'Do aparelho',
    showIntro: 'Ver a introdução',
    showTutorial: 'Como usar (tutorial)',
    contemplateMysteries: 'Contemplar os mistérios',
    creditsAndWorks: 'Créditos e obras',
    talkOnWhatsApp: 'Relatar um problema (WhatsApp)',
    whatsAppGreeting: 'Olá! Encontrei um problema no app Lumen: ',
    whatsAppError: 'Não foi possível abrir o WhatsApp.',
    footer: 'Lumen · contemplar os mistérios de Cristo',
    credits: 'Créditos',
    anthology: 'COLETÂNEA',
    texts: 'TEXTOS',
    paintings: 'PINTURAS',
    comingSoon: 'Em breve.',
    typography: 'TIPOGRAFIA',
    fontsLine:
        'EB Garamond e Inter — SIL Open Font License. Ícones: Fluent UI (MIT).',
    changeMysteries: 'Trocar mistérios',
    tapForAnotherJaculatory: 'toque para outra jaculatória',
    mysteries: 'Mistérios',
    today: 'HOJE',
    todayTag: 'hoje',
    mysteriesSubtitle: 'Contemple a vida de Cristo com os olhos de Maria.',
    guideSubtitle: 'Guia a partir da Rosarium Virginis Mariae',
    guideEyebrow: 'GUIA',
    readFullLetter: 'Ler a carta completa',
    viaSacraSubtitle: 'Acompanhar Jesus até o Calvário, estação por estação.',
    fourteenStations: '14 estações',
    prefaceAndReadings: 'Prefácio e leituras',
    viaSacraShort: 'Via Sacra breve',
    startWithOpeningPrayer: 'Começar pela oração inicial',
    openingPrayer: 'ORAÇÃO INICIAL',
    closingPrayer: 'ORAÇÃO FINAL',
    preface: 'PREFÁCIO',
    versicle:
        '℣ Nós vos adoramos, ó Cristo, e vos bendizemos.\n'
        '℟ Porque pela vossa santa Cruz remistes o mundo.',
    portugueseOnly: 'Este texto está disponível apenas em português.',
    tutorialNextWork:
        'Toque no lado direito da pintura para ver a próxima obra deste '
        'mistério. No lado esquerdo, você volta.',
    tutorialThumbnails:
        'As miniaturas embaixo mostram todas as obras do mistério. Toque '
        'numa delas para ir direto até ela.',
    tutorialNextMystery:
        'Arraste a tela para o lado para passar ao próximo mistério.',
    tutorialChangeMysteries:
        'Para rezar outro conjunto (gozosos, luminosos, dolorosos ou '
        'gloriosos), toque em “Trocar mistérios”.',
    tutorialImmersive:
        'Toque no meio da pintura para esconder os textos e ficar só com a '
        'imagem. Toque de novo para que voltem.',
    tutorialStationSwipe:
        'Arraste a tela para o lado para ir à próxima estação.',
    tutorialStationTap:
        'Toque na pintura para baixar o texto e contemplar a cena inteira. '
        'Toque de novo para ler.',
    tutorialStationPull: 'Puxe o texto para cima para lê-lo em tela cheia.',
    gotIt: 'Entendi',
    skipTutorial: 'Pular tutorial',
    tutorialDone: 'Pronto! Você pode rever este tutorial em Ajustes.',
  );

  static const la = S(
    code: 'la',
    languageName: 'Latina',
    tabHome: 'Initium',
    tabMysteries: 'Mysteria',
    tabViaSacra: 'Via Crucis',
    tabSettings: 'Optiones',
    onboarding: [
      (
        'SALVE IN LUMEN',
        'Vitam Christi contemplari',
        'Oculis Mariae, coram magnis artis sacrae operibus. '
            'Singulis diebus, mysteria diei.',
      ),
      (
        'OPERA',
        'Plures picturae pro singulis mysteriis',
        'In latus trahe ut mysterium mutes. Margines tabulae vel imagines '
            'minores tange ut alia opera videas. Medium tange ut sola imago '
            'maneat.',
      ),
      (
        'IACULATORIAE',
        'Verbum tecum ferendum',
        'Iaculatoriam tange ut aliam videas. Unam in corde serva et per '
            'diem repete.',
      ),
      (
        'VIA CRUCIS ET SANCTI',
        'Iesum ad Calvariam comitari',
        'Viam Crucis cum S. Iosephmaria, Papa Francisco aliisque sanctis '
            'percurre, et lege quae de singulis mysteriis scripserunt.',
      ),
    ],
    skip: 'Omitte',
    next: 'Deinde',
    start: 'Incipe',
    greetingMorning: 'Salve',
    greetingAfternoon: 'Salve',
    greetingEvening: 'Bona nox',
    weekdays: [
      'Feria secunda', 'Feria tertia', 'Feria quarta', 'Feria quinta', //
      'Feria sexta', 'Sabbatum', 'Dominica',
    ],
    months: [
      'Ianuarii', 'Februarii', 'Martii', 'Aprilis', 'Maii', 'Iunii', //
      'Iulii', 'Augusti', 'Septembris', 'Octobris', 'Novembris', 'Decembris',
    ],
    guide: 'Ductus',
    continueSection: 'Perge',
    withTheSaints: 'Cum sanctis',
    saintsSubtitle: 'Textus pro singulis viginti mysteriis',
    toContemplate: 'Ad contemplandum',
    fourteenStationsWithJesus: 'Quattuordecim stationes cum Iesu',
    todaysMysteries: 'MYSTERIA HODIERNA',
    settings: 'Optiones',
    textSize: 'Magnitudo litterarum',
    textSample: '“Domine, doce nos orare.”',
    theme: 'Species',
    themeDark: 'Obscura',
    themeLight: 'Clara',
    themeAuto: 'Automatica',
    language: 'Lingua',
    languageAuto: 'Instrumenti',
    showIntro: 'Introductionem videre',
    showTutorial: 'Quomodo utaris',
    contemplateMysteries: 'Mysteria contemplari',
    creditsAndWorks: 'Auctores et opera',
    talkOnWhatsApp: 'Vitium nuntia (WhatsApp)',
    whatsAppGreeting: 'Salve! In applicatione Lumen vitium inveni: ',
    whatsAppError: 'WhatsApp aperiri non potuit.',
    footer: 'Lumen · mysteria Christi contemplari',
    credits: 'Auctores',
    anthology: 'COLLECTIO',
    texts: 'TEXTUS',
    paintings: 'PICTURAE',
    comingSoon: 'Mox.',
    typography: 'LITTERAE',
    fontsLine:
        'EB Garamond et Inter — SIL Open Font License. Icones: Fluent UI (MIT).',
    changeMysteries: 'Muta mysteria',
    tapForAnotherJaculatory: 'tange ut aliam iaculatoriam videas',
    mysteries: 'Mysteria',
    today: 'HODIE',
    todayTag: 'hodie',
    mysteriesSubtitle: 'Vitam Christi oculis Mariae contemplare.',
    guideSubtitle: 'Ductus ex Rosarium Virginis Mariae',
    guideEyebrow: 'DUCTUS',
    readFullLetter: 'Epistulam integram lege',
    viaSacraSubtitle: 'Iesum ad Calvariam comitari, statione post stationem.',
    fourteenStations: 'XIV stationes',
    prefaceAndReadings: 'Praefatio et lectiones',
    viaSacraShort: 'Via Crucis brevis',
    startWithOpeningPrayer: 'Incipe ab oratione initiali',
    openingPrayer: 'ORATIO INITIALIS',
    closingPrayer: 'ORATIO FINALIS',
    preface: 'PRAEFATIO',
    versicle:
        '℣ Adoramus te, Christe, et benedicimus tibi.\n'
        '℟ Quia per sanctam crucem tuam redemisti mundum.',
    portugueseOnly: 'Hic textus Lusitane tantum praesto est.',
    tutorialNextWork:
        'Dextram picturae partem tange ut sequens opus huius mysterii '
        'videas; sinistram, ut redeas.',
    tutorialThumbnails:
        'Imagines minores infra omnia opera mysterii ostendunt. Unam tange ut '
        'statim ad eam pervenias.',
    tutorialNextMystery:
        'Tabulam in latus trahe ut ad sequens mysterium transeas.',
    tutorialChangeMysteries:
        'Ut aliam seriem ores (gaudiosa, luminosa, dolorosa, gloriosa), '
        'tange “Muta mysteria”.',
    tutorialImmersive:
        'Medium picturae tange ut verba abscondas et sola imago maneat. '
        'Iterum tange ut redeant.',
    tutorialStationSwipe:
        'Tabulam in latus trahe ut ad sequentem stationem transeas.',
    tutorialStationTap:
        'Picturam tange ut textus descendat et totam scaenam contempleris. '
        'Iterum tange ut legas.',
    tutorialStationPull: 'Textum sursum trahe ut tota tabula legas.',
    gotIt: 'Intellexi',
    skipTutorial: 'Omitte',
    tutorialDone:
        'Factum est! Hanc institutionem in Optionibus iterum videre potes.',
  );

  static const it = S(
    code: 'it',
    languageName: 'Italiano',
    tabHome: 'Home',
    tabMysteries: 'Misteri',
    tabViaSacra: 'Via Crucis',
    tabSettings: 'Impostazioni',
    onboarding: [
      (
        'BENVENUTO IN LUMEN',
        'Contemplare la vita di Cristo',
        'Con gli occhi di Maria, davanti alle grandi opere dell’arte sacra. '
            'Ogni giorno, i misteri del giorno.',
      ),
      (
        'LE OPERE',
        'Più dipinti per ogni mistero',
        'Scorri di lato per cambiare mistero. Tocca i bordi dello schermo o '
            'le miniature per vedere altre opere. Tocca al centro per restare '
            'solo con l’immagine.',
      ),
      (
        'GIACULATORIE',
        'Una frase da portare con sé',
        'Tocca la giaculatoria per vederne un’altra. Custodiscine una nel '
            'cuore e ripetila durante la giornata.',
      ),
      (
        'VIA CRUCIS E I SANTI',
        'Accompagnare Gesù fino al Calvario',
        'Fai la Via Crucis con san Josemaría, papa Francesco e altri santi, e '
            'leggi ciò che hanno scritto su ogni mistero.',
      ),
    ],
    skip: 'Salta',
    next: 'Avanti',
    start: 'Inizia',
    greetingMorning: 'Buongiorno',
    greetingAfternoon: 'Buon pomeriggio',
    greetingEvening: 'Buonasera',
    weekdays: [
      'Lunedì', 'Martedì', 'Mercoledì', 'Giovedì', 'Venerdì', 'Sabato', //
      'Domenica',
    ],
    months: [
      'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno', //
      'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre',
    ],
    guide: 'Guida',
    continueSection: 'Continua',
    withTheSaints: 'Con i santi',
    saintsSubtitle: 'Un testo per ognuno dei 20 misteri',
    toContemplate: 'Da contemplare',
    fourteenStationsWithJesus: '14 stazioni per accompagnare Gesù',
    todaysMysteries: 'MISTERI DI OGGI',
    settings: 'Impostazioni',
    textSize: 'Dimensione del testo',
    textSample: '“Signore, insegnaci a pregare.”',
    theme: 'Tema',
    themeDark: 'Scuro',
    themeLight: 'Chiaro',
    themeAuto: 'Automatico',
    language: 'Lingua',
    languageAuto: 'Del dispositivo',
    showIntro: 'Rivedi l’introduzione',
    showTutorial: 'Come si usa (tutorial)',
    contemplateMysteries: 'Contemplare i misteri',
    creditsAndWorks: 'Crediti e opere',
    talkOnWhatsApp: 'Segnala un problema (WhatsApp)',
    whatsAppGreeting: 'Ciao! Ho trovato un problema nell’app Lumen: ',
    whatsAppError: 'Impossibile aprire WhatsApp.',
    footer: 'Lumen · contemplare i misteri di Cristo',
    credits: 'Crediti',
    anthology: 'RACCOLTA',
    texts: 'TESTI',
    paintings: 'DIPINTI',
    comingSoon: 'Presto disponibile.',
    typography: 'TIPOGRAFIA',
    fontsLine:
        'EB Garamond e Inter — SIL Open Font License. Icone: Fluent UI (MIT).',
    changeMysteries: 'Cambia misteri',
    tapForAnotherJaculatory: 'tocca per un’altra giaculatoria',
    mysteries: 'Misteri',
    today: 'OGGI',
    todayTag: 'oggi',
    mysteriesSubtitle: 'Contempla la vita di Cristo con gli occhi di Maria.',
    guideSubtitle: 'Guida dalla Rosarium Virginis Mariae',
    guideEyebrow: 'GUIDA',
    readFullLetter: 'Leggi la lettera completa',
    viaSacraSubtitle:
        'Accompagnare Gesù fino al Calvario, stazione per stazione.',
    fourteenStations: '14 stazioni',
    prefaceAndReadings: 'Prefazione e letture',
    viaSacraShort: 'Via Crucis breve',
    startWithOpeningPrayer: 'Inizia dalla preghiera iniziale',
    openingPrayer: 'PREGHIERA INIZIALE',
    closingPrayer: 'PREGHIERA FINALE',
    preface: 'PREFAZIONE',
    versicle:
        '℣ Ti adoriamo, o Cristo, e ti benediciamo.\n'
        '℟ Perché con la tua santa croce hai redento il mondo.',
    portugueseOnly: 'Questo testo è disponibile solo in portoghese.',
    tutorialNextWork:
        'Tocca il lato destro del dipinto per vedere l’opera successiva di '
        'questo mistero; a sinistra torni indietro.',
    tutorialThumbnails:
        'Le miniature in basso mostrano tutte le opere del mistero. Toccane '
        'una per andarci subito.',
    tutorialNextMystery:
        'Scorri lo schermo di lato per passare al mistero successivo.',
    tutorialChangeMysteries:
        'Per pregare un’altra serie (gaudiosi, luminosi, dolorosi o '
        'gloriosi), tocca “Cambia misteri”.',
    tutorialImmersive:
        'Tocca al centro del dipinto per nascondere i testi e restare solo '
        'con l’immagine. Tocca di nuovo per farli tornare.',
    tutorialStationSwipe:
        'Scorri lo schermo di lato per andare alla stazione successiva.',
    tutorialStationTap:
        'Tocca il dipinto per abbassare il testo e contemplare tutta la scena. '
        'Tocca di nuovo per leggere.',
    tutorialStationPull:
        'Trascina il testo verso l’alto per leggerlo a schermo intero.',
    gotIt: 'Ho capito',
    skipTutorial: 'Salta il tutorial',
    tutorialDone: 'Fatto! Puoi rivedere questo tutorial nelle Impostazioni.',
  );

  static const fr = S(
    code: 'fr',
    languageName: 'Français',
    tabHome: 'Accueil',
    tabMysteries: 'Mystères',
    tabViaSacra: 'Chemin de croix',
    tabSettings: 'Réglages',
    onboarding: [
      (
        'BIENVENUE DANS LUMEN',
        'Contempler la vie du Christ',
        'Avec les yeux de Marie, devant les grandes œuvres de l’art sacré. '
            'Chaque jour, les mystères du jour.',
      ),
      (
        'LES ŒUVRES',
        'Plusieurs tableaux pour chaque mystère',
        'Glissez sur le côté pour changer de mystère. Touchez les bords de '
            'l’écran ou les miniatures pour voir d’autres œuvres. Touchez le '
            'centre pour ne garder que l’image.',
      ),
      (
        'ORAISONS JACULATOIRES',
        'Une phrase à emporter avec soi',
        'Touchez l’oraison pour en voir une autre. Gardez-en une dans votre '
            'cœur et répétez-la au long du jour.',
      ),
      (
        'CHEMIN DE CROIX ET LES SAINTS',
        'Accompagner Jésus jusqu’au Calvaire',
        'Faites le chemin de croix avec saint Josémaria, le pape François et '
            'd’autres saints, et lisez ce qu’ils ont écrit sur chaque mystère.',
      ),
    ],
    skip: 'Passer',
    next: 'Suivant',
    start: 'Commencer',
    greetingMorning: 'Bonjour',
    greetingAfternoon: 'Bon après-midi',
    greetingEvening: 'Bonsoir',
    weekdays: [
      'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', //
      'Dimanche',
    ],
    months: [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', //
      'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ],
    guide: 'Guide',
    continueSection: 'Reprendre',
    withTheSaints: 'Avec les saints',
    saintsSubtitle: 'Un texte pour chacun des 20 mystères',
    toContemplate: 'À contempler',
    fourteenStationsWithJesus: '14 stations pour accompagner Jésus',
    todaysMysteries: 'MYSTÈRES DU JOUR',
    settings: 'Réglages',
    textSize: 'Taille du texte',
    textSample: '« Seigneur, apprends-nous à prier. »',
    theme: 'Thème',
    themeDark: 'Sombre',
    themeLight: 'Clair',
    themeAuto: 'Automatique',
    language: 'Langue',
    languageAuto: 'De l’appareil',
    showIntro: 'Revoir l’introduction',
    showTutorial: 'Mode d’emploi (tutoriel)',
    contemplateMysteries: 'Contempler les mystères',
    creditsAndWorks: 'Crédits et œuvres',
    talkOnWhatsApp: 'Signaler un problème (WhatsApp)',
    whatsAppGreeting: 'Bonjour ! J’ai trouvé un problème dans l’app Lumen : ',
    whatsAppError: 'Impossible d’ouvrir WhatsApp.',
    footer: 'Lumen · contempler les mystères du Christ',
    credits: 'Crédits',
    anthology: 'RECUEIL',
    texts: 'TEXTES',
    paintings: 'TABLEAUX',
    comingSoon: 'Bientôt.',
    typography: 'TYPOGRAPHIE',
    fontsLine:
        'EB Garamond et Inter — SIL Open Font License. Icônes : Fluent UI (MIT).',
    changeMysteries: 'Changer de mystères',
    tapForAnotherJaculatory: 'touchez pour une autre oraison',
    mysteries: 'Mystères',
    today: 'AUJOURD’HUI',
    todayTag: 'aujourd’hui',
    mysteriesSubtitle: 'Contemplez la vie du Christ avec les yeux de Marie.',
    guideSubtitle: 'Guide d’après Rosarium Virginis Mariae',
    guideEyebrow: 'GUIDE',
    readFullLetter: 'Lire la lettre complète',
    viaSacraSubtitle:
        'Accompagner Jésus jusqu’au Calvaire, station après station.',
    fourteenStations: '14 stations',
    prefaceAndReadings: 'Préface et lectures',
    viaSacraShort: 'Chemin de croix bref',
    startWithOpeningPrayer: 'Commencer par la prière d’ouverture',
    openingPrayer: 'PRIÈRE D’OUVERTURE',
    closingPrayer: 'PRIÈRE FINALE',
    preface: 'PRÉFACE',
    versicle:
        '℣ Nous t’adorons, ô Christ, et nous te bénissons.\n'
        '℟ Parce que tu as racheté le monde par ta sainte croix.',
    portugueseOnly: 'Ce texte n’est disponible qu’en portugais.',
    tutorialNextWork:
        'Touchez le côté droit du tableau pour voir l’œuvre suivante de ce '
        'mystère ; à gauche, vous revenez en arrière.',
    tutorialThumbnails:
        'Les miniatures en bas montrent toutes les œuvres du mystère. '
        'Touchez-en une pour y aller directement.',
    tutorialNextMystery:
        'Faites glisser l’écran sur le côté pour passer au mystère suivant.',
    tutorialChangeMysteries:
        'Pour prier une autre série (joyeux, lumineux, douloureux ou '
        'glorieux), touchez « Changer de mystères ».',
    tutorialImmersive:
        'Touchez le centre du tableau pour masquer les textes et ne garder que '
        'l’image. Touchez encore pour les faire revenir.',
    tutorialStationSwipe:
        'Faites glisser l’écran sur le côté pour aller à la station suivante.',
    tutorialStationTap:
        'Touchez le tableau pour abaisser le texte et contempler toute la '
        'scène. Touchez encore pour lire.',
    tutorialStationPull:
        'Tirez le texte vers le haut pour le lire en plein écran.',
    gotIt: 'Compris',
    skipTutorial: 'Passer le tutoriel',
    tutorialDone:
        'C’est fait ! Vous pouvez revoir ce tutoriel dans les Réglages.',
  );

  static const es = S(
    code: 'es',
    languageName: 'Español',
    tabHome: 'Inicio',
    tabMysteries: 'Misterios',
    tabViaSacra: 'Vía Crucis',
    tabSettings: 'Ajustes',
    onboarding: [
      (
        'BIENVENIDO A LUMEN',
        'Contemplar la vida de Cristo',
        'Con los ojos de María, ante las grandes obras del arte sacro. '
            'Cada día, los misterios del día.',
      ),
      (
        'LAS OBRAS',
        'Varias pinturas para cada misterio',
        'Desliza hacia un lado para cambiar de misterio. Toca los bordes de '
            'la pantalla o las miniaturas para ver otras obras. Toca el centro '
            'para quedarte solo con la imagen.',
      ),
      (
        'JACULATORIAS',
        'Una frase para llevar contigo',
        'Toca la jaculatoria para ver otra. Guarda una en el corazón y '
            'repítela a lo largo del día.',
      ),
      (
        'VÍA CRUCIS Y LOS SANTOS',
        'Acompañar a Jesús hasta el Calvario',
        'Reza el vía crucis con san Josemaría, el papa Francisco y otros '
            'santos, y lee lo que escribieron sobre cada misterio.',
      ),
    ],
    skip: 'Saltar',
    next: 'Siguiente',
    start: 'Empezar',
    greetingMorning: 'Buenos días',
    greetingAfternoon: 'Buenas tardes',
    greetingEvening: 'Buenas noches',
    weekdays: [
      'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', //
      'Domingo',
    ],
    months: [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', //
      'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ],
    guide: 'Guía',
    continueSection: 'Continuar',
    withTheSaints: 'Con los santos',
    saintsSubtitle: 'Un texto para cada uno de los 20 misterios',
    toContemplate: 'Para contemplar',
    fourteenStationsWithJesus: '14 estaciones para acompañar a Jesús',
    todaysMysteries: 'MISTERIOS DE HOY',
    settings: 'Ajustes',
    textSize: 'Tamaño del texto',
    textSample: '“Señor, enséñanos a orar.”',
    theme: 'Tema',
    themeDark: 'Oscuro',
    themeLight: 'Claro',
    themeAuto: 'Automático',
    language: 'Idioma',
    languageAuto: 'Del dispositivo',
    showIntro: 'Ver la introducción',
    showTutorial: 'Cómo usar (tutorial)',
    contemplateMysteries: 'Contemplar los misterios',
    creditsAndWorks: 'Créditos y obras',
    talkOnWhatsApp: 'Informar un problema (WhatsApp)',
    whatsAppGreeting: '¡Hola! Encontré un problema en la app Lumen: ',
    whatsAppError: 'No se pudo abrir WhatsApp.',
    footer: 'Lumen · contemplar los misterios de Cristo',
    credits: 'Créditos',
    anthology: 'ANTOLOGÍA',
    texts: 'TEXTOS',
    paintings: 'PINTURAS',
    comingSoon: 'Próximamente.',
    typography: 'TIPOGRAFÍA',
    fontsLine:
        'EB Garamond e Inter — SIL Open Font License. Iconos: Fluent UI (MIT).',
    changeMysteries: 'Cambiar misterios',
    tapForAnotherJaculatory: 'toca para otra jaculatoria',
    mysteries: 'Misterios',
    today: 'HOY',
    todayTag: 'hoy',
    mysteriesSubtitle: 'Contempla la vida de Cristo con los ojos de María.',
    guideSubtitle: 'Guía a partir de la Rosarium Virginis Mariae',
    guideEyebrow: 'GUÍA',
    readFullLetter: 'Leer la carta completa',
    viaSacraSubtitle:
        'Acompañar a Jesús hasta el Calvario, estación por estación.',
    fourteenStations: '14 estaciones',
    prefaceAndReadings: 'Prefacio y lecturas',
    viaSacraShort: 'Vía Crucis breve',
    startWithOpeningPrayer: 'Empezar por la oración inicial',
    openingPrayer: 'ORACIÓN INICIAL',
    closingPrayer: 'ORACIÓN FINAL',
    preface: 'PREFACIO',
    versicle:
        '℣ Te adoramos, oh Cristo, y te bendecimos.\n'
        '℟ Que por tu santa cruz redimiste al mundo.',
    portugueseOnly: 'Este texto solo está disponible en portugués.',
    tutorialNextWork:
        'Toca el lado derecho de la pintura para ver la siguiente obra de '
        'este misterio; en el lado izquierdo, vuelves atrás.',
    tutorialThumbnails:
        'Las miniaturas de abajo muestran todas las obras del misterio. Toca '
        'una para ir directamente a ella.',
    tutorialNextMystery:
        'Desliza la pantalla hacia un lado para pasar al siguiente misterio.',
    tutorialChangeMysteries:
        'Para rezar otra serie (gozosos, luminosos, dolorosos o gloriosos), '
        'toca “Cambiar misterios”.',
    tutorialImmersive:
        'Toca el centro de la pintura para ocultar los textos y quedarte solo '
        'con la imagen. Toca otra vez para que vuelvan.',
    tutorialStationSwipe:
        'Desliza la pantalla hacia un lado para ir a la siguiente estación.',
    tutorialStationTap:
        'Toca la pintura para bajar el texto y contemplar toda la escena. '
        'Toca otra vez para leer.',
    tutorialStationPull:
        'Arrastra el texto hacia arriba para leerlo a pantalla completa.',
    gotIt: 'Entendido',
    skipTutorial: 'Saltar tutorial',
    tutorialDone: '¡Listo! Puedes volver a ver este tutorial en Ajustes.',
  );
}
