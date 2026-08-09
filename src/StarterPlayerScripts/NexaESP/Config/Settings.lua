local Settings = {}

function Settings.new()
	return {
		Enabled = false,
	
		ShowEnemies = true,
		ShowAllies = false,
	
		ShowNames = true,
		ShowDistance = true,
		ShowHealth = true,
	
		ThroughWalls = true,
		UseTeamColors = false,
		Pulse = true,
	
		MaxDistance = 1500,
	
		FillTransparency = 0.72,
		OutlineTransparency = 0,
	
		EnemyColor = Color3.fromRGB(255, 85, 115),
		AllyColor = Color3.fromRGB(80, 225, 160),

		-- Third Eye is a peripheral HUD extension of ESP. It shares the existing
		-- enemy/team filters and remains inactive until the ESP master switch is on.
		ThirdEyeEnabled = true,
		ThirdEyeShowLabels = true,
		ThirdEyePulse = true,
		ThirdEyeMaxDistance = 650,

		-- Aim Assist is intentionally opt-in.  It has its own distance and
		-- visibility filters so ESP settings never silently change aim behavior.
		AimEnabled = false,
		AimMode = "Radius",
		-- Kept separate from acquisition: players can tune the radius without
		-- permanently drawing an aim overlay over their game.
		AimShowRadius = false,
		AimAutoShoot = false,
		-- Adaptive lets the aim runtime use the equipped Tool's declared fire
		-- behavior (or a game-specific controller hook). Hold and Tap remain
		-- explicit overrides for automatic and semi-automatic weapons.
		AimFireStyle = "Adaptive",
		AimZoom = false,
		AimRadius = 180,
		AimMaxDistance = 1500,
		AimSpeed = 16,
		AimAccuracy = 100,
		AimTargetPart = "Head",
		AimThroughWalls = false,
	}
end

return Settings
