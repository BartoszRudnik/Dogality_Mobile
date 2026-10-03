// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get dogiHello => 'Hola, soy Dogi.';

  @override
  String get dogiWelcome =>
      'Cuéntame cómo es tu vida. Te ayudaré a entender qué perros podrían encajar contigo.';

  @override
  String get dogiGettingToKnowYou => 'Conociéndote';

  @override
  String dogiProfileProgress(int answered, int total) {
    return '$answered de $total preguntas respondidas';
  }

  @override
  String get dogiSearching =>
      'Buscando perros que encajen con tu estilo de vida…';

  @override
  String get dogiSearchingDetail =>
      'Comparando tus respuestas con las características de las razas.';

  @override
  String get dogiMatchFound =>
      'He encontrado una opción que vale la pena conocer.';

  @override
  String get dogiMatchPositive => 'Tenéis varias cosas en común.';

  @override
  String get dogiMatchCautious =>
      'Conviene tener en cuenta algunas diferencias de estilo de vida.';

  @override
  String get dogiSeeWhy => 'Ver por qué encajáis';

  @override
  String get dogiExplanation =>
      'Veamos qué encaja y qué puede requerir un compromiso. Son tendencias de la raza, no una garantía sobre cada perro.';

  @override
  String get dogiCompare =>
      'Elige dos razas. Te ayudaré a entender sus diferencias: ningún perro es mejor que otro.';

  @override
  String get dogiCompareChooseSecond =>
      'Ya has elegido una raza. Elige otra para descubrir sus diferencias.';

  @override
  String get dogiCompareReady =>
      'Ya tienes tu pareja. Pulsa Comparar para descubrir sus diferencias.';

  @override
  String get dogiPremium =>
      'Tu primer logro de entrenamiento es gratis. Premium te ayuda a seguir con más objetivos y rutinas de siete días.';

  @override
  String get dogiRecovery =>
      'Intentémoslo de nuevo. Tus respuestas siguen aquí.';

  @override
  String get dogiQuestionHint =>
      'Cada respuesta ayuda a conocerte mejor. Puedes cambiarla después.';

  @override
  String get appName => 'Dogality';

  @override
  String get settings => 'Ajustes';

  @override
  String get account => 'Cuenta';

  @override
  String get appearance => 'Apariencia';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get dataAndStorage => 'Datos y almacenamiento';

  @override
  String get support => 'Ayuda';

  @override
  String get about => 'Acerca de';

  @override
  String get clearSearchHistory => 'Borrar historial de búsqueda';

  @override
  String get clearSearchHistorySubtitle =>
      'Elimina todas las razas guardadas y resultados del cuestionario';

  @override
  String get resetQuiz => 'Restablecer cuestionario';

  @override
  String get resetQuizSubtitle => 'Borra el progreso actual del cuestionario';

  @override
  String get quizResetSuccessful => 'Cuestionario restablecido';

  @override
  String get contactUs => 'Contáctanos';

  @override
  String get contactUsSubtitle => 'Envía comentarios o informa de errores';

  @override
  String get changelog => 'Novedades';

  @override
  String get changelogSubtitle => 'Consulta las novedades de Dogality';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get termsOfService => 'Términos de servicio';

  @override
  String get version => 'Versión';

  @override
  String get clearAllDataTitle => '¿Borrar todos los datos?';

  @override
  String get clearAllDataMessage =>
      'Esto eliminará permanentemente todas tus razas guardadas y resultados del cuestionario. Esta acción no se puede deshacer.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get dataCleared => 'Datos eliminados';

  @override
  String get noInternetConnection =>
      'No hay conexión a internet. Estás usando el modo sin conexión.';

  @override
  String get hide => 'Ocultar';

  @override
  String get connectionRestored => 'Conexión restablecida';

  @override
  String get couldNotLaunchUrl => 'No se pudo abrir este enlace.';

  @override
  String get selectLanguage => 'Idioma de la aplicación';

  @override
  String get languageSelectionHint =>
      'Elige el idioma de Dogality. Los informes de IA solo se traducen cuando abres un informe desbloqueado en otro idioma.';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get french => 'Francés';

  @override
  String get german => 'Alemán';

  @override
  String get polish => 'Polaco';

  @override
  String get onboardingTitle => 'Encuentra el perro que encaja con tu vida';

  @override
  String get onboardingDescription =>
      'Responde 13 preguntas rápidas sobre tu hogar, estilo de vida y experiencia. Descubre tus mejores coincidencias en unos 2 minutos.';

  @override
  String get onboardingNoAccountNeeded => 'No necesitas una cuenta';

  @override
  String get onboardingStartQuiz => 'Encuentra mi pareja – 2 min';

  @override
  String get onboardingExploreBreeds => 'Explorar razas';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Pregunta $current de $total';
  }

  @override
  String get quizTitle => 'Tu coincidencia ideal';

  @override
  String get quizProgressHint =>
      'Responde rápido ahora; puedes cambiar o retomar cuando quieras.';

  @override
  String get quizLeaveTitle => '¿Salir del cuestionario?';

  @override
  String get quizLeaveDescription =>
      'Tus respuestas están guardadas, así que puedes continuar desde esta pregunta más tarde.';

  @override
  String get quizKeepGoing => 'Seguir';

  @override
  String get quizLeave => 'Salir';

  @override
  String get quizPreviousQuestion => 'Pregunta anterior';

  @override
  String get quizBuildingRecommendation =>
      'Estamos preparando tu recomendación';

  @override
  String get quizMatchingHome => 'Analizando tu hogar y espacio…';

  @override
  String get quizCheckingActivity => 'Revisando actividad y tiempo disponible…';

  @override
  String get quizFactoringExperience =>
      'Considerando tu experiencia con perros…';

  @override
  String get quizHighlightingTradeoffs =>
      'Destacando los aspectos a tener en cuenta…';

  @override
  String get paywallUnlockComparison => 'Desbloquea tu comparación experta';

  @override
  String get paywallUnlockPlan => 'Desbloquea tu plan de decisión completo';

  @override
  String get paywallComparisonOneCredit =>
      'Un crédito desbloquea esta pareja. Sin suscripción.';

  @override
  String get paywallOneTimeCredits =>
      'Créditos de un solo pago. Sin suscripción.';

  @override
  String get paywallComparisonBenefitVerdict =>
      'Una conclusión clara para cada estilo de vida';

  @override
  String get paywallComparisonBenefitNeeds =>
      'Energía, entrenamiento y necesidades del hogar lado a lado';

  @override
  String get paywallComparisonBenefitTradeoffs =>
      'Aspectos prácticos antes de decidir';

  @override
  String get paywallPlanBenefitFit =>
      'Compatibilidad personalizada y aspectos decisivos';

  @override
  String get paywallPlanBenefitGuidance =>
      'Guía de entrenamiento, salud y costes';

  @override
  String get paywallPlanBenefitChecklist =>
      'Lista práctica para los primeros 30 días';

  @override
  String get paywallStarterPack => '🐾 Pack inicial';

  @override
  String get paywallStarterSubtitle =>
      '1 informe de IA · la forma más sencilla de empezar';

  @override
  String get paywallDecisionPack => '🏆 Pack de decisión';

  @override
  String get paywallDecisionSubtitle => '5 informes de IA';

  @override
  String get paywallBestValue => 'MEJOR VALOR';

  @override
  String paywallPerReport(Object price) {
    return '$price por informe';
  }

  @override
  String paywallBuyFor(Object price) {
    return 'Comprar por $price';
  }

  @override
  String get paywallSelectPack => 'Elige un pack';

  @override
  String get paywallCreditsNeverExpire =>
      'Los créditos no caducan. Sin cargos recurrentes.';

  @override
  String get paywallPurchaseConfirming => 'Estamos confirmando tu compra';

  @override
  String get paywallPurchaseSaved =>
      'Tu compra pendiente se ha guardado. Puedes salir y volver con seguridad; la comprobaremos de nuevo cuando regreses.';

  @override
  String get paywallCheckCredit => 'Comprobar los créditos';

  @override
  String get paywallOfferingsUnavailable =>
      'No hemos podido cargar las opciones de compra.';

  @override
  String get paywallConnectionRetry =>
      'Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get paywallReportPreview => 'VISTA PREVIA GRATUITA DEL INFORME';

  @override
  String get paywallComparisonPreview =>
      'VISTA PREVIA GRATUITA DE LA COMPARACIÓN';

  @override
  String paywallOwnershipPlan(Object breedName) {
    return 'Plan de convivencia con $breedName';
  }

  @override
  String paywallMatchWithBreed(int percentage, Object breedName) {
    return '$percentage% de coincidencia · $breedName';
  }

  @override
  String get paywallWhyItWorks => 'Por qué podría funcionar para ti';

  @override
  String paywallConsider(Object warning) {
    return 'Ten en cuenta: $warning';
  }

  @override
  String get paywallFullPlanPreview =>
      'Desbloquea el plan completo: motivos de afinidad, principal compromiso, preguntas antes de adoptar y lista para los primeros 30 días, además de pautas para planificar salud y gastos.';

  @override
  String get paywallComparisonPreviewDescription =>
      'Ya tienes la información objetiva. Desbloquea el veredicto experto, las diferencias de estilo de vida y la mejor opción para tu hogar.';

  @override
  String get paywallPreparingComparison => 'Estamos preparando tu comparación';

  @override
  String get paywallPreparingReport => 'Estamos preparando tu informe';

  @override
  String get paywallPaymentConfirmed => 'Pago confirmado';

  @override
  String get paywallCompletingPurchase => 'Completando tu compra';

  @override
  String get resultsTitle => 'Tus SoulMutts';

  @override
  String get resultsNoMatches => 'Aún no hay coincidencias disponibles.';

  @override
  String get resultsScoreExplanation =>
      'Las puntuaciones comparan tus respuestas con los rasgos de cada raza. No son probabilidades ni garantías.';

  @override
  String get resultsTiedScoreExplanation =>
      'Varias razas comparten esta puntuación; el orden tiene en cuenta otros aspectos del ajuste.';

  @override
  String resultsMatch(int percentage) {
    return '$percentage% de coincidencia';
  }

  @override
  String get resultsNextForTopMatch => 'LO SIGUIENTE PARA TU COINCIDENCIA Nº 1';

  @override
  String get resultsFamilyTitle => '¿Decides con otra persona?';

  @override
  String get resultsFamilyDescription =>
      'Invita a las personas de tu hogar a responder por separado. Encontraremos una coincidencia compartida y mostraremos dónde difieren sus preferencias.';

  @override
  String get resultsStartFamilyQuiz => 'Iniciar un cuestionario familiar';

  @override
  String get resultsCompareTitle => '¿Decides entre tus dos mejores opciones?';

  @override
  String resultsCompareDescription(
    Object breedA,
    int percentageA,
    Object breedB,
    int percentageB,
  ) {
    return '$breedA ($percentageA%) frente a $breedB ($percentageB%): compara los compromisos de estilo de vida lado a lado.';
  }

  @override
  String get resultsCompareTopMatches => 'Comparar tus mejores opciones';

  @override
  String get resultsTopResult => 'MEJOR RESULTADO DE TU CUESTIONARIO';

  @override
  String resultsMatchWithBreed(Object breedName, int percentage) {
    return '$breedName · $percentage% de coincidencia';
  }

  @override
  String get resultsOwnershipPlan => 'Tu plan de convivencia';

  @override
  String resultsPlanDescription(Object breedName) {
    return 'Creado para tu mejor coincidencia, $breedName. Descubre por qué podría encajar y desbloquea preguntas antes de adoptar, una lista para los primeros 30 días y pautas para planificar salud y gastos.';
  }

  @override
  String resultsSeePlan(Object breedName) {
    return 'Ver el plan de $breedName';
  }

  @override
  String get familyAddendumTitle => 'Complemento de decisión familiar';

  @override
  String get familyAddendumChecking => 'Comprobando tu plan familiar…';

  @override
  String get familyAddendumCreating => 'Creando tu plan familiar…';

  @override
  String get familyAddendumCheckingCredit =>
      'Comprobando tus créditos disponibles…';

  @override
  String get familyAddendumPaymentConfirmed =>
      'Pago confirmado. Preparando tu plan…';

  @override
  String get familyAddendumLoadFailed =>
      'No hemos podido cargar este plan familiar. Inténtalo de nuevo.';

  @override
  String familyAddendumHeader(Object breedName, int participantCount) {
    return 'Un complemento compartido para tu informe de convivencia con $breedName, creado para $participantCount miembros de la familia.';
  }

  @override
  String get familyAddendumUnlockTitle => 'Desbloquea tu complemento familiar';

  @override
  String familyAddendumUnlockDescription(Object breedName) {
    return 'Conserva tu informe individual de $breedName. Un crédito añade el veredicto compartido, los aspectos decisivos y el reparto de cuidados de esta sesión familiar.';
  }

  @override
  String get familyAddendumPreparing => 'Preparando tu plan…';

  @override
  String get familyAddendumUnlock => 'Desbloquear plan familiar';

  @override
  String get pdfTagline => 'Encuentra a tu compañero ideal';

  @override
  String get pdfFileSuffix => 'Informe';

  @override
  String pdfPage(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String pdfShareSubject(Object title) {
    return '$title – informe de Dogality';
  }

  @override
  String pdfShareText(Object title) {
    return '¡Mira este informe de $title de Dogality!';
  }

  @override
  String trainingStepProgress(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get trainingFinishPreview => 'Finalizar vista previa';

  @override
  String get trainingCompleteSession => 'Completar sesión';

  @override
  String get trainingNextStep => 'Entendido, siguiente paso';

  @override
  String get trainingSessionComplete => '¡Sesión completada!';

  @override
  String trainingGreatWorkWithDog(Object dogName) {
    return '¡Buen trabajo con $dogName!';
  }

  @override
  String trainingDayStreak(int count) {
    return 'racha de $count días';
  }

  @override
  String get trainingLevelUp => '¡Subes de nivel!';

  @override
  String trainingReachedLevel(Object level) {
    return 'Has alcanzado $level';
  }

  @override
  String get commonContinue => 'Continuar';

  @override
  String get trainingScoreLeash => 'Puntuación de correa';

  @override
  String get trainingScoreRecall => 'Puntuación de llamada';

  @override
  String get trainingScoreFocus => 'Puntuación de atención';

  @override
  String get trainingScoreCalm => 'Puntuación de calma';

  @override
  String get trainingScoreImpulse => 'Control de impulsos';

  @override
  String get trainingScoreBehavior => 'Puntuación de comportamiento';

  @override
  String trainingScoreValue(Object label, int score) {
    return '$label: $score de 100';
  }

  @override
  String get familyQuizTitle => 'Cuestionario familiar';

  @override
  String get familyQuizReopeningJoining => 'Reabriendo el acceso…';

  @override
  String get familyQuizClosingJoining => 'Cerrando el acceso…';

  @override
  String get familyQuizReopenJoining => 'Reabrir el acceso';

  @override
  String get familyQuizCloseJoining => 'Cerrar el acceso';

  @override
  String get familyQuizRemindFamily => 'Recordar a la familia';

  @override
  String get familyQuizInviteCodeCopied => 'Código de invitación copiado.';

  @override
  String get familyQuizCopyInviteCode => 'Copiar código de invitación';

  @override
  String get familyQuizPendingParticipant => '1 participante';

  @override
  String familyQuizPendingParticipants(int count) {
    return '$count participantes';
  }

  @override
  String familyQuizGenerateWithoutTitle(Object pendingPeople) {
    return '¿Generar sin $pendingPeople?';
  }

  @override
  String familyQuizGenerateWithoutDescription(Object pendingPeople) {
    return '$pendingPeople no han terminado. No se incluirán en este resultado y el acceso se cerrará. Puedes crear una nueva sesión para incluirlos más tarde.';
  }

  @override
  String get familyQuizKeepWaiting => 'Seguir esperando';

  @override
  String get familyQuizGenerateWithoutThem => 'Generar sin ellos';

  @override
  String familyQuizGenerateNowWithout(Object pendingPeople) {
    return 'Generar ahora sin $pendingPeople';
  }

  @override
  String get familyQuizLeaveSaved => 'Salir — guardaremos tu sesión';

  @override
  String get familyQuizFinding => 'Buscando a vuestro\nSoulMutt…';

  @override
  String get familyQuizWaiting => '¡Buen trabajo!\nEsperando a los demás…';

  @override
  String get familyQuizEveryoneDone =>
      'Todos han terminado. Estamos combinando vuestras respuestas en un resultado familiar.';

  @override
  String familyQuizProgress(int completed, int total, int remaining) {
    return '$completed de $total personas han terminado · faltan $remaining';
  }

  @override
  String get familyQuizHostWaitingClosed =>
      'El resultado se calculará automáticamente cuando terminen las personas restantes. El acceso está cerrado, pero los participantes actuales aún pueden responder.';

  @override
  String get familyQuizHostWaitingOpen =>
      'El resultado se calculará automáticamente cuando terminen las personas restantes. Cerrar el acceso solo impide que se una gente nueva.';

  @override
  String get familyQuizParticipantWaiting =>
      'Tus respuestas están guardadas. El resultado familiar aparecerá automáticamente cuando todos terminen.';

  @override
  String get familyQuizSessionExpired => 'La sesión está a punto de caducar.';

  @override
  String familyQuizSessionExpiresHours(int hours, int minutes) {
    return 'La sesión caduca en $hours h $minutes min';
  }

  @override
  String familyQuizSessionExpiresMinutes(int minutes) {
    return 'La sesión caduca en $minutes min';
  }

  @override
  String get familyQuizParticipants => 'Participantes';

  @override
  String get familyQuizLeaveTitle => '¿Salir del cuestionario?';

  @override
  String get familyQuizLeaveDescription =>
      'Tu cuestionario familiar sigue en curso. Podrás volver más tarde con Reanudar sesión, pero esta pantalla se cerrará ahora.';

  @override
  String get familyQuizStay => 'Quedarme';

  @override
  String get familyQuizLeave => 'Salir';

  @override
  String get familyQuizPreviousQuestion => 'Pregunta anterior';

  @override
  String get familyQuizSavingAnswer => 'Guardando tu respuesta…';

  @override
  String get familyQuizSharedHomeDetails => 'DATOS COMPARTIDOS DEL HOGAR';

  @override
  String get familyQuizSharedHomeDetailsDescription =>
      'Responded estas preguntas una vez para todas las personas de vuestro hogar.';

  @override
  String get familyQuizPersonalPreferences => 'TUS PREFERENCIAS PERSONALES';

  @override
  String get familyQuizPersonalPreferencesDescription =>
      'Estas respuestas son solo tuyas.';

  @override
  String get familyQuizFindTitle => 'Encuentra a vuestro\nSoulMutt familiar';

  @override
  String get familyQuizFindDescription =>
      'Cada persona responde el cuestionario en su propio dispositivo.\nEncontramos la raza que encaja con toda vuestra familia.';

  @override
  String get familyQuizSignInRequired => 'Es necesario iniciar sesión';

  @override
  String get familyQuizSignInRequiredDescription =>
      'El cuestionario familiar requiere una cuenta para guardar tu sesión y poder reanudarla más tarde.';

  @override
  String get familyQuizSignInCreateAccount => 'Iniciar sesión / Crear cuenta';

  @override
  String get familyQuizCreateSession => 'Crear sesión familiar';

  @override
  String get familyQuizCreateSessionDescription =>
      'Inicia la sesión compartida, invita a tu hogar y responded desde vuestros propios dispositivos.';

  @override
  String get familyQuizYourName => 'Tu nombre';

  @override
  String get familyQuizExampleAnna => 'p. ej., Ana';

  @override
  String get familyQuizCreate => 'Crear sesión';

  @override
  String get familyQuizEnterName => 'Escribe tu nombre para continuar.';

  @override
  String get familyQuizJoinSession => 'Unirse a una sesión familiar';

  @override
  String get familyQuizJoinSessionDescription =>
      'Introduce el código de sesión y tu nombre para unirte.';

  @override
  String get familyQuizJoinPrefilledDescription =>
      'Te han invitado a esta sesión. Añade tu nombre para unirte.';

  @override
  String get familyQuizSessionCode => 'Código de sesión';

  @override
  String get familyQuizExampleSessionCode => 'p. ej., AB12CD';

  @override
  String get familyQuizExampleChris => 'p. ej., Cris';

  @override
  String get familyQuizJoin => 'Unirse a la sesión';

  @override
  String get familyQuizEnterFullSessionCode =>
      'Introduce el código de sesión completo.';

  @override
  String get familyQuizJoinWithCode => 'Unirse con un código';

  @override
  String get familyQuizCouldNotSave =>
      'No se pudo guardar tu sesión. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get pdfGenerating => 'Generando PDF…';

  @override
  String get pdfExportReport => 'Exportar informe';

  @override
  String get pdfDownload => 'Descargar PDF';

  @override
  String get pdfDownloadSubtitle => 'Guardar en tu dispositivo';

  @override
  String get pdfShare => 'Compartir PDF';

  @override
  String get pdfShareSubtitle => 'Por correo, mensajes, etc.';

  @override
  String get pdfDownloadSuccess => 'Informe guardado en Descargas';

  @override
  String get pdfShareSuccess => '¡Informe compartido!';

  @override
  String get pdfExportFailed =>
      'No se pudo exportar el PDF. Inténtalo de nuevo.';

  @override
  String reportPreviewYourMatch(int percentage) {
    return 'TU AFINIDAD: $percentage%';
  }

  @override
  String reportPreviewCouldFit(Object breedName) {
    return '$breedName podría encajarte muy bien';
  }

  @override
  String get reportPreviewSignals =>
      'Tu cuestionario ha destacado estas señales. Úsalas como punto de partida antes de comprometerte.';

  @override
  String get reportPreviewWhyWorks => 'Por qué esta afinidad funciona';

  @override
  String get reportPreviewWorthConsidering => 'Conviene tener en cuenta';

  @override
  String get reportSampleLabel => 'MUESTRA GRATUITA';

  @override
  String reportSampleCatalogRating(Object breedName, Object trait, int score) {
    return 'Catálogo Dogality — $breedName · $trait: $score/5';
  }

  @override
  String get reportSampleTraitActivity => 'energía';

  @override
  String get reportSampleTraitGrooming => 'cuidado del pelaje';

  @override
  String get reportSampleTraitNoise => 'tendencia a ladrar';

  @override
  String get reportSampleTraitGeneral => 'tamaño';

  @override
  String get reportSampleQuestionTitle => 'Una pregunta antes de adoptar';

  @override
  String get reportSampleQuestionActivity =>
      'En un día laboral normal, ¿cuándo tendrás tiempo para ejercicio, estimulación y descanso?';

  @override
  String get reportSampleQuestionGrooming =>
      '¿Podrás mantener el cuidado regular del pelo y has comprobado la disponibilidad de peluquerías caninas?';

  @override
  String get reportSampleQuestionNoise =>
      '¿Tu hogar y tus vecinos estarán cómodos si el perro vocaliza más de lo esperado?';

  @override
  String get reportSampleQuestionGeneral =>
      '¿Qué cuidados diarios asumirás tú y quién podrá ayudarte cuando cambie tu rutina?';

  @override
  String get reportSampleFirstWeekTitle =>
      'Una acción útil para la primera semana';

  @override
  String get reportSampleFirstWeekActivity =>
      'Antes de traerlo a casa, planifica momentos realistas de actividad y descanso para un día laboral normal.';

  @override
  String get reportSampleFirstWeekGrooming =>
      'Consulta la disponibilidad de una peluquería canina e inicia en casa una rutina suave de manejo con premios.';

  @override
  String get reportSampleFirstWeekNoise =>
      'Prepara un lugar tranquilo de descanso y premia los momentos de calma antes de situaciones más animadas.';

  @override
  String get reportSampleFirstWeekGeneral =>
      'Reserva una primera visita veterinaria y prepara una rutina previsible de comida, sueño y salidas.';

  @override
  String get reportSampleCaveat =>
      'Es un punto de partida basado en tu cuestionario y nuestro catálogo, no una garantía sobre un perro concreto.';

  @override
  String get reportPreviewUnlockFullPlan => 'Desbloquea tu plan completo';

  @override
  String get reportPreviewHealth =>
      'Historial de salud y preguntas para el veterinario';

  @override
  String get reportPreviewTraining => 'Prioridades prácticas de educación';

  @override
  String get reportPreviewCosts =>
      'Preguntas para planificar gastos y una lista para los primeros 30 días';

  @override
  String get reportPreviewCreditExplanation =>
      'Tus afinidades son gratis. Elige un paquete de créditos de pago único solo si desbloqueas este plan; no hay suscripción. Puedes crear una cuenta más tarde para conservarlo en todos tus dispositivos.';

  @override
  String reportPreviewFullPlanTitle(Object breedName) {
    return 'Tu plan completo para $breedName';
  }

  @override
  String reportPreviewFullPlanDescription(int percentage) {
    return 'Desbloquea preguntas antes de adoptar, una lista para los primeros 30 días, prioridades de educación y pautas prudentes sobre salud y gastos para tu afinidad del $percentage%.';
  }

  @override
  String get reportPreviewUnlockOptions => 'Ver opciones de desbloqueo';

  @override
  String matchExplanation(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'perfectEnergy': 'Afinidad de energía perfecta',
        'activityMismatch': 'El nivel de actividad no coincide',
        'needsDailyExercise': 'Necesita mucho ejercicio diario',
        'idealSize': 'Tamaño ideal',
        'differentSize': 'Tamaño distinto al preferido',
        'largeApartment': 'Raza grande para vivir en apartamento',
        'needsRoom': 'Necesita más espacio de lo habitual',
        'firstTimeChallenge':
            'Muy exigente para quienes tienen su primer perro',
        'beginnerChallenge': 'Puede ser más difícil para principiantes',
        'beginnerFriendly': 'Adecuado para principiantes',
        'highlyTrainable': 'Muy fácil de entrenar',
        'harderToTrain': 'Más difícil de entrenar',
        'trainingStyle': 'Encaja con tu estilo de entrenamiento',
        'separationRisk': 'Riesgo de ansiedad por separación',
        'independentNature': 'Naturaleza independiente',
        'closeCompanionship': 'Disfruta de la compañía cercana',
        'goodWithChildren': 'Buena con niños',
        'heatSensitive': 'Sensible al calor',
        'warmWeather': 'Tolera bien el clima cálido',
        'coldSensitive': 'Sensible al frío',
        'coldWeather': 'Tolera bien el clima frío',
        'vocal': 'Puede ladrar mucho',
        'quietBreed': 'Raza tranquila',
        'highGrooming': 'Necesita mucha peluquería',
        'lowGrooming': 'Poca necesidad de peluquería',
        'goodGuardian': 'Buen guardián',
        'lessProtective': 'Menos protectora de lo esperado',
        'guardingInstincts': 'Fuertes instintos de guardia',
        'companionTemperament': 'Temperamento orientado a la compañía',
        'higherFoodCosts': 'Costes de comida más altos',
        'higherGroomingCosts': 'Costes de peluquería más altos',
        'hypoallergenic': 'Hipoalergénica',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get navQuiz => 'Quiz';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navAdopt => 'Adoptar';

  @override
  String get navMyDogs => 'Perros';

  @override
  String get navProfile => 'Perfil';

  @override
  String get adoptionComingSoon =>
      '¡La adopción estará disponible próximamente!';

  @override
  String get myDogsTitle => 'Mis perros';

  @override
  String get myDogsGuestTitle => 'El progreso de tu perro, en un solo lugar.';

  @override
  String get myDogsGuestDescription =>
      'Guarda entrenamiento personalizado, rutinas diarias e hitos de cada perro que cuidas.';

  @override
  String get myDogsSignIn => 'Inicia sesión para añadir a tu perro';

  @override
  String get myDogsFirstDogFree => 'Tu primer perro y plan inicial son gratis.';

  @override
  String get myDogsEmptyTitle =>
      'Empieza una rutina que tu perro pueda disfrutar.';

  @override
  String get myDogsEmptyDescription =>
      'Añade a tu perro para obtener un plan diario personalizado, seguimiento del progreso y pequeños logros que celebrar.';

  @override
  String get myDogsAdd => 'Añadir a mi perro';

  @override
  String get myDogsAddAnother => 'Añadir otro perro';

  @override
  String get addDogBreed => 'Raza';

  @override
  String get addDogSelectBreed => 'Selecciona una raza';

  @override
  String addDogSelectedBreed(Object breedName) {
    return 'Raza seleccionada: $breedName';
  }

  @override
  String get addDogProfilePurpose => 'Este perfil es para';

  @override
  String get addDogMyDog => 'Mi perro';

  @override
  String get addDogConsidering => 'Estoy considerando';

  @override
  String get addDogName => 'Nombre del perro';

  @override
  String get addDogExampleName => 'p. ej., Buddy';

  @override
  String get addDogEnterName => 'Escribe un nombre';

  @override
  String get addDogNext => 'Siguiente';

  @override
  String get breedStatsTitle => 'Datos clave';

  @override
  String get breedStatEnergy => 'Nivel de energía';

  @override
  String get breedStatTrainability => 'Facilidad de entrenamiento';

  @override
  String get breedStatKids => 'Buena con niños';

  @override
  String get breedStatSize => 'Tamaño';

  @override
  String get breedStatProtectiveness => 'Instinto protector';

  @override
  String get breedPickerSearch => 'Buscar razas…';

  @override
  String get breedPickerMixed => 'Mestizo / raza desconocida';

  @override
  String get breedPickerMixedDescription =>
      'Aun así puedes empezar un plan de entrenamiento general';

  @override
  String breedPickerNoResults(Object query) {
    return 'No se encontraron razas para $query';
  }

  @override
  String get paywallCreditConfirmationPending =>
      'La compra se ha completado. La confirmación de créditos aún está pendiente; puedes volver más tarde con seguridad.';

  @override
  String get paywallCreditsAdded => '¡Se añadieron créditos a tu cuenta! 🎉';

  @override
  String get paywallRecoveryNotSaved =>
      'La compra se ha completado, pero no se pudo guardar la recuperación. Mantén esta pantalla abierta mientras confirmamos tus créditos.';

  @override
  String get paywallCreditCheckUnavailable =>
      'La compra se ha completado. Aún no pudimos comprobar tus créditos; puedes intentarlo de nuevo en un momento.';

  @override
  String get paywallPurchaseFailed =>
      'No se pudo completar la compra. Inténtalo de nuevo.';

  @override
  String get paywallCouldNotOpenLink => 'No se pudo abrir este enlace.';

  @override
  String get paywallCheckingCreditsStep => 'Comprobando tus créditos';

  @override
  String get commonOk => 'Aceptar';

  @override
  String historyQuizDate(Object date) {
    return 'Fecha del quiz: $date';
  }

  @override
  String get addDogPhotoSemantics => 'Añadir o cambiar la foto del perro';

  @override
  String get addDogAddPhoto => 'Añadir foto';

  @override
  String get addDogOptional => '(opcional)';

  @override
  String get addDogFirstFocus => 'Tu primer objetivo de 7 días';

  @override
  String get addDogFocusRequired =>
      'Elige el objetivo en el que quieres trabajar primero.';

  @override
  String get addDogFocusLeash => 'Pasear bien con correa';

  @override
  String get addDogFocusRecall => 'Llamada fiable';

  @override
  String get addDogFocusBarking => 'Menos ladridos / hogar más tranquilo';

  @override
  String get addDogFocusAnxiety => 'Confianza y calma';

  @override
  String get addDogFocusObedience => 'Atención y control de impulsos';

  @override
  String get addDogFocusDescription =>
      'Pondremos este plan primero y lo ajustaremos a medida que avances.';

  @override
  String get addDogExperience => 'Experiencia';

  @override
  String get addDogExperienceNew => 'Principiante';

  @override
  String get addDogExperienceSome => 'Alguna';

  @override
  String get addDogExperienceConfident => 'Con experiencia';

  @override
  String get addDogTimePerDay => 'Tiempo / día';

  @override
  String get addDogEnvironment => 'Tu entorno';

  @override
  String get addDogEnvironmentApartment => 'Piso / ciudad';

  @override
  String get addDogEnvironmentHouse => 'Casa / jardín';

  @override
  String get addDogEnvironmentMixed => 'Un poco de ambos';

  @override
  String get addDogAgeNotAdded => 'Edad no añadida';

  @override
  String get addDogHowOld => '¿Qué edad tiene tu perro?';

  @override
  String get addDogAddAge => 'Añadir edad';

  @override
  String get addDogSkipForNow => 'Omitir por ahora';

  @override
  String get addDogAgeLater => 'Puedes añadirlo más tarde desde Editar perfil.';

  @override
  String get addDogAgeHint => 'Opcional: ayuda a adaptar la rutina.';

  @override
  String get addDogAgeEstimate => 'Estimar edad';

  @override
  String get addDogAgeExact => 'Fecha exacta';

  @override
  String get addDogSelectBirthDate => 'Selecciona la fecha de nacimiento';

  @override
  String get addDogApproximateAge => 'Edad aproximada';

  @override
  String get addDogAgeRangeHint => 'Selecciona un rango de edad';

  @override
  String get addDogAgePuppy => 'Cachorro · menos de 1 año';

  @override
  String get addDogAgeYoung => 'Adulto joven · 1–3 años';

  @override
  String get addDogAgeAdult => 'Adulto · 4–7 años';

  @override
  String get addDogAgeSenior => 'Senior · más de 8 años';

  @override
  String get addDogBack => 'Atrás';

  @override
  String get addDogSave => 'Guardar';

  @override
  String get myDogsAddAnotherProfileTitle => 'Añadir otro perfil';

  @override
  String get myDogsAdditionalProfileDescription =>
      'Tu perfil gratuito ya está en uso. Aún puedes explorar rutinas para razas que estás considerando.';

  @override
  String get myDogsExploreBreed => 'Explorar otra raza';

  @override
  String get myDogsFreePlanningProfile =>
      'Perfil de planificación gratuito · sin seguimiento del progreso';

  @override
  String get myDogsAddPremium => 'Añadir otro perro con Premium';

  @override
  String get myDogsEditProfile => 'Editar perfil';

  @override
  String get myDogsRemove => 'Eliminar';

  @override
  String myDogsRemoveTitle(Object dogName) {
    return '¿Eliminar a $dogName?';
  }

  @override
  String get myDogsRemoveDescription =>
      'Esto eliminará el perfil. Las razas guardadas no se verán afectadas.';

  @override
  String myDogsRemovedInSeconds(Object dogName) {
    return '$dogName se eliminará en 5 segundos.';
  }

  @override
  String get myDogsUndo => 'DESHACER';

  @override
  String get authError => 'Error de autenticación';

  @override
  String get authWelcomeBack => '¡Qué bueno verte de nuevo!';

  @override
  String get authSaveDecisionPlan => 'Guarda tu plan de decisión';

  @override
  String get authRecoverPurchases =>
      'Inicia sesión para recuperar tus compras.';

  @override
  String get authKeepPlanAvailable =>
      'Mantén tu plan, informes y compras disponibles en todos tus dispositivos.';

  @override
  String get authEmailAddress => 'Correo electrónico';

  @override
  String get authEmailInvalid => 'Introduce una dirección de correo válida';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authPasswordInvalid =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get authSignIn => 'Iniciar sesión';

  @override
  String get authSignUp => 'Crear cuenta';

  @override
  String get authOr => 'O';

  @override
  String get authAppleSignIn => 'Iniciar sesión con Apple';

  @override
  String get authAppleSignUp => 'Crear cuenta con Apple';

  @override
  String get authNoAccount => '¿No tienes cuenta? ';

  @override
  String get authHasAccount => '¿Ya tienes cuenta? ';

  @override
  String get authRegistrationPrefix => 'Al registrarte, aceptas los ';

  @override
  String get authAnd => ' y la ';

  @override
  String get authPrivacyPolicySentenceEnd => 'Política de privacidad.';

  @override
  String get profileAccountSecured => 'Cuenta protegida';

  @override
  String get profileLogOut => 'Cerrar sesión';

  @override
  String get profileLogOutTitle => '¿Cerrar sesión?';

  @override
  String get profileLogOutDescription => '¿Seguro que quieres cerrar sesión?';

  @override
  String get profileConfirm => 'Confirmar';

  @override
  String get profileDeleteAccount => 'Eliminar cuenta';

  @override
  String get profileDeleteAccountTitle => '¿Eliminar cuenta?';

  @override
  String get profileDeleteAccountPermanent =>
      'Esta acción es permanente y no se puede deshacer.';

  @override
  String get profileActiveSubscriptionWarning =>
      'Se encontró una suscripción activa. Cancélala en Ajustes de suscripciones de Apple antes de eliminar tu cuenta para evitar futuros cobros.';

  @override
  String get profileSubscriptionWarning =>
      'Eliminar tu cuenta de Dogality no cancela las suscripciones de Apple. Si tienes una, cancélala en Ajustes de suscripciones de Apple para evitar futuros cobros.';

  @override
  String profileUnusedCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'créditos sin usar',
      one: 'crédito sin usar',
    );
    return 'Tienes $count $_temp0 que se perderán permanentemente.';
  }

  @override
  String get profileManageSubscription => 'Gestionar suscripción';

  @override
  String get profilePurchases => 'COMPRAS';

  @override
  String get profileDecisionBundleActive => 'Paquete de decisión (activo)';

  @override
  String get profileUnlimitedComparisons => 'Comparaciones con IA ilimitadas';

  @override
  String get profileAvailableCredits => 'Créditos de informes disponibles';

  @override
  String get profileManageSubscriptionError =>
      'No se pudo abrir Ajustes de suscripciones de Apple.';

  @override
  String get profileDeletingAccount => 'Eliminando tu cuenta…';

  @override
  String get profileAccountDeleted => 'Tu cuenta se ha eliminado.';

  @override
  String get profileDeleteAccountFailed =>
      'No pudimos eliminar tu cuenta. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get familyQuizWaitingRoom => 'Sala de espera';

  @override
  String get familyQuizInviteFamily => 'Invitar a la familia';

  @override
  String familyQuizParticipantsCount(int count) {
    return 'Participantes ($count)';
  }

  @override
  String familyQuizRemoveParticipantTitle(Object name) {
    return '¿Eliminar a $name?';
  }

  @override
  String get familyQuizRemoveParticipantDescription =>
      'Sus respuestas guardadas se eliminarán de esta sesión familiar.';

  @override
  String get familyQuizStartAlone => '¿Empezar solo?';

  @override
  String get familyQuizStartAloneDescription =>
      'Ahora eres el único participante. Puedes invitar a otras personas más tarde salvo que cierres las incorporaciones.';

  @override
  String get familyQuizInviteFamilyFirst => 'Invitar primero a la familia';

  @override
  String get familyQuizStartAnyway => 'Empezar de todos modos';

  @override
  String get familyQuizSetSharedHomeDetails => 'Configurar detalles del hogar';

  @override
  String get familyQuizAnswerPreferences => 'Responder mis preferencias';

  @override
  String get familyQuizHostStartHint =>
      'Primero indicarás los detalles compartidos del hogar. Después, cada persona responderá solo sus propias preferencias.';

  @override
  String get familyQuizParticipantStartHint =>
      'Ya puedes responder tus preferencias. El anfitrión añade los detalles compartidos por separado y tus respuestas siguen siendo personales.';

  @override
  String get familyQuizCodeCopied => 'Código copiado al portapapeles';

  @override
  String get familyQuizCopyCode => 'Copiar código';

  @override
  String get familyQuizResultsTitle => 'SoulMutts familiar';

  @override
  String get familyQuizYourResultsTitle => 'Tus SoulMutts familiares';

  @override
  String get familyQuizAnalyzing => 'Analizando las respuestas de tu familia…';

  @override
  String get familyQuizStartNew => 'Iniciar un nuevo quiz familiar';

  @override
  String get familyPlanNoMatch =>
      'Aún no hay una coincidencia familiar disponible.';

  @override
  String get familyPlanBreedUnavailable =>
      'Esta raza no está disponible ahora mismo.';

  @override
  String get familyPlanTitle => 'Tu plan de decisión familiar';

  @override
  String familyPlanMatch(int percentage) {
    return 'COINCIDENCIA FAMILIAR DEL $percentage%';
  }

  @override
  String familyPlanBreedCouldWork(Object breedName) {
    return '$breedName podría encajar en vuestro hogar';
  }

  @override
  String familyPlanBuiltFrom(int count) {
    return 'Creado a partir de $count respuestas familiares. Equilibra vuestras necesidades compartidas y señala los compromisos que debéis resolver juntos.';
  }

  @override
  String get familyPlanWhyWorks =>
      'Por qué puede funcionar para vuestra familia';

  @override
  String get familyPlanDiscuss => 'Habladlo antes de decidir';

  @override
  String get familyPlanUnlockTitle => 'Desbloquea tu plan familiar';

  @override
  String get familyPlanBenefitDealBreakers =>
      'Puntos decisivos compartidos y compromisos prácticos';

  @override
  String get familyPlanBenefitRoutine =>
      'Guía de entrenamiento y rutina en casa para vuestro hogar';

  @override
  String get familyPlanBenefitChecklist =>
      'Costes del primer año y lista de preparación';

  @override
  String get familyPlanFreeMatches =>
      'Las coincidencias familiares son gratis. Un crédito de informe desbloquea este plan de decisión compartido, sin suscripción.';

  @override
  String get familyPlanViewOptions => 'Ver opciones del plan familiar';

  @override
  String get familyQuizPastTitle => 'Quiz familiar anterior';

  @override
  String get familyQuizLoadingResults => 'Cargando resultados familiares…';

  @override
  String get familyQuizLoadResultsFailed =>
      'No se pudieron cargar estos resultados del quiz familiar.';

  @override
  String get familyQuizTryAgainSoon => 'Vuelve a intentarlo en un momento.';

  @override
  String get familyQuizGoBack => 'Volver';

  @override
  String trainingPlanMeta(int minutes, Object difficulty) {
    return '$minutes min · dificultad: $difficulty';
  }

  @override
  String trainingDayOf(int day, int total, Object title) {
    return 'Día $day de $total · $title';
  }

  @override
  String get trainingPreviewRoutine => 'Ver la rutina de hoy';

  @override
  String get trainingRepeatSession => 'Repetir sesión';

  @override
  String get trainingStartToday => 'Empezar el entrenamiento de hoy';

  @override
  String get trainingNoPlans =>
      'Aún no hay planes de entrenamiento disponibles para este perro.';

  @override
  String get trainingPremium => 'Acceso Premium';

  @override
  String trainingRoutinePreview(int days) {
    return 'Vista previa de rutina de $days días';
  }

  @override
  String trainingRoutineLength(int days) {
    return 'Rutina de $days días';
  }

  @override
  String trainingSessionsCompleted(int completed, int total) {
    return '$completed/$total sesiones completadas';
  }

  @override
  String get trainingPlanFinished =>
      'Rutina terminada: puedes repetir cualquier sesión';

  @override
  String trainingUnlockRoutineDays(int days) {
    return 'Desbloquea los $days días de esta rutina y toda la biblioteca de entrenamiento';
  }

  @override
  String trainingNextGoal(Object title) {
    return 'Siguiente objetivo: $title';
  }

  @override
  String trainingExploreRoutineDays(int days) {
    return 'Explora la rutina de $days días de esta raza';
  }

  @override
  String trainingYourPlanDays(int days) {
    return 'Tu plan de $days días';
  }

  @override
  String trainingDogPlanDays(Object dogName, int days, Object focus) {
    return 'Plan de $days días de $dogName: $focus';
  }

  @override
  String trainingFreePlanCompletedDays(Object dogName, int days) {
    return '¡$dogName terminó una rutina gratuita de $days días! 🎉';
  }

  @override
  String trainingUnlockForDog(Object dogName) {
    return 'Lo siguiente para $dogName';
  }

  @override
  String get familyQuizParticipantWaitingStatus => 'Esperando';

  @override
  String get familyQuizParticipantInProgress => 'En curso';

  @override
  String get familyQuizParticipantDone => 'Listo';

  @override
  String familyQuizParticipantYou(Object name) {
    return '$name (tú)';
  }

  @override
  String get familyQuizRemoveParticipant => 'Eliminar participante';

  @override
  String familyQuizTradeOff(Object warning) {
    return 'Compromiso: $warning';
  }

  @override
  String get familyQuizAlternativeDescription =>
      'Una alternativa sólida si este equilibrio encaja con vuestra familia.';

  @override
  String get familyQuizViewBreedDetails => 'Ver detalles de la raza';

  @override
  String familyQuizUnavailableBreedDescription(
    Object breedName,
    int percentage,
  ) {
    return '$breedName tiene una coincidencia familiar del $percentage%. Sus detalles no están disponibles ahora mismo, pero vuestro resultado familiar está guardado.';
  }

  @override
  String familyQuizResultsSummary(int participants, int matches) {
    return '$participants miembros de la familia · $matches mejores coincidencias';
  }

  @override
  String get familyQuizOtherCompromises => 'Otras buenas alternativas';

  @override
  String get familyQuizOtherCompromisesDescription =>
      'Cada opción equilibra una parte diferente de las preferencias de vuestra familia.';

  @override
  String get familyQuizConflictsTitle => 'Preferencias familiares que difieren';

  @override
  String familyConflictChoices(Object values) {
    return 'Vuestra familia eligió: $values.';
  }

  @override
  String get familyConflictChoicesUnavailable =>
      'Vuestra familia eligió opciones diferentes.';

  @override
  String get familyConflictDiscuss => '¿Qué opción podéis aceptar todos?';

  @override
  String get familyConflictDiscussBudget =>
      '¿Qué cantidad mensual podéis asumir todos?';

  @override
  String get familyConflictDiscussAllergies =>
      '¿Es imprescindible un pelaje adecuado para personas con alergia?';

  @override
  String get familyConflictDiscussKids =>
      '¿Cómo convivirá el perro con los niños?';

  @override
  String get familyConflictDiscussTime =>
      '¿Quién cuidará al perro en los días más ocupados?';

  @override
  String get familyReasonTrainingStyle =>
      'Encaja bien con vuestro estilo de adiestramiento';

  @override
  String get familyWarningBarkingTolerance =>
      'Puede ladrar más de lo que os resulta cómodo';

  @override
  String get familyWarningGrooming => 'La necesidad de aseo puede ser alta';

  @override
  String get familyReasonDogRole =>
      'Encaja bien con el papel que buscáis para el perro';

  @override
  String get familyWarningGroomingBudget =>
      'El aseo puede superar el presupuesto previsto';

  @override
  String get familyQuizNoSharedMatch => 'Aún no hay una coincidencia común';

  @override
  String get familyQuizNoSharedMatchDescription =>
      'Las respuestas de vuestro hogar no han producido una recomendación compartida fiable. Iniciad una nueva sesión cuando podáis revisar juntos los compromisos más importantes.';

  @override
  String get familyQuizWhyForEveryone => 'Por qué funciona para todos';

  @override
  String familyQuizStrongestNoReasons(Object breedName) {
    return '$breedName ofrece el mejor equilibrio entre las necesidades compartidas del hogar y las preferencias personales.';
  }

  @override
  String familyQuizStrongestWithReasons(Object reasons, Object breedName) {
    return '$reasons. En conjunto, hacen de $breedName vuestra mejor opción compartida.';
  }

  @override
  String get familyQuizSharedPlan => 'Vuestro plan de decisión compartido';

  @override
  String familyQuizSharedPlanDescription(
    Object breedName,
    int percentage,
    int participants,
  ) {
    return '$breedName es vuestra coincidencia familiar del $percentage%. Consulta los compromisos y el plan del primer año creado para $participants personas.';
  }

  @override
  String get familyQuizPreviewPlan => 'Vista previa del plan familiar';

  @override
  String familyQuizConflictSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preferencias',
      one: '1 preferencia',
    );
    return 'Vuestra familia difiere en $_temp0';
  }

  @override
  String familyQuizConflictSummaryDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en cuenta estas diferencias',
      one: 'en cuenta esta diferencia',
    );
    return 'Ten $_temp0 al revisar la lista de coincidencias. La lista completa está al final de la página.';
  }

  @override
  String get breedDetailsRemovedSaved => 'Eliminada de tu perfil';

  @override
  String get breedDetailsSaved => 'Guardada en tu perfil';

  @override
  String get breedDetailsAddMyDog => 'Añadir como mi perro';

  @override
  String get breedDetailsRemoveSaved => 'Quitar de guardadas';

  @override
  String get breedDetailsSaveBreed => 'Guardar raza';

  @override
  String get breedDetailsClose => 'Cerrar';

  @override
  String get breedDetailsActions => 'Acciones';

  @override
  String get breedDetailsShareResult => 'Compartir resultado';

  @override
  String get breedReportFailed => 'No se pudo generar el informe';

  @override
  String get breedReportAiTitle => 'Informe con IA';

  @override
  String get breedReportAiDescription =>
      'Crea un plan con preguntas antes de adoptar, prioridades de educación, una lista para los primeros 30 días y pautas para planificar salud y gastos. Sin estimaciones de precios ni enfermedades no verificadas.';

  @override
  String get breedReportGenerate => 'Generar informe';

  @override
  String get breedReportPremiumFeature => 'Función Premium';

  @override
  String get breedReportReady => 'Informe listo';

  @override
  String breedReportReadyDescription(Object breedName) {
    return 'Tu plan para $breedName está listo. Consulta la lista para los primeros 30 días, las prioridades de educación y las preguntas para prepararte.';
  }

  @override
  String get breedReportViewFull => 'Ver informe completo';

  @override
  String get breedReportUnlocked => 'DESBLOQUEADO';

  @override
  String get breedReportChecking => 'Comprobando…';

  @override
  String get affiliateOpenFailed => 'No se pudo abrir el enlace de la tienda.';

  @override
  String get historyQuizDeleted => 'Resultado del quiz eliminado';

  @override
  String get historyUndo => 'Deshacer';

  @override
  String get exploreTitle => 'Dogopedia';

  @override
  String get exploreCompare => 'Comparar';

  @override
  String exploreCancelComparison(int count) {
    return 'Cancelar ($count/2)';
  }

  @override
  String get exploreSearchHint => 'Buscar razas…';

  @override
  String get exploreClearSearch => 'Borrar búsqueda';

  @override
  String get exploreFilterBreeds => 'Filtrar razas';

  @override
  String get exploreQuickPicks => 'Selección rápida';

  @override
  String get exploreEnergyLevel => 'Nivel de energía';

  @override
  String get exploreAny => 'Cualquiera';

  @override
  String exploreEnergyUpTo(int value) {
    return 'Hasta $value/5';
  }

  @override
  String get exploreSortBy => 'Ordenar por';

  @override
  String get exploreClearFilters => 'Borrar filtros';

  @override
  String get exploreShowResults => 'Ver resultados';

  @override
  String get exploreSize => 'Tamaño';

  @override
  String get exploreSizeSmall => 'Pequeño';

  @override
  String get exploreSizeMedium => 'Mediano';

  @override
  String get exploreSizeLarge => 'Grande';

  @override
  String get exploreQuickApartment => 'Apto para apartamento';

  @override
  String get exploreQuickKids => 'Bueno con niños';

  @override
  String get exploreQuickQuiet => 'Más tranquilo';

  @override
  String get exploreQuickLowGrooming => 'Poco cuidado';

  @override
  String get exploreQuickEasyTraining => 'Fácil de entrenar';

  @override
  String get exploreQuickWarmWeather => 'Clima cálido';

  @override
  String get exploreQuickColdWeather => 'Clima frío';

  @override
  String get exploreSortAlphabetical => 'De la A a la Z';

  @override
  String get exploreSortBeginnerFriendly => 'Para principiantes';

  @override
  String exploreFilterSize(Object size) {
    return 'Tamaño $size';
  }

  @override
  String exploreFilterEnergy(int value) {
    return 'Energía hasta $value/5';
  }

  @override
  String exploreFilterSort(Object sort) {
    return 'Orden: $sort';
  }

  @override
  String exploreSearchCriterion(Object query) {
    return 'Búsqueda: “$query”';
  }

  @override
  String get exploreSelectTwo => 'Selecciona dos razas para comparar.';

  @override
  String exploreSelectedCount(int count) {
    return '$count de 2 razas seleccionadas.';
  }

  @override
  String exploreShowing(Object summary) {
    return 'Mostrando: $summary';
  }

  @override
  String get exploreSavedBreed => 'Raza guardada';

  @override
  String get exploreTraitLowEnergy => 'Baja energía';

  @override
  String get exploreTraitModerateEnergy => 'Energía moderada';

  @override
  String get exploreTraitHighEnergy => 'Energía alta';

  @override
  String get exploreTraitFamilyFriendly => 'Ideal para familias';

  @override
  String get exploreTraitIndependent => 'Independiente';

  @override
  String get exploreReportUnlocked => 'Informe desbloqueado';

  @override
  String get exploreQuizMatches => 'Tus coincidencias del quiz';

  @override
  String get exploreFromLatestQuiz => 'De tu último quiz';

  @override
  String get exploreRecentlyViewed => 'Visto recientemente';

  @override
  String get exploreViewDetails => 'Ver detalles';

  @override
  String get exploreSavedBreeds => 'Razas guardadas';

  @override
  String get exploreSaved => 'Guardada';

  @override
  String get exploreNoResults => 'Ninguna raza coincide con estos filtros';

  @override
  String get exploreNoResultsDescription =>
      'Prueba otra búsqueda o amplía los filtros.';

  @override
  String get exploreClearSearchAndFilters => 'Borrar búsqueda y filtros';

  @override
  String get exploreLoadFailed => 'No pudimos cargar las razas';

  @override
  String get exploreLoadFailedDescription =>
      'Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get exploreCompareNow => 'Comparar ahora';

  @override
  String get comparisonAiReportTitle => 'Tu informe de decisión con IA';

  @override
  String comparisonAiReportDescription(Object breedA, Object breedB) {
    return 'Consulta los compromisos prácticos entre $breedA y $breedB, además de qué estilo de vida se adapta mejor a cada raza.';
  }

  @override
  String get comparisonOneCredit =>
      'Un crédito desbloquea esta comparación. Sin suscripción.';

  @override
  String get comparisonUnlock => 'Desbloquear comparación con IA';

  @override
  String get comparisonUnlocked => 'Comparación desbloqueada';

  @override
  String get comparisonUnlockedDescription =>
      'Tu veredicto experto lado a lado está listo cuando lo necesites.';

  @override
  String get comparisonViewFull => 'Ver comparación completa';

  @override
  String get comparisonTitle => 'Comparación';

  @override
  String get comparisonChangeBreeds => 'Cambiar razas';

  @override
  String get comparisonEnergy => 'Nivel de energía';

  @override
  String get comparisonSize => 'Tamaño';

  @override
  String get comparisonTrainability => 'Facilidad de entrenamiento';

  @override
  String get comparisonKids => 'Bueno con niños';

  @override
  String get comparisonBarking => 'Ladridos';

  @override
  String get comparisonGrooming => 'Cuidado del pelo';

  @override
  String get comparisonWhatDiffersMost => 'Qué es lo que más difiere';

  @override
  String get comparisonAlignedDescription =>
      'Sus puntuaciones clave de estilo de vida están muy alineadas. Usa el veredicto de IA para explorar las diferencias prácticas.';

  @override
  String get adoptionNoDogs => 'No se encontraron perros';

  @override
  String get adoptionNoDogsDescription =>
      'No encontramos perros que coincidan con tus criterios.\nPrueba a cambiar los filtros.';

  @override
  String get adoptionClearFilters => 'Borrar filtros';

  @override
  String adoptionFilterBreed(Object value) {
    return 'Raza: $value';
  }

  @override
  String adoptionFilterCity(Object value) {
    return 'Ciudad: $value';
  }

  @override
  String adoptionFilterRegion(Object value) {
    return 'Región: $value';
  }

  @override
  String adoptionFilterSize(Object value) {
    return 'Tamaño: $value';
  }

  @override
  String adoptionFilterMaxAge(int years) {
    return 'Edad máxima: $years años';
  }

  @override
  String get comparisonSimilar => 'Parecido';

  @override
  String get comparisonMoreEnergetic => 'Con más energía';

  @override
  String get comparisonCalmer => 'Más tranquilo';

  @override
  String get comparisonLarger => 'Más grande';

  @override
  String get comparisonMoreCompact => 'Más compacto';

  @override
  String get comparisonEasierToTrain => 'Más fácil de entrenar';

  @override
  String get comparisonMoreIndependent => 'Más independiente';

  @override
  String get comparisonMoreChildFriendly => 'Más adecuado para niños';

  @override
  String get comparisonLessChildFocused => 'Menos orientado a los niños';

  @override
  String get comparisonMoreVocal => 'Más vocal';

  @override
  String get comparisonQuieter => 'Más tranquilo';

  @override
  String get comparisonMoreGrooming => 'Más cuidados';

  @override
  String get comparisonLowerMaintenance => 'Menos mantenimiento';

  @override
  String get adoptionTitle => 'Adopta un perro';

  @override
  String get adoptionFilterDogs => 'Filtrar perros';

  @override
  String get adoptionLocation => 'Ubicación';

  @override
  String get adoptionCity => 'Ciudad';

  @override
  String get adoptionRegion => 'Región';

  @override
  String get adoptionSize => 'Tamaño';

  @override
  String get adoptionMaxAgeYears => 'Edad máxima (años)';

  @override
  String get adoptionAny => 'Cualquiera';

  @override
  String get adoptionClearAgeLimit => 'Borrar límite de edad';

  @override
  String get adoptionTemperament => 'Temperamento';

  @override
  String get adoptionReset => 'Restablecer';

  @override
  String get adoptionApplyFilters => 'Aplicar filtros';

  @override
  String get adoptionSizeSmall => 'Pequeño';

  @override
  String get adoptionSizeMedium => 'Mediano';

  @override
  String get adoptionSizeLarge => 'Grande';

  @override
  String get adoptionSizeGiant => 'Gigante';

  @override
  String get adoptionSexMale => 'Macho';

  @override
  String get adoptionSexFemale => 'Hembra';

  @override
  String get adoptionSexUnknown => 'Desconocido';

  @override
  String get adoptionStatusAvailable => 'Disponible';

  @override
  String get adoptionStatusReserved => 'Reservado';

  @override
  String get adoptionStatusAdopted => 'Adoptado';

  @override
  String get adoptionStatusHidden => 'Oculto';

  @override
  String get adoptionTemperamentFriendly => 'Amistoso';

  @override
  String get adoptionTemperamentCalm => 'Tranquilo';

  @override
  String get adoptionTemperamentPlayful => 'Juguetón';

  @override
  String get adoptionTemperamentIndependent => 'Independiente';

  @override
  String get adoptionTemperamentProtective => 'Protector';

  @override
  String get adoptionTemperamentEnergetic => 'Enérgico';

  @override
  String get adoptionShelter => 'Refugio';

  @override
  String get adoptionAge => 'Edad';

  @override
  String adoptionAgeValue(int years, int months) {
    return '$years años, $months meses';
  }

  @override
  String get adoptionGender => 'Sexo';

  @override
  String get adoptionBreed => 'Raza';

  @override
  String get adoptionDescription => 'Descripción';

  @override
  String get adoptionHealth => 'Salud';

  @override
  String get adoptionContactShelter => 'Contactar con el refugio';

  @override
  String get premiumUnlocked => '¡My Dogs Premium desbloqueado! 🎉';

  @override
  String get premiumPurchasePending =>
      'Compra confirmada. El acceso Premium se está sincronizando. Si no aparece pronto, usa Restaurar compras.';

  @override
  String get premiumTitle => 'Desbloquea My Dogs Premium';

  @override
  String premiumTitleWithDog(Object dogName) {
    return 'Desbloquea el siguiente paso de $dogName';
  }

  @override
  String get premiumDescription =>
      'Crea la rutina de tu perro con acceso completo a planes, perfiles y progreso.';

  @override
  String premiumDescriptionWithDog(Object dogName, Object planTitle) {
    return 'Mantén a $dogName en movimiento con “$planTitle” y todos los planes siguientes.';
  }

  @override
  String get premiumBenefitProfiles => 'Perfiles de perros ilimitados';

  @override
  String get premiumBenefitPlans =>
      'Todos los planes de entrenamiento desbloqueados';

  @override
  String get premiumBenefitProgress => 'Progreso y estadísticas completas';

  @override
  String get premiumOfferingsUnavailable =>
      'No pudimos cargar las opciones de suscripción. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get premiumMonthly => '📅 Mensual';

  @override
  String get premiumMonthlySubtitle => 'Acceso mensual flexible';

  @override
  String get premiumYearly => '🏆 Anual';

  @override
  String get premiumYearlySubtitle =>
      'La mejor opción para progresar a largo plazo';

  @override
  String get premiumSelectPlan => 'Elige un plan';

  @override
  String get premiumRestorePurchases => 'Restaurar compras';

  @override
  String get premiumLoadingPlans => 'Cargando planes…';

  @override
  String get premiumRenewalDisclosure =>
      'Renovación automática. Cancela cuando quieras en Ajustes de App Store.';

  @override
  String get premiumAnd => ' y ';

  @override
  String get premiumMonthlySubscription => 'suscripción mensual';

  @override
  String get premiumYearlySubscription => 'suscripción anual';

  @override
  String premiumContinueWithSubscription(Object cadence, Object price) {
    return 'Continuar con $cadence · $price';
  }

  @override
  String get historyBreedReports => 'Informes de razas';

  @override
  String get historyComparisonReports => 'Informes de comparación';

  @override
  String get historyReportsLoadFailed => 'No se pudieron cargar los informes';

  @override
  String get historyNoReports => 'Aún no has desbloqueado informes';

  @override
  String get historyRefresh => 'Actualizar';

  @override
  String historySavedOn(Object date) {
    return 'Guardado el $date';
  }

  @override
  String historyMatch(int percentage) {
    return '$percentage% de coincidencia';
  }

  @override
  String get historyShareResult => 'Compartir resultado';

  @override
  String get historyViewAiReport => 'Ver informe con IA';

  @override
  String historyUnlocked(Object date) {
    return 'Desbloqueado: $date';
  }

  @override
  String get historyNoFavorites => 'Aún no tienes favoritos';

  @override
  String get historyNoFavoritesDescription =>
      '¡Haz el quiz para encontrar a tu soulmutt!';

  @override
  String get historyExploreBreeds => 'Explorar razas';

  @override
  String historyBreedRemoved(Object breedName) {
    return '$breedName eliminado';
  }

  @override
  String familyQuizSessionCodeValue(Object code) {
    return 'Código $code';
  }

  @override
  String familyQuizActiveSessionSummary(int count, Object role) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$_temp0 · $role';
  }

  @override
  String familyQuizExpiresAt(Object date) {
    return 'Caduca $date';
  }

  @override
  String get familyQuizContinue => 'Continuar el cuestionario familiar';

  @override
  String familyQuizPastSessionSummary(int count, Object date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$_temp0 · Finalizado $date';
  }

  @override
  String get familyQuizViewResults => 'Ver resultados';

  @override
  String get quizHistoryEmptyTitle => 'Aún no tienes historial de quizzes';

  @override
  String get quizHistoryEmptyDescription =>
      '¡Haz algunos quizzes para ver aquí tu historial!';

  @override
  String get quizHistoryStartQuiz => 'Empezar quiz';

  @override
  String get quizHistoryResultsTitle => 'Resultados del quiz';

  @override
  String get addDogTakePhoto => 'Hacer una foto';

  @override
  String get addDogChoosePhoto => 'Elegir de la biblioteca';

  @override
  String addDogMinutes(int minutes) {
    return '$minutes minutos';
  }

  @override
  String trainingFreePlanCompleted(Object dogName) {
    return '¡$dogName completó el plan gratuito de 7 días! 🎉';
  }

  @override
  String trainingKeepMomentum(Object planTitle) {
    return 'Mantén el impulso con $planTitle.';
  }

  @override
  String get trainingUnlockNextPlan => 'Desbloquear el siguiente plan';

  @override
  String get trainingRoutinesToPreview => 'Rutinas para previsualizar';

  @override
  String get trainingMorePlans => 'Más planes';

  @override
  String get trainingMorePlansToExplore => 'Más planes para explorar';

  @override
  String get changelogTitle => 'Novedades';

  @override
  String get changelogLoadFailed => 'No se pudo cargar el registro de cambios.';

  @override
  String get trainingPlanningProfile => 'Perfil de planificación';

  @override
  String get trainingPlanningProfileDescription =>
      'Explora la rutina que esta raza puede necesitar antes de llevarla a casa.';

  @override
  String trainingBreedAge(Object breedName, int age) {
    return '$breedName · $age años';
  }

  @override
  String get trainingStreak => 'Racha';

  @override
  String get trainingSessions => 'Sesiones';

  @override
  String get trainingProgress => 'Progreso';

  @override
  String get trainingAgeUnknown => 'Edad desconocida';

  @override
  String get breedDetailsDefaultDescription =>
      'Un compañero maravilloso esperando a la persona adecuada.';

  @override
  String historyCompatibility(Object percentage) {
    return '$percentage% DE COMPATIBILIDAD';
  }

  @override
  String get historyQuizHistory => 'Historial de quizzes';

  @override
  String get historyBreeds => 'Razas';

  @override
  String get historyReports => 'Informes';

  @override
  String get familyQuizActiveSessions => 'Tus sesiones activas';

  @override
  String get familyQuizActiveSessionsLoadFailed =>
      'No se pudieron cargar las sesiones activas.';

  @override
  String get familyQuizActiveSessionsEmpty =>
      'Tus sesiones familiares activas aparecerán aquí cuando crees una o te unas con tu cuenta.';

  @override
  String get familyQuizPastSessions => 'Quizzes familiares anteriores';

  @override
  String get familyQuizPastSessionsLoadFailed =>
      'No se pudieron cargar los quizzes familiares anteriores.';

  @override
  String get familyQuizPastSessionsEmpty =>
      'Tus quizzes familiares completados aparecerán aquí cuando termines tu primera sesión.';

  @override
  String get familyQuizStatusLobby => 'Sala de espera';

  @override
  String get familyQuizStatusAnalyzing => 'Analizando';

  @override
  String get familyQuizStatusExpired => 'Caducada';

  @override
  String get forceUpdateTitle => 'Actualización obligatoria';

  @override
  String get forceUpdateDescription =>
      'Para seguir usando Dogality, actualiza a la versión más reciente. Esta actualización incluye correcciones y mejoras importantes.';

  @override
  String get forceUpdateNow => 'ACTUALIZAR AHORA';

  @override
  String get myDogsExploreRoutine =>
      'Explora la rutina de entrenamiento que puede necesitar esta raza';

  @override
  String get myDogsSetFirstFocus => 'Elige tu primer objetivo de entrenamiento';

  @override
  String myDogsTodayFocus(Object focus) {
    return 'Hoy: $focus · continuar';
  }

  @override
  String myDogsConsideringBreed(Object breedName) {
    return 'En consideración · $breedName';
  }

  @override
  String get myDogsTrainingPlan => 'Tu plan de entrenamiento';

  @override
  String trainingExploreFocus(Object focus) {
    return 'Explora: $focus';
  }

  @override
  String trainingDogSevenDayPlan(Object dogName, Object focus) {
    return 'Plan de 7 días de $dogName: $focus';
  }

  @override
  String get trainingBadges => 'Insignias';

  @override
  String get trainingBadgeFirstStep => 'Primer paso';

  @override
  String get trainingBadgeFirstStepDescription => 'Primera sesión completada';

  @override
  String get trainingBadgeOnFire => 'En racha';

  @override
  String get trainingBadgeOnFireDescription => 'Racha de 3 días';

  @override
  String get trainingBadgeGettingGood => 'Vas muy bien';

  @override
  String get trainingBadgeGettingGoodDescription => '10 sesiones completadas';

  @override
  String get trainingBadgePerfectWeek => 'Semana perfecta';

  @override
  String get trainingBadgePerfectWeekDescription => 'Racha de 7 días';

  @override
  String get trainingBadgeFocusedPup => 'Cachorro concentrado';

  @override
  String get trainingBadgeFocusedPupDescription => 'Puntuación de 50 o más';

  @override
  String get historyQuizResultUnavailable =>
      'Este resultado del cuestionario ya no está disponible.';

  @override
  String historyNextForTopMatch(Object breedName) {
    return 'SIGUIENTE PARA TU COINCIDENCIA N.º 1 · $breedName';
  }

  @override
  String get historyPlanReady => 'Tu plan de decisión está listo';

  @override
  String historyPlanForBreed(Object breedName) {
    return 'Tu plan de decisión para $breedName';
  }

  @override
  String get historyPlanRefresh => 'Actualiza tu plan de decisión';

  @override
  String historyPlanReadyDescription(Object breedName) {
    return 'Tu plan guardado para $breedName estará listo cuando lo necesites.';
  }

  @override
  String historyPlanPreviewDescription(Object breedName) {
    return 'Descubre por qué $breedName podría encajar con tu cuestionario y desbloquea preguntas antes de adoptar, una lista para los primeros 30 días y pautas para planificar salud y gastos.';
  }

  @override
  String get historyPlanOlderDescription =>
      'Este resultado anterior no incluye las respuestas necesarias para un plan personalizado. Haz un nuevo cuestionario para actualizar tu recomendación.';

  @override
  String get historyCheckingPlan => 'Comprobando tu plan…';

  @override
  String get historyViewUnlockedPlan => 'Ver tu plan desbloqueado';

  @override
  String historyPreviewBreedPlan(Object breedName) {
    return 'Previsualizar el plan de $breedName';
  }

  @override
  String get historyRetakeQuiz => 'Repetir el cuestionario';

  @override
  String get historyCompareTopTwoTitle =>
      '¿Decidiendo entre tus dos mejores opciones?';

  @override
  String historyCompareTopTwoDescription(
    Object firstBreed,
    int firstPercentage,
    Object secondBreed,
    int secondPercentage,
  ) {
    return '$firstBreed ($firstPercentage%) y $secondBreed ($secondPercentage%) tienen resultados muy cercanos. Compara sus diferencias de estilo de vida.';
  }

  @override
  String get historyCompareTopTwoAction => 'Comparar tus mejores opciones';

  @override
  String get historyFamilyQuizTitle => '¿Decides con alguien más?';

  @override
  String get historyFamilyQuizDescription =>
      'Invita a las personas de tu hogar a responder por separado y encontrad una coincidencia común.';

  @override
  String get historyFamilyQuizAction => 'Empezar el cuestionario familiar';

  @override
  String get paywallTermsConnector => ' y ';

  @override
  String paywallDecisionSavings(Object amount, int percentage) {
    return 'Ahorra $amount ($percentage%) frente a 5 Starter Packs';
  }

  @override
  String get affiliateLargeFoodTitle => 'Mejor comida para razas grandes';

  @override
  String get affiliateSmallFoodTitle => 'Nutrición para perros pequeños';

  @override
  String get affiliateLargeFoodDescription =>
      'Fórmula recomendada por veterinarios con apoyo articular.';

  @override
  String get affiliateSmallFoodDescription =>
      'Fórmula recomendada por veterinarios para un metabolismo activo.';

  @override
  String get affiliateCheckPrice => 'Ver precio en Amazon';

  @override
  String get affiliateActiveToysTitle =>
      'Juguetes resistentes para perros activos';

  @override
  String get affiliateCozyBedsTitle => 'Camas cómodas para descansar';

  @override
  String get affiliateActiveToysDescription =>
      'Aprovecha bien esa energía extra.';

  @override
  String get affiliateCozyBedsDescription => 'Un lugar cómodo para descansar.';

  @override
  String get affiliateViewBestSellers => 'Ver los más vendidos';

  @override
  String get breedDetailsPersonalityNeeds => 'Personalidad y necesidades';

  @override
  String get breedDetailsEssentialStarterPack => 'Pack inicial esencial';

  @override
  String breedDetailsStarterPackDescription(Object breedName) {
    return 'Artículos recomendados para las necesidades específicas de $breedName.';
  }

  @override
  String get addDogTitle => 'Añade a tu perro';

  @override
  String addDogEdit(Object dogName) {
    return 'Editar $dogName';
  }

  @override
  String addDogStepProgress(int current) {
    return 'Paso $current de 2';
  }

  @override
  String get myDogsErrorTitle => 'Algo salió mal';

  @override
  String get authGuestAccount => 'Cuenta de invitado';

  @override
  String get authGuestAccountDescription =>
      'Vincula tu cuenta para guardar compras y razas favoritas.';

  @override
  String get homeHero => 'No solo adoptes.\nEncuentra a tu\nSoulMutt.';

  @override
  String get homeDescription =>
      'La prueba de personalidad con IA que encuentra el perro que encaja con tu estilo de vida, hábitos y hogar.';

  @override
  String get homeFindMatch => 'Encuentra mi perro · 2 min';

  @override
  String get homeFamilyQuiz => '¿Decidís en familia? Haced el cuestionario';

  @override
  String get reportLoadingConnecting =>
      'Conectando con la inteligencia artificial…';

  @override
  String get reportLoadingHealth =>
      'Revisando información sobre salud de la raza…';

  @override
  String get reportLoadingTraining =>
      'Preparando orientación de entrenamiento…';

  @override
  String get reportLoadingCosts =>
      'Preparando preguntas para planificar gastos…';

  @override
  String get reportLoadingInsights => 'Creando recomendaciones personalizadas…';

  @override
  String get reportLoadingFinalizing => 'Finalizando tu plan de decisión…';

  @override
  String trainingConsideringBreed(Object breedName) {
    return 'Considerando $breedName';
  }

  @override
  String trainingAboutDog(Object dogName) {
    return 'Sobre $dogName';
  }

  @override
  String get trainingExploreSevenDayRoutine =>
      'Explora la rutina de 7 días de esta raza';

  @override
  String get trainingYourSevenDayPlan => 'Tu plan de 7 días';

  @override
  String get familyQuizSoloHostTitle =>
      'Por ahora eres la única persona participante.';

  @override
  String familyQuizSoloHostDescription(Object sessionCode) {
    return 'Invita a tu familia antes de empezar si quieres incluirla en el resultado compartido. Código de sesión: $sessionCode';
  }

  @override
  String get addDogBirthDate => 'Fecha de nacimiento del perro';

  @override
  String get addDogSaveFailed =>
      'No pudimos guardar este perfil. Inténtalo de nuevo.';

  @override
  String addDogSelectedBirthDate(Object date) {
    return 'Fecha de nacimiento seleccionada: $date';
  }

  @override
  String get shareItsAMatch => '¡HAY COINCIDENCIA!';

  @override
  String get shareFoundSoulMutt => 'He encontrado a mi\nSoulMutt.';

  @override
  String shareCompatibility(int percentage) {
    return '$percentage% de compatibilidad';
  }

  @override
  String get shareDogalityApp => 'App Dogality';

  @override
  String get mailCouldNotOpen => 'No se pudo abrir tu app de correo.';

  @override
  String trainingLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get trainingLevelPup => 'Cachorro';

  @override
  String get trainingLevelLearner => 'Principiante';

  @override
  String get trainingLevelGoodDog => 'Buen perro';

  @override
  String get trainingLevelPro => 'Profesional';

  @override
  String get trainingLevelExpert => 'Experto';

  @override
  String get trainingLevelChampion => 'Campeón';

  @override
  String get familyAddendumUnlockFailed =>
      'No se pudo desbloquear el plan familiar. Inténtalo de nuevo.';

  @override
  String get authUserNotFound => 'No se encontró una cuenta con estos datos.';

  @override
  String get authWrongPassword => 'La contraseña es incorrecta.';

  @override
  String get authEmailInUse => 'Ya hay una cuenta con este correo electrónico.';

  @override
  String get authInvalidEmail =>
      'Introduce una dirección de correo electrónico válida.';

  @override
  String get authSignInCancelled => 'Se canceló el inicio de sesión.';

  @override
  String get imageUnavailable => 'Imagen no disponible';

  @override
  String get shareBreedImageFailed =>
      'No se pudo preparar el póster de la raza para compartir. Inténtalo de nuevo.';

  @override
  String get sharePosterBreedSpotlight => 'Raza destacada';

  @override
  String get sharePosterFindYourMatch => 'Encuentra a tu SoulMutt';

  @override
  String sharePosterBreedText(Object breedName, Object link) {
    return 'Descubre al $breedName en Dogality. ¿Qué perro encaja contigo? $link 🐾 #Dogality';
  }

  @override
  String myDogsMixedBreedProfileDescription(Object dogName) {
    return 'Un perfil de entrenamiento general para $dogName.';
  }

  @override
  String get familyQuizParticipantRemoved =>
      'La persona anfitriona te ha eliminado de esta sesión familiar.';

  @override
  String get familyQuizSessionNotFound =>
      'No se encontró esta sesión familiar. Revisa el código e inténtalo de nuevo.';

  @override
  String get familyQuizJoiningClosed =>
      'Esta sesión familiar ya ha empezado y no se puede volver a unir nadie.';

  @override
  String get familyQuizAlreadyJoined =>
      'Ya formas parte de esta sesión familiar.';

  @override
  String get familyQuizAccessDenied =>
      'No tienes acceso a esta sesión familiar.';

  @override
  String get errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errorNetwork =>
      'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorContentPreparing =>
      'Este contenido se está preparando. Inténtalo de nuevo en un momento.';

  @override
  String get errorSignInRequired => 'Inicia sesión para continuar.';

  @override
  String get errorContentGeneration =>
      'No pudimos preparar este contenido. Inténtalo de nuevo.';

  @override
  String shareFamilyQuizInvite(Object sessionCode, Object inviteLink) {
    return 'Únete a nuestro cuestionario familiar de Dogality para encontrar el perro ideal. Usa el código $sessionCode o abre: $inviteLink';
  }

  @override
  String shareBreedResultText(Object link) {
    return '¡He encontrado mi perro ideal en Dogality! Descubre el tuyo: $link 🐶 #SoulMutt #Dogality';
  }

  @override
  String adoptionContactSubject(Object dogName) {
    return 'Consulta sobre $dogName — Dogality';
  }

  @override
  String get mailFeedbackSubject => 'Comentarios — app Dogality';

  @override
  String get trainingSavingProgress => 'Guardando tu progreso…';

  @override
  String get trainingSaveFailed =>
      'No hemos podido guardar tu progreso. Inténtalo de nuevo.';

  @override
  String get myDogsDeleteFailed =>
      'No hemos podido eliminar este perfil. Inténtalo de nuevo.';
}
