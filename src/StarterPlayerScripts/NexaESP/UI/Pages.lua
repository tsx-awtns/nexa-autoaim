local Pages = {}

function Pages.build(PageRefs, Controls)
	local OverviewPage = PageRefs.Overview
	local TargetsPage = PageRefs.Targets
	local VisualsPage = PageRefs.Visuals
	local RangePage = PageRefs.Range
	local CreateSection = Controls.CreateSection
	local CreateToggle = Controls.CreateToggle
	local CreateSlider = Controls.CreateSlider

	CreateSection(
		OverviewPage,
		"General",
		"Main ESP controls"
	)
	
	CreateToggle(
		OverviewPage,
		"ESP Enabled",
		"Enable or disable every ESP element",
		"Enabled"
	)
	
	CreateToggle(
		OverviewPage,
		"Player Names",
		"Display player names above characters",
		"ShowNames"
	)
	
	CreateToggle(
		OverviewPage,
		"Distance",
		"Display distance from your character",
		"ShowDistance"
	)
	
	CreateToggle(
		OverviewPage,
		"Health",
		"Display current and maximum health",
		"ShowHealth"
	)
	
	--==================================================
	-- TARGET PAGE
	--==================================================
	
	CreateSection(
		TargetsPage,
		"Player Filters",
		"Control who appears on ESP"
	)
	
	CreateToggle(
		TargetsPage,
		"Enemies",
		"Show players that are not on your team",
		"ShowEnemies"
	)
	
	CreateToggle(
		TargetsPage,
		"Allies",
		"Show players on your current team",
		"ShowAllies"
	)
	
	CreateToggle(
		TargetsPage,
		"Team Colors",
		"Use each player's Roblox team color",
		"UseTeamColors"
	)
	
	--==================================================
	-- VISUAL PAGE
	--==================================================
	
	CreateSection(
		VisualsPage,
		"Highlights",
		"Control the ESP appearance"
	)
	
	CreateToggle(
		VisualsPage,
		"Through Walls",
		"Keep highlights visible behind geometry",
		"ThroughWalls"
	)
	
	CreateToggle(
		VisualsPage,
		"Pulse Animation",
		"Animate highlight transparency smoothly",
		"Pulse"
	)
	
	CreateSlider(
		VisualsPage,
		"Fill Transparency",
		"Transparency inside the highlighted character",
		"FillTransparency",
		0,
		1,
		2
	)
	
	CreateSlider(
		VisualsPage,
		"Outline Transparency",
		"Transparency of the ESP outline",
		"OutlineTransparency",
		0,
		1,
		2
	)
	
	--==================================================
	-- RANGE PAGE
	--==================================================
	
	CreateSection(
		RangePage,
		"Rendering",
		"Performance and render limits"
	)
	
	CreateSlider(
		RangePage,
		"Max Distance",
		"Maximum distance at which ESP is rendered",
		"MaxDistance",
		50,
		5000,
		0,
		" studs"
	)
end

return Pages
