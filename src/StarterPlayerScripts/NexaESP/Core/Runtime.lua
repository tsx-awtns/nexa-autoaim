local Runtime = {}

function Runtime.new()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")

	local LocalPlayer = Players.LocalPlayer
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

	return {
		Players = Players,
		RunService = RunService,
		TweenService = TweenService,
		UserInputService = UserInputService,
		LocalPlayer = LocalPlayer,
		PlayerGui = PlayerGui,
	}
end

return Runtime
