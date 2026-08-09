local Pages = {}

function Pages.build(PageRefs, Controls)
	local OverviewPage = PageRefs.Overview
	local TargetsPage = PageRefs.Targets
	local VisualsPage = PageRefs.Visuals
	local RangePage = PageRefs.Range

	Controls.CreateSection(
		OverviewPage,
		"Schnellstart",
		"Aktiviere den Wolf-Blick und waehle die Infos fuer jedes Ziel."
	)

	Controls.CreateToggle(
		OverviewPage,
		"ESP aktiv",
		"Schaltet alle visuellen Marker mit einem Klick ein oder aus.",
		"Enabled"
	)

	Controls.CreateToggleGrid(OverviewPage, {
		{
			Title = "Namen",
			Description = "Zeigt Anzeigenamen und Spielernamen am Ziel.",
			Setting = "ShowNames",
		},
		{
			Title = "Distanz",
			Description = "Blendet die Entfernung zum Ziel in Studs ein.",
			Setting = "ShowDistance",
		},
		{
			Title = "Leben",
			Description = "Zeigt aktuelle und maximale Gesundheit.",
			Setting = "ShowHealth",
		},
	})

	Controls.CreateSection(
		TargetsPage,
		"Zielauswahl",
		"Lege fest, welche Spieler in deinem Blickfeld erscheinen."
	)

	Controls.CreateToggleGrid(TargetsPage, {
		{
			Title = "Gegner",
			Description = "Markiert Spieler ausserhalb deines Teams.",
			Setting = "ShowEnemies",
		},
		{
			Title = "Team",
			Description = "Zeigt auch die Spieler deines Teams an.",
			Setting = "ShowAllies",
		},
		{
			Title = "Teamfarben",
			Description = "Nutzt die Roblox-Teamfarbe fuer Marker.",
			Setting = "UseTeamColors",
		},
	})

	Controls.CreateSection(
		VisualsPage,
		"Darstellung",
		"Passe Tiefe, Bewegung und die Staerke deiner Marker an."
	)

	Controls.CreateToggleGrid(VisualsPage, {
		{
			Title = "Durch Waende",
			Description = "Marker bleiben auch hinter Objekten sichtbar.",
			Setting = "ThroughWalls",
		},
		{
			Title = "Puls",
			Description = "Aktive Marker erhalten eine sanfte Bewegung.",
			Setting = "Pulse",
		},
	})

	Controls.CreateSliderGrid(VisualsPage, {
		{
			Title = "Fuellung",
			Description = "Staerke der inneren Markierung.",
			Setting = "FillTransparency",
			Min = 0,
			Max = 1,
			Decimals = 2,
		},
		{
			Title = "Kontur",
			Description = "Staerke der aeusseren Linie.",
			Setting = "OutlineTransparency",
			Min = 0,
			Max = 1,
			Decimals = 2,
		},
	})

	Controls.CreateSection(
		RangePage,
		"Reichweite",
		"Bestimme, wie weit der Wolf-Blick nach Zielen sucht."
	)

	Controls.CreateSlider(
		RangePage,
		"Maximale Distanz",
		"Ziele ausserhalb dieses Radius werden nicht dargestellt.",
		"MaxDistance",
		50,
		5000,
		0,
		" Studs"
	)
end

return Pages
