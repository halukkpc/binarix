// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Binarix';

  @override
  String get navHome => 'Início';

  @override
  String get navTutorial => 'Tutor';

  @override
  String get tutorialChooseKind => 'Qual tutorial você gostaria de ver?';

  @override
  String get play => 'Jogar';

  @override
  String get settings => 'Configurações';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get statisticsTab => 'Estatísticas';

  @override
  String get sound => 'Som';

  @override
  String get soundDescription => 'Ativar / desativar os sons do jogo';

  @override
  String get haptic => 'Vibração';

  @override
  String get hapticDescription => 'Ativar / desativar os efeitos de vibração';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Idioma';

  @override
  String get turkish => 'Turco';

  @override
  String get english => 'Inglês';

  @override
  String get german => 'Alemão';

  @override
  String get spanish => 'Espanhol';

  @override
  String get japanese => 'Japonês';

  @override
  String get portuguese => 'Português';

  @override
  String get french => 'Francês';

  @override
  String get russian => 'Russo';

  @override
  String get difficulty => 'Dificuldade';

  @override
  String get gridSize => 'Tamanho da grade';

  @override
  String get easy => 'Fácil';

  @override
  String get medium => 'Médio';

  @override
  String get hard => 'Difícil';

  @override
  String get expert => 'Especialista';

  @override
  String get completed => 'Concluído';

  @override
  String get score => 'Pontuação';

  @override
  String get points => 'pontos';

  @override
  String get bestScore => 'Melhor pontuação';

  @override
  String get time => 'Tempo';

  @override
  String get averageTime => 'Tempo médio';

  @override
  String get moves => 'Jogadas';

  @override
  String get undo => 'Desfazer';

  @override
  String get hint => 'Dica';

  @override
  String get reset => 'Reiniciar';

  @override
  String get congratulations => 'Parabéns!';

  @override
  String get puzzleSolved => 'Quebra-cabeça resolvido!';

  @override
  String get newRecord => 'Novo recorde!';

  @override
  String get backToMenu => 'Voltar ao menu';

  @override
  String get playAgain => 'Novo jogo';

  @override
  String get colorBlindMode => 'Modo daltônico';

  @override
  String get colorBlindModeDescription =>
      'Usar paleta de alto contraste azul/laranja';

  @override
  String get dailyStreak => 'Sequência de jogo';

  @override
  String get profile => 'Perfil';

  @override
  String get profileGuest => 'Convidado';

  @override
  String get profileSignIn => 'Entrar com o Google';

  @override
  String get profileSignOut => 'Sair';

  @override
  String get profileSyncNow => 'Sincronizar com a nuvem';

  @override
  String get profileSyncSuccess => 'Sincronização concluída';

  @override
  String get profileSyncFailed => 'Falha na sincronização';

  @override
  String get infoPanelTitle => 'Informações do quebra-cabeça';

  @override
  String get infoPanelSize => 'Tamanho';

  @override
  String get infoPanelDifficulty => 'Dificuldade';

  @override
  String get infoPanelMode => 'Modo';

  @override
  String get infoPanelModeStandard => 'Padrão';

  @override
  String infoPanelProgress(int percent) {
    return '$percent% concluído';
  }

  @override
  String infoPanelMoves(int count) {
    return '$count jogadas';
  }

  @override
  String get infoPanelRulesTitle => 'Regras';

  @override
  String get infoPanelRule1 =>
      'Não pode haver 3 ou mais símbolos idênticos seguidos em uma linha ou coluna.';

  @override
  String get infoPanelRule2 =>
      'Cada linha e coluna deve conter o mesmo número de 0 e 1.';

  @override
  String get infoPanelRule3 =>
      'Não pode haver duas linhas nem duas colunas idênticas.';

  @override
  String get infoPanelRule4Plus =>
      '\'=\' significa que duas células adjacentes devem ser iguais; \'×\' significa que devem diferir.';

  @override
  String get infoPanelGuideTitle => 'Guia';

  @override
  String get infoPanelGuideDefault =>
      'Preencha o tabuleiro com 0 e 1 seguindo todas as regras.';

  @override
  String get infoPanelGuideSunMoon => 'O Sol brilhante é 1; a Lua nublada é 0.';

  @override
  String get infoPanelGuideBlackWhite =>
      'Círculo preenchido significa 1; anel vazio significa 0.';

  @override
  String get infoPanelGuideOX => '\'O\' representa 1 e \'X\' representa 0.';

  @override
  String get infoPanelHintConsecutive =>
      'Dica crucial: 3 símbolos idênticos não podem ficar juntos — lembre-se da regra!';

  @override
  String get infoPanelHintEquality =>
      'Verificação de equilíbrio: cada linha deve ter a mesma quantidade de cada símbolo.';

  @override
  String get infoPanelHintBinaryPlus =>
      'Observe os sinais \'=\' — essas células devem espelhar uma à outra.';

  @override
  String get infoPanelOk => 'OK';

  @override
  String get win_title_lightning => 'Gênio relâmpago! ⚡';

  @override
  String get win_title_perfect => 'Lógica impecável! 🧠';

  @override
  String get win_title_stubborn => 'Vitória teimosa! 💪';

  @override
  String get win_title_symbol_master => 'Mestre dos símbolos! 👑';

  @override
  String get win_title_night_owl => 'Vitória no turno da noite! 🦉';

  @override
  String get win_title_default => 'Ótimo trabalho! ✨';

  @override
  String get shareButton => 'Compartilhar';

  @override
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  ) {
    return '$title! 🏆 Resolvi este desafiador quebra-cabeça $gridSize $mode em $time no Binarix. Aqui está minha prova! #Binarix';
  }

  @override
  String get shareSuccess => 'Compartilhado com sucesso!';

  @override
  String get cancel => 'Cancelar';

  @override
  String get infoPanelPuzzleId => 'ID do quebra-cabeça';

  @override
  String get puzzleIdCopied => 'ID do quebra-cabeça copiado!';

  @override
  String get enterPuzzleId => 'Inserir ID';

  @override
  String get enterPuzzleIdHint => 'ex.: BX-6-M-C-1A3Z';

  @override
  String get goToPuzzle => 'Ir';

  @override
  String get puzzleIdInvalid => 'ID inválido. Exemplo: BX-6-H-C-2CRPQ7KS';

  @override
  String get showErrors => 'Mostrar erros';

  @override
  String get showTimer => 'Mostrar cronômetro';

  @override
  String get resetConfirmMessage =>
      'Tem certeza de que deseja reiniciar o tabuleiro?';

  @override
  String get settingsSectionGeneral => 'GERAL E JOGO';

  @override
  String get settingsSectionTheme => 'TEMA';

  @override
  String get settingsSectionNotifications => 'NOTIFICAÇÕES';

  @override
  String get settingsSectionPreferences => 'PREFERÊNCIAS E AJUDA';

  @override
  String get settingsSectionAbout => 'SOBRE';

  @override
  String get dailyReminderToggleLabel => 'Lembrete do quebra-cabeça diário';

  @override
  String get dailyReminderPermissionDenied =>
      'Permissão de notificação negada. Você pode ativá-la nas configurações do sistema.';

  @override
  String get dailyReminderTimeLabel => 'Horário do lembrete';

  @override
  String get dailyReminderTimePickerTitle =>
      'A que horas você quer o lembrete?';

  @override
  String get dailyReminderBatteryWarning =>
      'Para que o lembrete chegue na hora certa, recomenda-se desativar a otimização de bateria para este app.';

  @override
  String get dailyReminderBatteryButton => 'Abrir configurações de bateria';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get settingsShareApp => 'Compartilhar com amigos';

  @override
  String get settingsRateApp => 'Avaliar o app';

  @override
  String get settingsPrivacyPolicy => 'Política de privacidade';

  @override
  String get settingsVersion => 'Versão';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsGameplay => 'Jogabilidade';

  @override
  String get settingsApp => 'App';

  @override
  String get about => 'Sobre';

  @override
  String get violationConsecutive =>
      'Violação: três valores idênticos consecutivos não são permitidos!';

  @override
  String get violationImbalance =>
      'Violação: cada linha/coluna deve ter o mesmo número de 0 e 1!';

  @override
  String get violationDuplicate =>
      'Violação: não são permitidas duas linhas ou colunas idênticas!';

  @override
  String get lineTypeRow => 'Linha';

  @override
  String get lineTypeCol => 'Coluna';

  @override
  String violationConsecutiveAt(String lineType, int index, int value) {
    return '$lineType $index: três $value seguidos não são permitidos.';
  }

  @override
  String violationImbalanceAt(String lineType, int index) {
    return '$lineType $index: a quantidade de 0 e 1 não é igual.';
  }

  @override
  String violationDuplicateAt(String lineType, int index, int otherIndex) {
    return '$lineType $index é idêntica a $lineType $otherIndex.';
  }

  @override
  String violationMoreCount(int count) {
    return '(+$count mais)';
  }

  @override
  String get showErrorsNoneFound => 'Nenhuma violação de regra encontrada.';

  @override
  String errorsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros encontrados',
      one: '1 erro encontrado',
    );
    return '$_temp0';
  }

  @override
  String timerSemanticLabel(String minutes, String seconds) {
    return 'Duração: $minutes minutos $seconds segundos';
  }

  @override
  String streakDays(int streak) {
    return 'sequência de $streak dias';
  }

  @override
  String get continueGame => 'Continuar';

  @override
  String get newGame => 'Novo jogo';

  @override
  String get discardSavedGameTitle => 'Seu jogo atual será excluído';

  @override
  String get discardSavedGameMessage =>
      'Você tem um quebra-cabeça inacabado. Iniciar um novo jogo fará você perder seu progresso atual.';

  @override
  String get constrainedBinaryPuzzle => 'Quebra-cabeça binário com restrições';

  @override
  String get notPlayed => 'Não jogado';

  @override
  String get consistency => 'Consistência';

  @override
  String get puzzlesUnit => 'quebra-cabeças';

  @override
  String get shareError => 'Erro: falha ao compartilhar.';

  @override
  String get strategyHint => 'Dica de estratégia...';

  @override
  String get infoTooltip => 'Informações';

  @override
  String get zenModeTooltip => 'Modo zen';

  @override
  String get cellEmpty => 'Célula vazia';

  @override
  String cellFixedLabel(String v) {
    return 'Célula fixa: $v';
  }

  @override
  String cellValueLabel(String v) {
    return 'Célula: $v';
  }

  @override
  String get rewardedAdFailed =>
      'Não foi possível carregar o anúncio. Tente novamente.';

  @override
  String get removeAdsTitle => 'Remover anúncios';

  @override
  String get removeAdsPurchased => 'Anúncios removidos ✓';

  @override
  String get removeAdsHintNote =>
      'As dicas também são ilimitadas e gratuitas ✓ — você não precisa mais assistir a anúncios para obter uma dica.';

  @override
  String get removeAdsPrice => 'R\$ 9,90';

  @override
  String get removeAdsRestore => 'Restaurar compra';

  @override
  String get removeAdsFailedTitle => 'Falha na compra';

  @override
  String get removeAdsFailedBody =>
      'Verifique sua conexão com a internet e tente novamente.';

  @override
  String get removeAdsConfirmTitle => 'Remover anúncios';

  @override
  String get removeAdsConfirmBody =>
      'Esta compra remove todos os anúncios do app. Também torna as dicas ilimitadas e gratuitas. Deseja continuar?';

  @override
  String get removeAdsConfirmCta => 'Comprar';

  @override
  String get settingsSectionPremium => 'PREMIUM';

  @override
  String get rewardedAdDialogTitle => 'Obter uma dica';

  @override
  String get rewardedAdDialogBody =>
      'Assista a um breve anúncio para revelar o valor desta célula.';

  @override
  String get rewardedAdDialogWatch => 'Assistir e obter';

  @override
  String get rewardedAdLoading => 'Carregando anúncio...';

  @override
  String get rewardedAdDialogCancel => 'Cancelar';

  @override
  String get allRightsReserved => 'Todos os direitos reservados.';

  @override
  String get dailyPuzzle => 'Quebra-cabeça diário';

  @override
  String get dailyPuzzlesTitle => 'Quebra-cabeças diários';

  @override
  String dailyPuzzleMonthProgress(int completed, int total) {
    return '$completed/$total concluídos';
  }

  @override
  String get dailyPuzzleMedalsSection => 'Medalhas';

  @override
  String get dailyPuzzleFutureLocked =>
      'Este quebra-cabeça ainda não está disponível';

  @override
  String get dailyPuzzleDayUnit => 'dias de sequência';

  @override
  String get dailyPuzzleOpenWithId => 'Abrir com ID';

  @override
  String get dailyReminderDialogTitle => 'Enviar um lembrete?';

  @override
  String get dailyReminderDialogMessage =>
      'Deseja um lembrete para o quebra-cabeça de amanhã?';

  @override
  String get dailyReminderYes => 'Sim';

  @override
  String get dailyReminderNotNow => 'Agora não';

  @override
  String get dailyReminderNotificationTitle => 'Binarix';

  @override
  String get dailyReminderNotificationBody =>
      'Já resolveu o quebra-cabeça de hoje? 🔥 Não perca sua sequência!';

  @override
  String dailyReminderNotificationBodyStreak(int days) {
    return 'Você tem uma sequência de $days dias — jogue hoje ou vai perdê-la! 🔥';
  }

  @override
  String get dailyReminderNotificationBodyBroken =>
      'Sua sequência foi interrompida, mas não se preocupe! Comece agora e inicie uma nova hoje. 🔥';

  @override
  String get streakMilestoneTitle => 'Parabéns! 🎉';

  @override
  String streakMilestone7Body(int days) {
    return 'Você resolveu o quebra-cabeça diário $days dias seguidos! Recompensa: +3 dicas.';
  }

  @override
  String streakMilestone30Body(int days) {
    return '$days dias seguidos! Isso é dedicação de verdade.';
  }

  @override
  String get streakMilestoneButton => 'Incrível!';

  @override
  String socialComparisonFasterThan(int percent) {
    return 'Você foi mais rápido que $percent% dos jogadores de hoje!';
  }

  @override
  String get weeklyGoal => 'Meta semanal';

  @override
  String weeklyGoalProgress(int count, int goal) {
    return '$count / $goal quebra-cabeças';
  }

  @override
  String get weeklyGoalDone => 'Concluída!';

  @override
  String get breakdownSection => 'Detalhamento por tamanho e dificuldade';

  @override
  String get easyAbbr => 'Fácil';

  @override
  String get mediumAbbr => 'Méd';

  @override
  String get hardAbbr => 'Dif';

  @override
  String get expertAbbr => 'Esp';

  @override
  String get menuSetupTitle => 'Configurações do quebra-cabeça';

  @override
  String get binarixPlusInfoTitle => 'O que é Binarix+?';

  @override
  String get binarixPlusInfoBody =>
      'No modo Binarix+, alguns pares de células adjacentes exibem marcas \'=\' ou \'×\'. As células ligadas por \'=\' devem ter o mesmo valor, enquanto os pares \'×\' devem diferir. Essas regras extras adicionam uma nova camada de desafio.';

  @override
  String get gotIt => 'Entendi';

  @override
  String get howToPlay => 'Como jogar?';

  @override
  String get settingsBackgroundTheme => 'Tema de fundo';

  @override
  String get bgPaletteVanillaCloud => 'Nuvem de baunilha';

  @override
  String get bgPaletteMintCream => 'Creme de menta';

  @override
  String get bgPaletteBlushPink => 'Rosa suave';

  @override
  String get bgPaletteLavenderMist => 'Névoa de lavanda';

  @override
  String get bgPaletteSkyBlue => 'Azul-céu';

  @override
  String get bgPalettePeachSorbet => 'Sorbet de pêssego';

  @override
  String get bgPaletteSageWhisper => 'Sussurro de sálvia';

  @override
  String get bgPaletteSandDune => 'Duna de areia';

  @override
  String get tutorialWelcomeTitle => 'Bem-vindo ao Binarix';

  @override
  String get tutorialWelcomeBody =>
      'Se você é novo neste jogo, jogue o tutorial. Se já o conhece, pode pular esta tela.';

  @override
  String get tutorialPlayButton => 'Jogar tutorial';

  @override
  String get tutorialSkipButton => 'Já sei jogar';

  @override
  String get tutorialCellTapTitle => 'Toque na célula';

  @override
  String get tutorialCellTapBody =>
      'Cada toque alterna a célula entre 0 → 1 → vazio.';

  @override
  String get tutorialRule1Title => 'Regra 1 — Número igual de 0 e 1';

  @override
  String get tutorialRule1Body =>
      'Cada linha e coluna deve ter o mesmo número de 0 e 1. Esta linha de 4 precisa de dois 0 e dois 1.';

  @override
  String tutorialRule1ErrorCount(int zeros, int ones) {
    return 'Agora há $zeros×0 e $ones×1 — cada valor precisa de exatamente 2.';
  }

  @override
  String get tutorialRule1ErrorConsecutive =>
      'Três dígitos idênticos seguidos violam as regras — tente outra combinação.';

  @override
  String get tutorialRule2Title => 'Regra 2 — Nunca três seguidos';

  @override
  String get tutorialRule2Body =>
      'Três dígitos idênticos não podem ficar lado a lado. Já há dois 1 — o que deve vir a seguir?';

  @override
  String get tutorialRule2ErrorOnes =>
      'Isso faz 1, 1, 1 — três seguidos não é permitido. Você deve colocar um 0.';

  @override
  String get tutorialRule3Title => 'Regra 3 — Sem linhas duplicadas';

  @override
  String get tutorialRule3Body =>
      'Não pode haver duas linhas (ou colunas) idênticas. Complete a segunda linha para que seja diferente da primeira.';

  @override
  String tutorialRule3ErrorCount(int zeros, int ones) {
    return 'A segunda linha tem $zeros×0 e $ones×1 — cada valor precisa de 2.';
  }

  @override
  String get tutorialRule3ErrorConsecutive =>
      'A segunda linha tem três dígitos idênticos seguidos — isso não é permitido.';

  @override
  String get tutorialRule3ErrorDuplicate =>
      'As duas linhas são idênticas — cada linha deve ser diferente.';

  @override
  String get tutorialFinishTitle => 'Você está pronto!';

  @override
  String get tutorialFinishRule1 =>
      'Cada linha e coluna deve ter o mesmo número de 0 e 1.';

  @override
  String get tutorialFinishRule2 =>
      'Três dígitos idênticos não podem ficar lado a lado.';

  @override
  String get tutorialFinishRule3 =>
      'Não pode haver duas linhas nem colunas idênticas.';

  @override
  String get tutorialStartPlayingButton => 'Começar a jogar';

  @override
  String get tutorialContinueButton => 'Continuar';

  @override
  String get tutorialPlusEqualTitle => 'Regra — O sinal \'=\'';

  @override
  String get tutorialPlusEqualBody =>
      'O sinal \'=\' entre duas células significa que elas devem ter o mesmo valor. Veja a célula dada e iguale-a!';

  @override
  String get tutorialPlusEqualError =>
      'Errado — o sinal \'=\' exige o mesmo valor. Não corresponde à célula dada.';

  @override
  String get tutorialPlusDifferentTitle => 'Regra — O sinal \'×\'';

  @override
  String get tutorialPlusDifferentBody =>
      'O sinal \'×\' entre duas células significa que elas devem ter valores diferentes. Escolha o oposto da célula dada!';

  @override
  String get tutorialPlusDifferentError =>
      'Errado — o sinal \'×\' exige um valor diferente. Não pode corresponder à célula dada.';

  @override
  String get tutorialPlusCombinedTitle => 'Restrições combinadas';

  @override
  String get tutorialPlusCombinedBody =>
      'Uma célula pode estar ligada a várias restrições ao mesmo tempo. A célula do meio está conectada a um \'=\' e a um \'×\' — aplique cada uma por vez.';

  @override
  String get tutorialPlusCombinedErrorEqual =>
      'A célula do meio está ligada à da esquerda por \'=\' — deve corresponder ao valor dela.';

  @override
  String get tutorialPlusCombinedErrorDifferent =>
      'A célula da direita está ligada à do meio por \'×\' — deve diferir dela.';

  @override
  String get tutorialPlusPracticeTitle => 'Rodada de prática';

  @override
  String get tutorialPlusPracticeBody =>
      'Use as restrições \'=\' e \'×\' junto com as regras clássicas para preencher as células vazias.';

  @override
  String get tutorialPlusPracticeErrorEqual =>
      'A célula B está ligada à A por \'=\' — deve assumir o valor de A.';

  @override
  String get tutorialPlusFinishTitle => 'Você está pronto para o Binarix+!';

  @override
  String get tutorialPlusFinishRule1 =>
      'As células ligadas por \'=\' devem ter o mesmo valor.';

  @override
  String get tutorialPlusFinishRule2 =>
      'As células ligadas por \'×\' devem ter valores diferentes.';

  @override
  String get tutorialPlusFinishRule3 =>
      'As regras clássicas do Takuzu continuam valendo.';

  @override
  String get navPlay => 'Jogar';

  @override
  String get navArchive => 'Arquivo';

  @override
  String get todaysPuzzle => 'Quebra-cabeça do dia';

  @override
  String get startPuzzle => 'Começar';

  @override
  String get solvedToday => 'Resolvido';

  @override
  String get modeLabel => 'Modo';

  @override
  String archiveSolvedCount(int solved, int total) {
    return '$solved/$total dias resolvidos';
  }

  @override
  String get legendSolved => 'Resolvido';

  @override
  String get legendMissed => 'Perdido';

  @override
  String get legendToday => 'Hoje';

  @override
  String get todayShort => 'hoje';

  @override
  String get archiveMissedBody =>
      'Você perdeu este dia, sem problema. Os quebra-cabeças do arquivo podem ser resolvidos a qualquer hora.';

  @override
  String get archiveSolvedBody =>
      'Você já resolveu este. Pode jogá-lo de novo quando quiser.';

  @override
  String get archiveTodayBody =>
      'O quebra-cabeça de hoje está esperando por você.';

  @override
  String get archiveFutureBody => 'Este quebra-cabeça ainda não foi publicado.';

  @override
  String get solveNow => 'Resolver agora';

  @override
  String get statsSolved => 'resolvidos';

  @override
  String get statsDayStreak => 'dias seguidos';

  @override
  String get statsErrorFree => 'sem erros';

  @override
  String statsLongestStreak(int n) {
    return 'Sua maior sequência é de $n dias.';
  }

  @override
  String get statsKeepGoing => 'Resolva o quebra-cabeça diário para mantê-la.';

  @override
  String get statsLast7Days => 'Últimos 7 dias · tempo de resolução';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String get statsLevelCol => 'Nível';

  @override
  String get statsSolvedCol => 'Resolvidos';

  @override
  String get statsBestCol => 'Melhor';

  @override
  String get statsAverageCol => 'Média';

  @override
  String get sectionGame => 'Jogo';

  @override
  String get sectionAppearance => 'Aparência';

  @override
  String get sectionReminder => 'Lembrete';

  @override
  String get sectionMore => 'Mais';

  @override
  String get digitSize => 'Tamanho dos dígitos';

  @override
  String get digitNormal => 'Normal';

  @override
  String get digitLarge => 'Grande';

  @override
  String get showTimerSubtitle =>
      'O tempo continua sendo registrado mesmo desligado';

  @override
  String get soundSubtitle => 'Sons de toque e de conclusão';

  @override
  String get hapticSubtitle => 'Vibração leve a cada jogada';

  @override
  String get colorBlindSubtitle => 'Formas e espessuras distinguem 0 e 1';

  @override
  String get dailyReminderTitle => 'Lembrete diário';

  @override
  String dailyReminderSubtitle(String time) {
    return 'Todo dia às $time · quando sai um novo quebra-cabeça';
  }

  @override
  String get profileSubtitle => 'Conta e sincronização';

  @override
  String get howToPlaySubtitle => 'Regras do Binarix e do Binarix+';

  @override
  String filledCount(int filled, int total) {
    return '$filled/$total preenchidas';
  }

  @override
  String stepOf(int n, int total) {
    return 'Passo $n/$total';
  }

  @override
  String get nextStep => 'Próximo';

  @override
  String get prevStep => 'Voltar';

  @override
  String get unfinishedGame => 'Jogo inacabado';
}
