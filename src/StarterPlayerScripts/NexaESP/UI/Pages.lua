local Pages = {}

local function callMethod(Object, Names, ...)
	if type(Object) ~= "table" then
		return nil
	end

	for _, Name in ipairs(Names) do
		local Method = Object[Name]
		if type(Method) == "function" then
			local Success, First, Second = pcall(Method, Object, ...)
			if Success then
				return First, Second
			end
		end
	end

	return nil
end

local function translate(I18n, Key, Fallback, Parameters)
	local Result = callMethod(I18n, { "t", "Translate" }, Key, Parameters)

	if type(Result) == "string"
		and Result ~= ""
		and Result ~= Key
		and Result ~= "[" .. Key .. "]" then
		return Result
	end

	return Fallback
end

local function openSection(Navigation, Name, EspPage)
	if type(Navigation) ~= "table" then
		return
	end

	local Open = Navigation.OpenSection or Navigation.SwitchPage
	if type(Open) ~= "function" then
		return
	end

	local Success = pcall(Open, Name, EspPage)
	if not Success then
		pcall(Open, Navigation, Name, EspPage)
	end
end

local function getPlayerProfile(Context, I18n)
	local Player = type(Context) == "table" and Context.LocalPlayer or nil

	if type(Player) ~= "userdata" and type(Player) ~= "table" then
		return {
			DisplayName = "Player",
			Username = "Player",
			Status = translate(I18n, "home.returning", "Your workspace is ready."),
		}
	end

	local DisplayName = Player.DisplayName
	if type(DisplayName) ~= "string" or DisplayName == "" then
		DisplayName = Player.Name
	end

	local Username = Player.Name
	if type(Username) ~= "string" or Username == "" then
		Username = DisplayName or "Player"
	end

	local AccountAge = tonumber(Player.AccountAge)
	local Status = translate(I18n, "home.returning", "Your workspace is ready.")
	if AccountAge then
		Status = Status .. " " .. translate(I18n, "home.accountAgeValue", "{days} days on Roblox.", {
			days = AccountAge,
		})
	end

	local UserId = tonumber(Player.UserId)

	return {
		DisplayName = DisplayName or "Player",
		Username = Username,
		Handle = Username,
		Status = Status,
		UserId = UserId,
	}
end

local function getLanguageOptions(I18n)
	local Languages = callMethod(I18n, { "getLanguages", "GetLanguages" })
	local Options = {}

	if type(Languages) == "table" then
		for _, Language in ipairs(Languages) do
			if type(Language) == "table" then
				local Code = Language.Code or Language.code or Language.Value or Language.value
				local Label = Language.NativeName or Language.nativeName or Language.Name or Language.name

				if type(Code) == "string" and type(Label) == "string" then
					table.insert(Options, {
						Value = Code,
						Label = Label,
					})
				end
			elseif type(Language) == "string" then
				table.insert(Options, {
					Value = Language,
					Label = Language,
				})
			end
		end
	end

	if #Options == 0 then
		Options = {
			{ Value = "en", Label = "English" },
			{ Value = "de", Label = "Deutsch" },
			{ Value = "es", Label = "Espanol" },
			{ Value = "fr", Label = "Francais" },
		}
	end

	return Options
end

function Pages.build(PageRefs, Controls, Navigation, I18n, Preferences, Context, Options)
	PageRefs = type(PageRefs) == "table" and PageRefs or {}
	Controls = type(Controls) == "table" and Controls or {}
	Options = type(Options) == "table" and Options or {}
	local Settings = type(Options.Settings) == "table" and Options.Settings or {}

	local HomePage = PageRefs.Home
	local EspPages = PageRefs.ESP or {}
	local OverviewPage = EspPages.Overview
	local TargetsPage = EspPages.Targets
	local EnginePage = EspPages.Engine
	local RangePage = EspPages.Range
	local ThirdEyePage = EspPages.ThirdEye
	local AutoAimPage = PageRefs.AutoAim
	local SettingsPage = PageRefs.Settings

	-- Auto Aim must remain usable if an executor briefly serves a mixed module
	-- cache while the optional Third Eye page is updated.  Do not let a missing
	-- optional ESP subpage abort the entire page build.
	if not (HomePage and OverviewPage and TargetsPage and EnginePage and RangePage and AutoAimPage and SettingsPage) then
		warn("[Nexa Wolf] UI pages were not created by the navigator.")
		return
	end

	local T = function(Key, Fallback, Parameters)
		return translate(I18n, Key, Fallback, Parameters)
	end

	local IsFirstLaunch = callMethod(I18n, { "isFirstLaunch", "IsFirstLaunch" })
	if IsFirstLaunch == nil then
		IsFirstLaunch = callMethod(Preferences, { "isFirstLaunch", "IsFirstLaunch" })
	end

	local Profile = getPlayerProfile(Context, I18n)
	local Greeting = T("home.welcome", "Welcome, {name}", {
		name = Profile.DisplayName,
	})
	local WelcomeSubtitle = IsFirstLaunch == true
		and T("home.firstLaunch", "Your wolf console is ready.")
		or T("home.returning", "Your workspace is ready.")

	-- Home keeps the player-facing entry point separate from ESP configuration.
	Controls.CreateWelcome(HomePage, Greeting, WelcomeSubtitle)
	Controls.CreateProfile(HomePage, Profile)
	Controls.CreateSection(
		HomePage,
		T("home.modules", "Modules"),
		T("home.espDescription", "Open a workspace to continue.")
	)
	Controls.CreateActionGrid(HomePage, {
		{
			Title = T("nav.esp", "ESP"),
			Description = T("home.espDescription", "Configure visual player markers."),
			Callback = function()
				openSection(Navigation, "ESP", "Overview")
			end,
		},
		{
			Title = T("nav.autoAim", "Auto Aim"),
			Description = T("home.autoAimDescription", "Configure local camera guidance for your own game."),
			Callback = function()
				openSection(Navigation, "AutoAim")
			end,
		},
		{
			Title = T("nav.settings", "Settings"),
			Description = T("settings.description", "Personalize your NEXA workspace."),
			Callback = function()
				openSection(Navigation, "Settings")
			end,
		},
	})

	-- ESP has its own subpages. Every control retains the prior settings key so
	-- the rendering controller continues to receive the same configuration.
	Controls.CreateSection(
		OverviewPage,
		T("esp.overview", "Overview"),
		T("esp.description", "Choose which player information appears in your view.")
	)
	Controls.CreateToggle(
		OverviewPage,
		T("esp.engine", "ESP Engine"),
		T("esp.engineHint", "Enable or disable all visual markers in one action."),
		"Enabled"
	)
	Controls.CreateToggleGrid(OverviewPage, {
		{
			Title = T("esp.showNames", "Names"),
			Description = T("esp.showNamesHint", "Show player and display names above targets."),
			Setting = "ShowNames",
		},
		{
			Title = T("esp.showDistance", "Distance"),
			Description = T("esp.showDistanceHint", "Keep each target's distance in view."),
			Setting = "ShowDistance",
		},
		{
			Title = T("esp.showHealth", "Health"),
			Description = T("esp.showHealthHint", "Show current and maximum target health."),
			Setting = "ShowHealth",
		},
	})

	Controls.CreateSection(
		TargetsPage,
		T("esp.team", "Target filters"),
		T("esp.description", "Choose the players that enter your field of view.")
	)
	Controls.CreateToggleGrid(TargetsPage, {
		{
			Title = T("esp.enemies", "Enemy targets"),
			Description = T("esp.enemiesHint", "Show players outside your current team."),
			Setting = "ShowEnemies",
		},
		{
			Title = T("esp.allies", "Team members"),
			Description = T("esp.alliesHint", "Include players on your current team."),
			Setting = "ShowAllies",
		},
		{
			Title = T("esp.teamColors", "Team colors"),
			Description = T("esp.teamColorsHint", "Use the target's team color when available."),
			Setting = "UseTeamColors",
		},
	})

	Controls.CreateSection(
		EnginePage,
		T("nav.engine", "Engine"),
		T("engine.description", "Shared controls for the NEXA runtime.")
	)
	Controls.CreateToggleGrid(EnginePage, {
		{
			Title = T("esp.throughWalls", "Through walls"),
			Description = T("esp.throughWallsHint", "Keep markers visible behind geometry."),
			Setting = "ThroughWalls",
		},
		{
			Title = T("esp.pulse", "Pulse"),
			Description = T("esp.pulseHint", "Give active markers a subtle motion."),
			Setting = "Pulse",
		},
	})
	Controls.CreateSliderGrid(EnginePage, {
		{
			Title = T("esp.fill", "Fill opacity"),
			Description = T("esp.fillHint", "Adjust the inside strength of each marker."),
			Setting = "FillTransparency",
			Min = 0,
			Max = 1,
			Decimals = 2,
		},
		{
			Title = T("esp.outline", "Outline opacity"),
			Description = T("esp.outlineHint", "Adjust the outside edge of each marker."),
			Setting = "OutlineTransparency",
			Min = 0,
			Max = 1,
			Decimals = 2,
		},
	})

	Controls.CreateSection(
		RangePage,
		T("esp.distance", "Distance"),
		T("esp.maxDistanceHint", "Limit visuals to nearby targets.")
	)
	Controls.CreateSlider(
		RangePage,
		T("esp.maxDistance", "Maximum distance"),
		T("esp.maxDistanceHint", "Limit visuals to nearby targets."),
		"MaxDistance",
		50,
		5000,
		0,
		" Studs"
	)

	if ThirdEyePage then
		Controls.CreateSection(
			ThirdEyePage,
			T("thirdEye.title", "Third Eye"),
			T("thirdEye.description", "Keep discreet peripheral cues for players outside your view.")
		)
		Controls.CreateToggle(
			ThirdEyePage,
			T("thirdEye.enabled", "Peripheral awareness"),
			T("thirdEye.enabledHint", "Show edge cues for valid targets outside the active camera view."),
			"ThirdEyeEnabled"
		)
		Controls.CreateToggleGrid(ThirdEyePage, {
			{
				Title = T("thirdEye.labels", "Cue labels"),
				Description = T("thirdEye.labelsHint", "Show a compact player and distance label below each cue."),
				Setting = "ThirdEyeShowLabels",
			},
			{
				Title = T("thirdEye.pulse", "Proximity pulse"),
				Description = T("thirdEye.pulseHint", "Make closer threats pulse faster and more brightly."),
				Setting = "ThirdEyePulse",
			},
		})
		Controls.CreateSlider(
			ThirdEyePage,
			T("thirdEye.range", "Awareness range"),
			T("thirdEye.rangeHint", "Limit peripheral cues to nearby valid targets."),
			"ThirdEyeMaxDistance",
			50,
			2500,
			0,
			" Studs"
		)
		Controls.CreateSection(
			ThirdEyePage,
			T("thirdEye.filters", "Target filters"),
			T("thirdEye.filtersHint", "Third Eye follows the enemy and team filters from the Targets tab.")
		)
	end

	-- Aim Assist deliberately owns only local camera guidance.  The runtime
	-- module evaluates these values live, while equipped tools and the game
	-- server remain responsible for activation, hit validation and damage.
	Controls.CreateWelcome(
		AutoAimPage,
		T("autoAim.title", "Aim Assist"),
		T("autoAim.description", "Tune local camera guidance for your own game.")
	)
	Controls.CreateSection(
		AutoAimPage,
		T("autoAim.engine", "Aim Assist"),
		T("autoAim.engineHint", "Enable local target guidance when you need it.")
	)
	Controls.CreateToggle(
		AutoAimPage,
		T("autoAim.enabled", "Aim Assist"),
		T("autoAim.enabledHint", "Guide the camera toward an eligible target."),
		"AimEnabled"
	)
	Controls.CreateSelect(
		AutoAimPage,
		T("autoAim.mode", "Acquisition mode"),
		T("autoAim.modeHint", "Snap aims directly; radius lock acquires only targets near the reticle."),
		Settings.AimMode or "Radius",
		{
			{ Value = "Radius", Label = T("autoAim.radiusLock", "Radius lock") },
			{ Value = "Snap", Label = T("autoAim.snap", "Snap camera") },
		},
		function(Value)
			Settings.AimMode = Value == "Snap" and "Snap" or "Radius"
		end
	)
	Controls.CreateSelect(
		AutoAimPage,
		T("autoAim.targetPart", "Target area"),
		T("autoAim.targetPartHint", "Choose a head or body point when it exists."),
		Settings.AimTargetPart or "Head",
		{
			{ Value = "Head", Label = T("autoAim.head", "Head") },
			{ Value = "Body", Label = T("autoAim.body", "Body") },
		},
		function(Value)
			Settings.AimTargetPart = Value == "Body" and "Body" or "Head"
		end
	)
	Controls.CreateToggle(
		AutoAimPage,
		T("autoAim.showRadius", "Show lock radius"),
		T("autoAim.showRadiusHint", "Draw the active Radius lock area around the reticle."),
		"AimShowRadius"
	)
	Controls.CreateSelect(
		AutoAimPage,
		T("autoAim.fireStyle", "Fire style"),
		T("autoAim.fireStyleHint", "Adaptive uses the equipped Tool's attributes or your weapon controller. Hold keeps automatic M1 held; Tap repeats clicks for semi-auto or sniper weapons."),
		Settings.AimFireStyle or "Adaptive",
		{
			{ Value = "Adaptive", Label = T("autoAim.adaptive", "Adaptive") },
			{ Value = "Hold", Label = T("autoAim.hold", "Hold M1") },
			{ Value = "Tap", Label = T("autoAim.tap", "Repeat tap") },
		},
		function(Value)
			if Value == "Hold" or Value == "Tap" then
				Settings.AimFireStyle = Value
			else
				Settings.AimFireStyle = "Adaptive"
			end
		end
	)
	Controls.CreateToggleGrid(AutoAimPage, {
		{
			Title = T("autoAim.autoShoot", "Auto shoot"),
			Description = T("autoAim.autoShootHint", "Activates only your equipped Tool while locked."),
			Setting = "AimAutoShoot",
		},
		{
			Title = T("autoAim.zoom", "Aim zoom"),
			Description = T("autoAim.zoomHint", "Temporarily narrows the camera while a target is locked."),
			Setting = "AimZoom",
		},
		{
			Title = T("autoAim.throughWalls", "Through-wall targeting"),
			Description = T("autoAim.throughWallsHint", "Selection only; the server must still validate every hit."),
			Setting = "AimThroughWalls",
		},
	})
	Controls.CreateSection(
		AutoAimPage,
		T("autoAim.filters", "Team safety"),
		T("autoAim.filtersHint", "Same-team players and players marked NexaAlly are always excluded.")
	)
	Controls.CreateSliderGrid(AutoAimPage, {
		{
			Title = T("autoAim.radius", "Lock radius"),
			Description = T("autoAim.radiusHint", "Screen-space radius used by Radius lock."),
			Setting = "AimRadius",
			Min = 25,
			Max = 700,
			Decimals = 0,
			Suffix = " px",
		},
		{
			Title = T("autoAim.maxDistance", "Maximum distance"),
			Description = T("autoAim.maxDistanceHint", "Ignore candidates beyond this distance."),
			Setting = "AimMaxDistance",
			Min = 50,
			Max = 5000,
			Decimals = 0,
			Suffix = " studs",
		},
	})
	Controls.CreateSliderGrid(AutoAimPage, {
		{
			Title = T("autoAim.speed", "Aim speed"),
			Description = T("autoAim.speedHint", "How quickly Radius lock turns the camera."),
			Setting = "AimSpeed",
			Min = 1,
			Max = 40,
			Decimals = 0,
			Suffix = "x",
		},
		{
			Title = T("autoAim.accuracy", "Accuracy"),
			Description = T("autoAim.accuracyHint", "Lower values add a small, controlled spread."),
			Setting = "AimAccuracy",
			Min = 0,
			Max = 100,
			Decimals = 0,
			Suffix = "%",
		},
	})

	Controls.CreateSection(
		SettingsPage,
		T("settings.title", "Settings"),
		T("settings.description", "Personalize your NEXA workspace.")
	)

	local CurrentLanguage = callMethod(I18n, { "getLanguage", "GetLanguage" }) or "en"
	Controls.CreateSelect(
		SettingsPage,
		T("settings.language", "Language"),
		T("settings.languageHint", "Choose the language used across this interface."),
		CurrentLanguage,
		getLanguageOptions(I18n),
		function(LanguageCode)
			local Saved = callMethod(I18n, { "setLanguage", "SetLanguage" }, LanguageCode)
			if Saved == false then
				return
			end

			if type(Options.OnLanguageChanged) == "function" then
				Options.OnLanguageChanged(LanguageCode)
			end
		end
	)
	Controls.CreateSection(
		SettingsPage,
		T("settings.storage", "Storage"),
		T("settings.storageHint", "Preferences are remembered when your executor supports local files.")
	)
end

return Pages
