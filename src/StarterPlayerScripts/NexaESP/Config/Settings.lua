local Settings = {}

function Settings.new()
	return {
		Enabled = true,
	
		ShowEnemies = true,
		ShowAllies = false,
	
		ShowNames = true,
		ShowDistance = true,
		ShowHealth = true,
	
		ThroughWalls = true,
		UseTeamColors = false,
		Pulse = true,
	
		MaxDis
		
		tance = 1500,
	
		FillTransparency = 0.72,
		OutlineTransparency = 0,
	
		EnemyColor = Color3.fromRGB(255, 85, 115),
		AllyColor = Color3.fromRGB(80, 225, 160),
	}
end

return Settings
