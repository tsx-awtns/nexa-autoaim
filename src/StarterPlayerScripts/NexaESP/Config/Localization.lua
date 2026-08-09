-- UI copy and language handling.  It has no Roblox dependencies, which keeps
-- it safe to load before the visual shell is created.

local Localization = {}
Localization.__index = Localization

Localization.DEFAULT_LANGUAGE = "en"

local LANGUAGE_ORDER = { "en", "de", "es", "fr" }
local LANGUAGE_INFO = {
	en = { Code = "en", Name = "English", NativeName = "English" },
	de = { Code = "de", Name = "German", NativeName = "Deutsch" },
	es = { Code = "es", Name = "Spanish", NativeName = "Español" },
	fr = { Code = "fr", Name = "French", NativeName = "Français" },
}

local TRANSLATIONS = {
	en = {
		app = {
			title = "NEXA",
			tagline = "WOLF VISUALS",
			console = "PERSONAL VISUAL CONSOLE",
		},
		common = {
			ready = "READY",
			enabled = "ON",
			disabled = "OFF",
			open = "Open",
			close = "Close",
			minimize = "Minimize",
			restore = "Restore",
			comingSoon = "Coming soon",
			save = "Save",
			cancel = "Cancel",
		},
		nav = {
			home = "Home",
			esp = "ESP",
			autoAim = "Auto Aim",
			engine = "Engine",
			settings = "Settings",
		},
		home = {
			eyebrow = "NEXA / COMMAND CENTER",
			welcome = "Welcome, {name}",
			firstLaunch = "Your wolf console is ready.",
			returning = "Your workspace is ready.",
			profile = "Player profile",
			username = "Username",
			displayName = "Display name",
			playerId = "Player ID",
			accountAge = "Account age",
			place = "Current place",
			modules = "Modules",
			espDescription = "Configure visual player markers.",
			autoAimDescription = "Configure local camera guidance for your game.",
			engineDescription = "Shared runtime and performance controls.",
		},
		esp = {
			eyebrow = "ESP / VISUAL ENGINE",
			title = "ESP Control",
			description = "Choose which player information appears in your view.",
			overview = "Overview",
			identity = "Identity",
			distance = "Distance",
			vitality = "Vitality",
			appearance = "Appearance",
			team = "Teams",
			engine = "ESP Engine",
			engineHint = "Enable or disable all visual markers in one action.",
			showNames = "Names",
			showNamesHint = "Show player and display names above targets.",
			showDistance = "Distance",
			showDistanceHint = "Keep each target's distance in view.",
			showHealth = "Health",
			showHealthHint = "Show current and maximum target health.",
			maxDistance = "Maximum distance",
			maxDistanceHint = "Limit visuals to nearby targets.",
			throughWalls = "Through walls",
			throughWallsHint = "Keep markers visible behind geometry.",
			teamColors = "Team colors",
			teamColorsHint = "Use the target's team color when available.",
		},
		autoAim = {
			eyebrow = "AUTO AIM / TARGETING MODULE",
			title = "Aim Assist",
			description = "Configure local camera guidance for your own game.",
			status = "Ready",
		},
		engine = {
			eyebrow = "ENGINE / RUNTIME",
			title = "Engine",
			description = "Shared controls for the NEXA runtime.",
			performance = "Performance",
			stability = "Stability",
		},
		settings = {
			eyebrow = "SETTINGS / PREFERENCES",
			title = "Settings",
			description = "Personalize your NEXA workspace.",
			language = "Language",
			languageHint = "Choose the language used across this interface.",
			languageSaved = "Language saved",
			appearance = "Appearance",
			storage = "Storage",
			storageHint = "Preferences are remembered when your executor supports local files.",
		},
	},
	de = {
		app = {
			title = "NEXA",
			tagline = "WOLF VISUALS",
			console = "PERSÖNLICHE VISUAL-KONSOLE",
		},
		common = {
			ready = "BEREIT",
			enabled = "AN",
			disabled = "AUS",
			open = "Öffnen",
			close = "Schließen",
			minimize = "Minimieren",
			restore = "Wiederherstellen",
			comingSoon = "Demnächst verfügbar",
			save = "Speichern",
			cancel = "Abbrechen",
		},
		nav = {
			home = "Startseite",
			esp = "ESP",
			autoAim = "Auto Aim",
			engine = "Engine",
			settings = "Einstellungen",
		},
		home = {
			eyebrow = "NEXA / KOMMANDOZENTRALE",
			welcome = "Willkommen, {name}",
			firstLaunch = "Deine Wolf-Konsole ist bereit.",
			returning = "Dein Arbeitsbereich ist bereit.",
			profile = "Spielerprofil",
			username = "Benutzername",
			displayName = "Anzeigename",
			playerId = "Spieler-ID",
			accountAge = "Kontoalter",
			place = "Aktueller Ort",
			modules = "Module",
			espDescription = "Sichtbare Spielermarkierungen konfigurieren.",
			autoAimDescription = "Lokale Kameraführung für dein Spiel konfigurieren.",
			engineDescription = "Gemeinsame Laufzeit- und Leistungssteuerung.",
		},
		esp = {
			eyebrow = "ESP / VISUAL-ENGINE",
			title = "ESP-Steuerung",
			description = "Lege fest, welche Spielerinformationen sichtbar sind.",
			overview = "Übersicht",
			identity = "Identität",
			distance = "Distanz",
			vitality = "Vitalwerte",
			appearance = "Darstellung",
			team = "Teams",
			engine = "ESP-Engine",
			engineHint = "Alle visuellen Marker mit einer Aktion ein- oder ausschalten.",
			showNames = "Namen",
			showNamesHint = "Spieler- und Anzeigenamen über Zielen anzeigen.",
			showDistance = "Distanz",
			showDistanceHint = "Die Entfernung jedes Ziels sichtbar halten.",
			showHealth = "Gesundheit",
			showHealthHint = "Aktuelle und maximale Zielgesundheit anzeigen.",
			maxDistance = "Maximale Distanz",
			maxDistanceHint = "Visuals auf nahe Ziele begrenzen.",
			throughWalls = "Durch Wände",
			throughWallsHint = "Marker hinter Geometrie sichtbar halten.",
			teamColors = "Teamfarben",
			teamColorsHint = "Falls verfügbar die Teamfarbe des Ziels nutzen.",
		},
		autoAim = {
			eyebrow = "AUTO AIM / ZIELMODUL",
			title = "Zielhilfe",
			description = "Lokale Kameraführung für dein eigenes Spiel konfigurieren.",
			status = "Bereit",
		},
		engine = {
			eyebrow = "ENGINE / LAUFZEIT",
			title = "Engine",
			description = "Gemeinsame Steuerung für die NEXA-Laufzeit.",
			performance = "Leistung",
			stability = "Stabilität",
		},
		settings = {
			eyebrow = "EINSTELLUNGEN / PRÄFERENZEN",
			title = "Einstellungen",
			description = "Personalisiere deinen NEXA-Arbeitsbereich.",
			language = "Sprache",
			languageHint = "Wähle die Sprache für diese Oberfläche.",
			languageSaved = "Sprache gespeichert",
			appearance = "Darstellung",
			storage = "Speicher",
			storageHint = "Präferenzen werden gespeichert, wenn dein Executor lokale Dateien unterstützt.",
		},
	},
	es = {
		app = { title = "NEXA", tagline = "WOLF VISUALS", console = "CONSOLA VISUAL PERSONAL" },
		common = { ready = "LISTO", enabled = "ACTIVO", disabled = "INACTIVO", open = "Abrir", close = "Cerrar", minimize = "Minimizar", restore = "Restaurar", comingSoon = "Próximamente", save = "Guardar", cancel = "Cancelar" },
		nav = { home = "Inicio", esp = "ESP", autoAim = "Auto Aim", engine = "Motor", settings = "Ajustes" },
		home = {
			eyebrow = "NEXA / CENTRO DE MANDO", welcome = "Bienvenido, {name}", firstLaunch = "Tu consola wolf está lista.", returning = "Tu espacio está listo.",
			profile = "Perfil del jugador", username = "Usuario", displayName = "Nombre visible", playerId = "ID del jugador", accountAge = "Antigüedad de la cuenta", place = "Lugar actual", modules = "Módulos",
			espDescription = "Configura los marcadores visuales de jugadores.", autoAimDescription = "Configura la guía local de cámara para tu juego.", engineDescription = "Controles compartidos de rendimiento y ejecución.",
		},
		esp = {
			eyebrow = "ESP / MOTOR VISUAL", title = "Control ESP", description = "Elige la información de jugadores que aparece en tu vista.", overview = "Resumen", identity = "Identidad", distance = "Distancia", vitality = "Vitalidad", appearance = "Apariencia", team = "Equipos",
			engine = "Motor ESP", engineHint = "Activa o desactiva todos los marcadores visuales de una vez.", showNames = "Nombres", showNamesHint = "Muestra nombres de jugador y visibles sobre los objetivos.", showDistance = "Distancia", showDistanceHint = "Mantén a la vista la distancia de cada objetivo.", showHealth = "Salud", showHealthHint = "Muestra la salud actual y máxima del objetivo.", maxDistance = "Distancia máxima", maxDistanceHint = "Limita los visuales a objetivos cercanos.", throughWalls = "A través de paredes", throughWallsHint = "Mantén visibles los marcadores tras la geometría.", teamColors = "Colores de equipo", teamColorsHint = "Usa el color del equipo del objetivo cuando esté disponible.",
		},
		autoAim = { eyebrow = "AUTO AIM / MÓDULO DE OBJETIVO", title = "Asistencia de puntería", description = "Configura la guía local de cámara para tu juego.", status = "Listo" },
		engine = { eyebrow = "MOTOR / EJECUCIÓN", title = "Motor", description = "Controles compartidos para la ejecución de NEXA.", performance = "Rendimiento", stability = "Estabilidad" },
		settings = { eyebrow = "AJUSTES / PREFERENCIAS", title = "Ajustes", description = "Personaliza tu espacio NEXA.", language = "Idioma", languageHint = "Elige el idioma utilizado en esta interfaz.", languageSaved = "Idioma guardado", appearance = "Apariencia", storage = "Almacenamiento", storageHint = "Las preferencias se recuerdan cuando el executor permite archivos locales." },
	},
	fr = {
		app = { title = "NEXA", tagline = "WOLF VISUALS", console = "CONSOLE VISUELLE PERSONNELLE" },
		common = { ready = "PRÊT", enabled = "ACTIVÉ", disabled = "DÉSACTIVÉ", open = "Ouvrir", close = "Fermer", minimize = "Réduire", restore = "Restaurer", comingSoon = "Bientôt disponible", save = "Enregistrer", cancel = "Annuler" },
		nav = { home = "Accueil", esp = "ESP", autoAim = "Auto Aim", engine = "Moteur", settings = "Paramètres" },
		home = {
			eyebrow = "NEXA / CENTRE DE COMMANDE", welcome = "Bienvenue, {name}", firstLaunch = "Votre console wolf est prête.", returning = "Votre espace est prêt.",
			profile = "Profil du joueur", username = "Nom d'utilisateur", displayName = "Nom affiché", playerId = "ID du joueur", accountAge = "Âge du compte", place = "Lieu actuel", modules = "Modules",
			espDescription = "Configurez les marqueurs visuels des joueurs.", autoAimDescription = "Configurez le guidage local de la caméra pour votre jeu.", engineDescription = "Contrôles partagés d'exécution et de performance.",
		},
		esp = {
			eyebrow = "ESP / MOTEUR VISUEL", title = "Contrôle ESP", description = "Choisissez les informations de joueur visibles dans votre vue.", overview = "Vue d'ensemble", identity = "Identité", distance = "Distance", vitality = "Vitalité", appearance = "Apparence", team = "Équipes",
			engine = "Moteur ESP", engineHint = "Activez ou désactivez tous les marqueurs visuels en une action.", showNames = "Noms", showNamesHint = "Affiche les noms des joueurs et les noms visibles au-dessus des cibles.", showDistance = "Distance", showDistanceHint = "Gardez la distance de chaque cible à l'écran.", showHealth = "Santé", showHealthHint = "Affiche la santé actuelle et maximale de la cible.", maxDistance = "Distance maximale", maxDistanceHint = "Limite les visuels aux cibles proches.", throughWalls = "À travers les murs", throughWallsHint = "Conserve les marqueurs visibles derrière la géométrie.", teamColors = "Couleurs d'équipe", teamColorsHint = "Utilise la couleur d'équipe de la cible lorsqu'elle existe.",
		},
		autoAim = { eyebrow = "AUTO AIM / MODULE DE CIBLAGE", title = "Assistance de visée", description = "Configurez le guidage local de la caméra pour votre jeu.", status = "Prêt" },
		engine = { eyebrow = "MOTEUR / EXÉCUTION", title = "Moteur", description = "Contrôles partagés pour l'exécution de NEXA.", performance = "Performance", stability = "Stabilité" },
		settings = { eyebrow = "PARAMÈTRES / PRÉFÉRENCES", title = "Paramètres", description = "Personnalisez votre espace NEXA.", language = "Langue", languageHint = "Choisissez la langue de cette interface.", languageSaved = "Langue enregistrée", appearance = "Apparence", storage = "Stockage", storageHint = "Les préférences sont mémorisées lorsque l'executor prend en charge les fichiers locaux." },
	},
}

-- Kept separate from the first compact copy block so new UI wording can grow
-- without turning the base language table into a fragile wall of text.
local EXTRA_TRANSLATIONS = {
	en = {
		ui = {
			navigation = "NAVIGATION",
			wolfView = "WOLF VIEW",
			localSignal = "LOCAL SIGNAL",
			sidebarTitle = "ESP STATUS",
			sidebarActive = "ACTIVE",
			sidebarIdle = "STANDBY",
			sidebarRange = "RANGE",
			sidebarCues = "CUES",
			sidebarOpen = "OPEN ESP >",
		},
		loader = {
			kicker = "NEXA / WOLF STARTUP",
			phase = "PREPARING YOUR WORKSPACE",
			detail = "Setting up your local visual session.",
			hintProfile = "Resolving your Roblox profile.",
			hintAssets = "Loading the wolf visual assets.",
			hintEngine = "Calibrating the visual engine.",
			hintControls = "Preparing responsive controls.",
			footer = "SECURE LOCAL SESSION",
			ready = "YOUR WORKSPACE IS READY",
			readyDetail = "Opening your NEXA command deck.",
		},
		home = {
			accountAgeValue = "{days} days on Roblox.",
		},
		esp = {
			targets = "Target filters",
			targetsHint = "Choose which players enter your field of view.",
			range = "Range",
			rangeHint = "Set the maximum visual acquisition distance.",
			enemies = "Enemy targets",
			enemiesHint = "Show players outside your current team.",
			allies = "Team members",
			alliesHint = "Include players on your current team.",
			teamColorsHint = "Use the target's team color when available.",
			pulse = "Pulse",
			pulseHint = "Give active markers a subtle motion.",
			fill = "Fill opacity",
			fillHint = "Adjust the inside strength of each marker.",
			outline = "Outline opacity",
			outlineHint = "Adjust the outside edge of each marker.",
		},
		autoAim = {
			engine = "Aim Assist",
			engineHint = "Enable local target guidance when you need it.",
			enabled = "Aim Assist",
			enabledHint = "Guide the camera toward an eligible target.",
			mode = "Acquisition mode",
			modeHint = "Snap aims directly; radius lock acquires only targets near the reticle.",
			radiusLock = "Radius lock",
			snap = "Snap camera",
			showRadius = "Show lock radius",
			showRadiusHint = "Draw the active Radius lock area around the reticle.",
			targetPart = "Target area",
			targetPartHint = "Choose a head or body point when it exists.",
			head = "Head",
			body = "Body",
			autoShoot = "Auto shoot",
			autoShootHint = "Activates only your equipped Tool while locked.",
			fireStyle = "Fire style",
			fireStyleHint = "Adaptive uses the equipped Tool's attributes or your weapon controller. Hold keeps automatic M1 held; Tap repeats clicks for semi-auto or sniper weapons.",
			adaptive = "Adaptive",
			hold = "Hold M1",
			tap = "Repeat tap",
			zoom = "Aim zoom",
			zoomHint = "Temporarily narrows the camera while a target is locked.",
			throughWalls = "Through-wall targeting",
			throughWallsHint = "Selection only; the server must still validate every hit.",
			filters = "Team safety",
			filtersHint = "Same-team players and players marked NexaAlly are always excluded.",
			radius = "Lock radius",
			radiusHint = "Screen-space radius used by Radius lock.",
			maxDistance = "Maximum distance",
			maxDistanceHint = "Ignore candidates beyond this distance.",
			speed = "Aim speed",
			speedHint = "How quickly Radius lock turns the camera.",
			accuracy = "Accuracy",
			accuracyHint = "Lower values add a small, controlled spread.",
		},
		thirdEye = {
			eyebrow = "NEXA / PERIPHERAL AWARENESS",
			title = "Third Eye",
			description = "Keep discreet peripheral cues for players outside your view.",
			enabled = "Peripheral awareness",
			enabledHint = "Show edge cues for valid targets outside the active camera view.",
			labels = "Cue labels",
			labelsHint = "Show a compact player and distance label below each cue.",
			pulse = "Proximity pulse",
			pulseHint = "Make closer threats pulse faster and more brightly.",
			range = "Awareness range",
			rangeHint = "Limit peripheral cues to nearby valid targets.",
			filters = "Target filters",
			filtersHint = "Third Eye follows the enemy and team filters from the Targets tab.",
		},
	},
	de = {
		ui = {
			navigation = "NAVIGATION",
			wolfView = "WOLF-ANSICHT",
			localSignal = "LOKALES SIGNAL",
			sidebarTitle = "ESP-STATUS",
			sidebarActive = "AKTIV",
			sidebarIdle = "BEREIT",
			sidebarRange = "REICHWEITE",
			sidebarCues = "HINWEISE",
			sidebarOpen = "ESP OEFFNEN >",
		},
		loader = {
			kicker = "NEXA / WOLF-START",
			phase = "DEIN ARBEITSBEREICH WIRD VORBEREITET",
			detail = "Deine lokale Visual-Sitzung wird eingerichtet.",
			hintProfile = "Dein Roblox-Profil wird geladen.",
			hintAssets = "Die Wolf-Visuals werden geladen.",
			hintEngine = "Die Visual-Engine wird kalibriert.",
			hintControls = "Die Steuerung wird vorbereitet.",
			footer = "SICHERE LOKALE SITZUNG",
			ready = "DEIN ARBEITSBEREICH IST BEREIT",
			readyDetail = "Dein NEXA-Kommandodeck wird geoeffnet.",
		},
		home = {
			accountAgeValue = "{days} Tage auf Roblox.",
		},
		esp = {
			targets = "Zielfilter",
			targetsHint = "Lege fest, welche Spieler in dein Sichtfeld kommen.",
			range = "Reichweite",
			rangeHint = "Lege die maximale Distanz fuer sichtbare Ziele fest.",
			enemies = "Gegner",
			enemiesHint = "Zeige Spieler ausserhalb deines aktuellen Teams.",
			allies = "Teammitglieder",
			alliesHint = "Schliesse Spieler deines aktuellen Teams ein.",
			teamColorsHint = "Nutze die Teamfarbe des Ziels, wenn sie vorhanden ist.",
			pulse = "Puls",
			pulseHint = "Gib aktiven Markern eine dezente Bewegung.",
			fill = "Fuellung",
			fillHint = "Passe die Staerke der inneren Markierung an.",
			outline = "Kontur",
			outlineHint = "Passe die Staerke der aeusseren Linie an.",
		},
		autoAim = {
			engine = "Zielhilfe",
			engineHint = "Aktiviere bei Bedarf lokale Zielführung.",
			enabled = "Zielhilfe",
			enabledHint = "Führt die Kamera zu einem zulässigen Ziel.",
			mode = "Erfassungsmodus",
			modeHint = "Sofort richtet direkt aus; Radius-Lock erfasst nur Ziele nahe dem Fadenkreuz.",
			radiusLock = "Radius-Lock",
			snap = "Sofort ausrichten",
			showRadius = "Lock-Radius anzeigen",
			showRadiusHint = "Zeigt den aktiven Radius-Lock-Bereich um das Fadenkreuz.",
			targetPart = "Zielbereich",
			targetPartHint = "Wähle Kopf oder Körper, sofern vorhanden.",
			head = "Kopf",
			body = "Körper",
			autoShoot = "Auto-Schuss",
			autoShootHint = "Aktiviert bei Lock nur dein ausgerüstetes Tool.",
			fireStyle = "Schussmodus",
			fireStyleHint = "Adaptiv nutzt die Attribute des ausgerüsteten Tools oder deinen Waffen-Controller. Halten hält automatisches M1; Tippen wiederholt Klicks für Halbautomatik oder Scharfschützengewehre.",
			adaptive = "Adaptiv",
			hold = "M1 halten",
			tap = "Wiederholt tippen",
			zoom = "Ziel-Zoom",
			zoomHint = "Verengt die Kamera temporär während ein Ziel gelockt ist.",
			throughWalls = "Zielerfassung durch Wände",
			throughWallsHint = "Nur Auswahl; der Server muss jeden Treffer weiterhin prüfen.",
			filters = "Team-Sicherheit",
			filtersHint = "Spieler im selben Team und mit NexaAlly-Markierung sind immer ausgeschlossen.",
			radius = "Lock-Radius",
			radiusHint = "Bildschirmradius für Radius-Lock.",
			maxDistance = "Maximale Distanz",
			maxDistanceHint = "Ignoriert Ziele außerhalb dieser Distanz.",
			speed = "Zielgeschwindigkeit",
			speedHint = "Wie schnell Radius-Lock die Kamera dreht.",
			accuracy = "Genauigkeit",
			accuracyHint = "Niedrigere Werte fügen eine kleine kontrollierte Streuung hinzu.",
		},
		thirdEye = {
			eyebrow = "NEXA / PERIPHERE WAHRNEHMUNG",
			title = "Drittes Auge",
			description = "Dezente Hinweise für gültige Spieler außerhalb deines Sichtfelds.",
			enabled = "Periphere Wahrnehmung",
			enabledHint = "Zeigt Randhinweise für gültige Ziele außerhalb der aktiven Kamerasicht.",
			labels = "Hinweislabels",
			labelsHint = "Zeigt Spieler und Distanz kompakt unter jedem Hinweis.",
			pulse = "Näherungspuls",
			pulseHint = "Nähere Bedrohungen pulsieren schneller und heller.",
			range = "Wahrnehmungsreichweite",
			rangeHint = "Begrenzt Randhinweise auf nahe gültige Ziele.",
			filters = "Zielfilter",
			filtersHint = "Das Dritte Auge nutzt die Gegner- und Teamfilter aus dem Tab Ziele.",
		},
	},
	es = {
		ui = {
			navigation = "NAVEGACION",
			wolfView = "VISTA WOLF",
			localSignal = "SENAL LOCAL",
			sidebarTitle = "ESTADO ESP",
			sidebarActive = "ACTIVO",
			sidebarIdle = "EN ESPERA",
			sidebarRange = "ALCANCE",
			sidebarCues = "SENALES",
			sidebarOpen = "ABRIR ESP >",
		},
		loader = {
			kicker = "NEXA / INICIO WOLF",
			phase = "PREPARANDO TU ESPACIO",
			detail = "Configurando tu sesion visual local.",
			hintProfile = "Resolviendo tu perfil de Roblox.",
			hintAssets = "Cargando los recursos visuales wolf.",
			hintEngine = "Calibrando el motor visual.",
			hintControls = "Preparando controles responsivos.",
			footer = "SESION LOCAL SEGURA",
			ready = "TU ESPACIO ESTA LISTO",
			readyDetail = "Abriendo tu panel de mando NEXA.",
		},
		home = {
			accountAgeValue = "{days} dias en Roblox.",
		},
		esp = {
			targets = "Filtros de objetivo",
			targetsHint = "Elige que jugadores entran en tu campo de vision.",
			range = "Alcance",
			rangeHint = "Define la distancia maxima de adquisicion visual.",
			enemies = "Objetivos enemigos",
			enemiesHint = "Muestra jugadores fuera de tu equipo actual.",
			allies = "Miembros del equipo",
			alliesHint = "Incluye jugadores de tu equipo actual.",
			teamColorsHint = "Usa el color de equipo del objetivo cuando este disponible.",
			pulse = "Pulso",
			pulseHint = "Da a los marcadores activos un movimiento sutil.",
			fill = "Opacidad de relleno",
			fillHint = "Ajusta la intensidad interior de cada marcador.",
			outline = "Opacidad del contorno",
			outlineHint = "Ajusta el borde exterior de cada marcador.",
		},
		autoAim = {
			engine = "Asistencia de puntería", engineHint = "Activa la guía local de objetivos cuando la necesites.",
			enabled = "Asistencia de puntería", enabledHint = "Guía la cámara hacia un objetivo permitido.",
			mode = "Modo de adquisición", modeHint = "Instantáneo apunta directo; el radio bloquea solo objetivos cerca de la mira.", radiusLock = "Bloqueo por radio", snap = "Cámara instantánea",
			showRadius = "Mostrar radio de bloqueo", showRadiusHint = "Dibuja el área activa de bloqueo por radio alrededor de la mira.",
			targetPart = "Zona objetivo", targetPartHint = "Elige cabeza o cuerpo cuando exista.", head = "Cabeza", body = "Cuerpo",
			autoShoot = "Disparo automático", autoShootHint = "Activa solo tu Tool equipado mientras está bloqueado.",
			fireStyle = "Modo de disparo", fireStyleHint = "Adaptativo usa los atributos de la Tool equipada o tu controlador de armas. Mantener mantiene M1 para armas automáticas; Toques repite clics para semiautomáticas o francotiradores.",
			adaptive = "Adaptativo", hold = "Mantener M1", tap = "Toques repetidos",
			zoom = "Zoom de mira", zoomHint = "Reduce temporalmente la cámara mientras hay un objetivo bloqueado.",
			throughWalls = "Objetivos a través de paredes", throughWallsHint = "Solo selección; el servidor debe validar cada impacto.",
			filters = "Seguridad de equipo", filtersHint = "Los jugadores del mismo equipo y marcados NexaAlly siempre se excluyen.",
			radius = "Radio de bloqueo", radiusHint = "Radio de pantalla usado por el bloqueo por radio.",
			maxDistance = "Distancia máxima", maxDistanceHint = "Ignora objetivos fuera de esta distancia.",
			speed = "Velocidad de mira", speedHint = "Qué tan rápido gira la cámara el bloqueo por radio.",
			accuracy = "Precisión", accuracyHint = "Valores bajos añaden una pequeña dispersión controlada.",
		},
		thirdEye = {
			eyebrow = "NEXA / CONCIENCIA PERIFÉRICA", title = "Tercer ojo", description = "Mantiene señales discretas para jugadores fuera de tu vista.",
			enabled = "Conciencia periférica", enabledHint = "Muestra señales de borde para objetivos válidos fuera de la cámara activa.",
			labels = "Etiquetas de señal", labelsHint = "Muestra el jugador y la distancia bajo cada señal.",
			pulse = "Pulso de proximidad", pulseHint = "Las amenazas cercanas parpadean más rápido y brillantes.",
			range = "Alcance de conciencia", rangeHint = "Limita las señales periféricas a objetivos cercanos válidos.",
			filters = "Filtros de objetivo", filtersHint = "El Tercer ojo sigue los filtros de enemigo y equipo de la pestaña Objetivos.",
		},
	},
	fr = {
		ui = {
			navigation = "NAVIGATION",
			wolfView = "VUE WOLF",
			localSignal = "SIGNAL LOCAL",
			sidebarTitle = "ETAT ESP",
			sidebarActive = "ACTIF",
			sidebarIdle = "VEILLE",
			sidebarRange = "PORTEE",
			sidebarCues = "SIGNES",
			sidebarOpen = "OUVRIR ESP >",
		},
		loader = {
			kicker = "NEXA / DEMARRAGE WOLF",
			phase = "PREPARATION DE VOTRE ESPACE",
			detail = "Configuration de votre session visuelle locale.",
			hintProfile = "Resolution de votre profil Roblox.",
			hintAssets = "Chargement des ressources visuelles wolf.",
			hintEngine = "Calibration du moteur visuel.",
			hintControls = "Preparation des controles responsifs.",
			footer = "SESSION LOCALE SECURISEE",
			ready = "VOTRE ESPACE EST PRET",
			readyDetail = "Ouverture de votre console NEXA.",
		},
		home = {
			accountAgeValue = "{days} jours sur Roblox.",
		},
		esp = {
			targets = "Filtres de cibles",
			targetsHint = "Choisissez les joueurs qui entrent dans votre champ de vision.",
			range = "Portee",
			rangeHint = "Definissez la distance maximale d'acquisition visuelle.",
			enemies = "Cibles ennemies",
			enemiesHint = "Affiche les joueurs hors de votre equipe actuelle.",
			allies = "Membres de l'equipe",
			alliesHint = "Inclut les joueurs de votre equipe actuelle.",
			teamColorsHint = "Utilise la couleur d'equipe de la cible lorsqu'elle existe.",
			pulse = "Pulsation",
			pulseHint = "Donne aux marqueurs actifs un mouvement discret.",
			fill = "Opacite du remplissage",
			fillHint = "Ajuste la force interieure de chaque marqueur.",
			outline = "Opacite du contour",
			outlineHint = "Ajuste le bord exterieur de chaque marqueur.",
		},
		autoAim = {
			engine = "Assistance de visée", engineHint = "Activez le guidage local des cibles quand vous en avez besoin.",
			enabled = "Assistance de visée", enabledHint = "Guide la caméra vers une cible autorisée.",
			mode = "Mode d'acquisition", modeHint = "Instantané vise directement ; le rayon verrouille seulement près du réticule.", radiusLock = "Verrouillage par rayon", snap = "Caméra instantanée",
			showRadius = "Afficher le rayon de verrouillage", showRadiusHint = "Dessine la zone active de verrouillage par rayon autour du réticule.",
			targetPart = "Zone ciblée", targetPartHint = "Choisissez la tête ou le corps lorsqu'ils existent.", head = "Tête", body = "Corps",
			autoShoot = "Tir automatique", autoShootHint = "Active uniquement votre Tool équipé pendant le verrouillage.",
			fireStyle = "Mode de tir", fireStyleHint = "Adaptatif utilise les attributs du Tool équipé ou votre contrôleur d'arme. Maintenir garde M1 enfoncé pour les armes automatiques ; Répéter les clics convient aux semi-automatiques ou fusils de précision.",
			adaptive = "Adaptatif", hold = "Maintenir M1", tap = "Répéter les clics",
			zoom = "Zoom de visée", zoomHint = "Resserre temporairement la caméra lorsqu'une cible est verrouillée.",
			throughWalls = "Ciblage à travers les murs", throughWallsHint = "Sélection seulement ; le serveur doit valider chaque impact.",
			filters = "Sécurité d'équipe", filtersHint = "Les joueurs de la même équipe et marqués NexaAlly sont toujours exclus.",
			radius = "Rayon de verrouillage", radiusHint = "Rayon écran utilisé par le verrouillage par rayon.",
			maxDistance = "Distance maximale", maxDistanceHint = "Ignore les cibles au-delà de cette distance.",
			speed = "Vitesse de visée", speedHint = "La vitesse à laquelle le verrouillage par rayon tourne la caméra.",
			accuracy = "Précision", accuracyHint = "Des valeurs basses ajoutent une petite dispersion contrôlée.",
		},
		thirdEye = {
			eyebrow = "NEXA / VISION PÉRIPHÉRIQUE", title = "Troisième œil", description = "Conserve des signaux discrets pour les joueurs hors de votre champ de vision.",
			enabled = "Vision périphérique", enabledHint = "Affiche des signaux de bord pour les cibles valides hors de la caméra active.",
			labels = "Étiquettes de signal", labelsHint = "Affiche le joueur et la distance sous chaque signal.",
			pulse = "Pulsation de proximité", pulseHint = "Les menaces proches clignotent plus vite et plus fort.",
			range = "Portée de vigilance", rangeHint = "Limite les signaux périphériques aux cibles valides proches.",
			filters = "Filtres de cible", filtersHint = "Le Troisième œil utilise les filtres d'ennemis et d'équipe de l'onglet Cibles.",
		},
	},
}

local function copyTable(Source)
	local Result = {}
	if type(Source) ~= "table" then
		return Result
	end
	for Key, Value in pairs(Source) do
		Result[Key] = Value
	end
	return Result
end

local function normalizeLanguageCode(Value)
	if type(Value) ~= "string" then
		return nil
	end

	local Candidate = string.lower(Value):gsub("_", "-"):gsub("%s+", "")
	local Code = Candidate:match("^([a-z][a-z])")
	if Code and LANGUAGE_INFO[Code] then
		return Code
	end
	return nil
end

local function findInTable(Source, LanguageCode, Key)
	local Current = Source[LanguageCode]
	for Part in Key:gmatch("[^%.]+") do
		if type(Current) ~= "table" then
			return nil
		end
		Current = Current[Part]
	end

	return type(Current) == "string" and Current or nil
end

local function findValue(LanguageCode, Key)
	if type(Key) ~= "string" or #Key == 0 or #Key > 160 then
		return nil
	end

	return findInTable(TRANSLATIONS, LanguageCode, Key)
		or findInTable(EXTRA_TRANSLATIONS, LanguageCode, Key)
end

local function substitute(Template, Parameters)
	if type(Parameters) ~= "table" then
		return Template
	end

	return (Template:gsub("{([%w_]+)}", function(Token)
		local Value = Parameters[Token]
		if Value == nil then
			Value = Parameters[tonumber(Token)]
		end
		if Value == nil then
			return "{" .. Token .. "}"
		end
		return tostring(Value)
	end))
end

function Localization.normalizeLanguage(Value)
	return normalizeLanguageCode(Value)
end

function Localization.isSupported(Value)
	return normalizeLanguageCode(Value) ~= nil
end

function Localization.listLanguages()
	local Result = {}
	for _, Code in ipairs(LANGUAGE_ORDER) do
		table.insert(Result, copyTable(LANGUAGE_INFO[Code]))
	end
	return Result
end

function Localization.languageInfo(Value)
	local Code = normalizeLanguageCode(Value)
	return Code and copyTable(LANGUAGE_INFO[Code]) or nil
end

function Localization.translate(LanguageCode, Key, Parameters)
	local Code = normalizeLanguageCode(LanguageCode) or Localization.DEFAULT_LANGUAGE
	local Template = findValue(Code, Key) or findValue(Localization.DEFAULT_LANGUAGE, Key)
	if not Template then
		return "[" .. tostring(Key) .. "]"
	end
	return substitute(Template, Parameters)
end

function Localization.new(PreferenceStore)
	local InitialLanguage = Localization.DEFAULT_LANGUAGE
	if type(PreferenceStore) == "table" and type(PreferenceStore.GetLanguage) == "function" then
		local Success, StoredLanguage = pcall(PreferenceStore.GetLanguage, PreferenceStore)
		InitialLanguage = Success and (normalizeLanguageCode(StoredLanguage) or InitialLanguage) or InitialLanguage
	end

	local Self = setmetatable({
		_preferences = PreferenceStore,
		_language = InitialLanguage,
		_listeners = {},
		_listenerId = 0,
	}, Localization)

	if type(PreferenceStore) == "table" and type(PreferenceStore.OnChanged) == "function" then
		local Success, Connection = pcall(PreferenceStore.OnChanged, PreferenceStore, function(Key, Value)
			if Key == "Language" then
				local LanguageCode = normalizeLanguageCode(Value)
				if LanguageCode then
					Self:_applyLanguage(LanguageCode)
				end
			end
		end)
		if Success then
			Self._preferenceConnection = Connection
		end
	end

	return Self
end

function Localization:_applyLanguage(LanguageCode)
	if self._language == LanguageCode then
		return
	end

	local PreviousLanguage = self._language
	self._language = LanguageCode
	for _, Listener in pairs(self._listeners) do
		pcall(Listener, LanguageCode, PreviousLanguage)
	end
end

function Localization:GetLanguage()
	return self._language
end

function Localization:GetLanguageInfo()
	return Localization.languageInfo(self._language)
end

function Localization:GetLanguages()
	return Localization.listLanguages()
end

function Localization:Translate(Key, Parameters)
	return Localization.translate(self._language, Key, Parameters)
end

function Localization:SetLanguage(Value)
	local LanguageCode = normalizeLanguageCode(Value)
	if not LanguageCode then
		return false, "Unsupported language."
	end

	if type(self._preferences) == "table" and type(self._preferences.SetLanguage) == "function" then
		local Success, Changed, ErrorMessage = pcall(self._preferences.SetLanguage, self._preferences, LanguageCode)
		if not Success then
			return false, tostring(Changed)
		end
		if Changed == false then
			return false, ErrorMessage or "Unable to save language preference."
		end
	end

	self:_applyLanguage(LanguageCode)
	return true
end

function Localization:IsFirstLaunch()
	if type(self._preferences) == "table" and type(self._preferences.IsFirstLaunch) == "function" then
		local Success, Result = pcall(self._preferences.IsFirstLaunch, self._preferences)
		return Success and Result == true
	end
	return false
end

function Localization:OnLanguageChanged(Callback)
	if type(Callback) ~= "function" then
		return nil, "Language listener must be a function."
	end

	self._listenerId = self._listenerId + 1
	local Id = self._listenerId
	self._listeners[Id] = Callback
	local Owner = self

	local Connection = {}
	function Connection:Disconnect()
		if self._disconnected then
			return
		end
		self._disconnected = true
		Owner._listeners[Id] = nil
	end
	function Connection:Destroy()
		self:Disconnect()
	end
	return Connection
end

function Localization:Destroy()
	self._listeners = {}
	if self._preferenceConnection and type(self._preferenceConnection.Disconnect) == "function" then
		pcall(self._preferenceConnection.Disconnect, self._preferenceConnection)
	end
	self._preferenceConnection = nil
end

-- Lowercase aliases make the API pleasant in UI modules while the PascalCase
-- variants remain familiar to Roblox developers.
Localization.t = Localization.Translate
Localization.getLanguage = Localization.GetLanguage
Localization.getLanguageInfo = Localization.GetLanguageInfo
Localization.getLanguages = Localization.GetLanguages
Localization.setLanguage = Localization.SetLanguage
Localization.isFirstLaunch = Localization.IsFirstLaunch
Localization.onLanguageChanged = Localization.OnLanguageChanged
Localization.ListLanguages = Localization.listLanguages
Localization.GetSupportedLanguages = Localization.listLanguages
Localization.GetSupportedLanguageInfo = Localization.languageInfo

return Localization
