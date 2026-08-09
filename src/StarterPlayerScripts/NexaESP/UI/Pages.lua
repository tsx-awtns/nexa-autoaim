local Pages = {}

function Pages.build(PageRefs, Controls)
	local OverviewPage = PageRefs.Overview
	local TargetsPage = PageRefs.Targets
	local VisualsPage = PageRefs.Visuals
	local RangePage = PageRefs.Range

	Controls.CreateSection(
		OverviewPage,
		"Core controls",
		"Define the information your wolf vision surfaces first."
	)

	Controls.CreateToggle(
		OverviewPage,
		"ESP Engine",
		"Arm or disarm the complete visual system in one action.",
		"Enabled"
	)

	Controls.CreateToggleGrid(OverviewPage, {
		{
			Title = "Identity",
			Description = "Show display and account names above targets.",
			Setting = "ShowNames",
		},
		{
			Title = "Distance",
			Description = "Keep live spatial distance in your field of view.",
			Setting = "ShowDistance",
		},
		{
			Title = "Vitality",
			Description = "Expose current and maximum target health.",
			Setting = "ShowHealth",
		},
	})

	Controls.CreateSection(
		TargetsPage,
		"Visibility rules",
		"Tell the sentinel exactly which players deserve focus."
	)

	Controls.CreateToggleGrid(TargetsPage, {
		{
			Title = "Enemies",
			Description = "Surface players outside of your current team.",
			Setting = "ShowEnemies",
		},
		{
			Title = "Allies",
			Description = "Include teammates in the wolf vision field.",
			Setting = "ShowAllies",
		},
		{
			Title = "Team aura",
			Description = "Use the native Roblox team color for each marker.",
			Setting = "UseTeamColors",
		},
	})

	Controls.CreateSection(
		VisualsPage,
		"Depth and motion",
		"Refine the way every signal settles into the world."
	)

	Controls.CreateToggleGrid(VisualsPage, {
		{
			Title = "X-ray depth",
			Description = "Keep highlights readable through level geometry.",
			Setting = "ThroughWalls",
		},
		{
			Title = "Pulse field",
			Description = "Give active highlights a subtle living rhythm.",
			Setting = "Pulse",
		},
	})

	Controls.CreateSliderGrid(VisualsPage, {
		{
			Title = "Fill opacity",
			Description = "Control the inner highlight density.",
			Setting = "FillTransparency",
			Min = 0,
			Max = 1,
			Decimals = 2,
		},
		{
			Title = "Edge opacity",
			Description = "Control the marker outline density.",
			Setting = "OutlineTransparency",
			Min = 0,
			Max = 1,
			Decimals = 2,
		},
	})

	Controls.CreateSection(
		RangePage,
		"Render horizon",
		"Set how far the sentinel looks before it chooses to stay silent."
	)

	Controls.CreateSlider(
		RangePage,
		"Maximum distance",
		"Targets beyond this distance stay outside the visual field.",
		"MaxDistance",
		50,
		5000,
		0,
		" studs"
	)
end

return Pages
