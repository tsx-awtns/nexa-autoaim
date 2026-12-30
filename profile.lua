local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local isMobile = UserInputService.TouchEnabled

local function copyText(text)
    if type(setclipboard) == "function" then
        local ok = pcall(setclipboard, text)
        if ok then return true, "setclipboard" end
    end
    if type(writefile) == "function" then
        local ok = pcall(writefile, "wl2_report.txt", text)
        if ok then return true, "writefile" end
    end
    return false, "failed"
end

local function try(fn, ...)
    local ok, res = pcall(fn, ...)
    if ok then return res end
    return nil
end

local function firstNonNil(...)
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if v ~= nil and v ~= "" then return v end
    end
    return nil
end

local function scanAttributes()
    local out = {}
    pcall(function()
        for _, name in ipairs(LocalPlayer:GetAttributes()) do
            out[name] = LocalPlayer:GetAttribute(name)
        end
    end)
    return next(out) and out or nil
end

local function scanValueBase()
    local out = {}
    local roots = {LocalPlayer, LocalPlayer:FindFirstChild("PlayerGui"), game:GetService("ReplicatedStorage"), workspace}
    for _, root in ipairs(roots) do
        if root then
            pcall(function()
                for _, obj in ipairs(root:GetDescendants()) do
                    if obj:IsA("ValueBase") then
                        local v = obj.Value
                        if type(v) == "string" or type(v) == "number" then
                            out[obj.Name] = v
                        end
                    end
                end
            end)
        end
    end
    return next(out) and out or nil
end

local function scanGC()
    if type(getgc) ~= "function" then return nil end
    local keys = {"Level","Clan","Breathing","BloodDemonArt","Race","Mastery","Prestige","Sword","Weapon","Buffs","Debuffs","Yen","Exp","XP","Strength","Speed","Durability","Health"}
    local best, bestScore = nil, 0
    pcall(function()
        for _, obj in ipairs(getgc(true)) do
            if type(obj) == "table" then
                local score = 0
                for _, k in ipairs(keys) do
                    if rawget(obj, k) ~= nil then score = score + 1 end
                end
                if score > bestScore then best, bestScore = obj, score end
            end
        end
    end)
    if not best or bestScore < 2 then return nil end
    local out = {}
    for _, k in ipairs(keys) do
        if rawget(best, k) ~= nil then out[k] = rawget(best, k) end
    end
    return out
end

local function scanTools()
    local out = {}
    local char = LocalPlayer.Character
    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return nil end
    out["_EquippedTool"] = tool.Name
    return out
end
local remoteLog = {}
local function startRemoteSpy()
    pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            if getnamecallmethod() == "FireServer" or getnamecallmethod() == "InvokeServer" then
                if #remoteLog < 200 then table.insert(remoteLog, tostring(self)) end
            end
            return old(self, ...)
        end)
    end)
end

local function getCharacterStats()
    local out = {Humanoid="Unknown", Health="Unknown", MaxHealth="Unknown", WalkSpeed="Unknown", Position="Unknown", Tool="Unknown"}
    local char = LocalPlayer.Character
    if not char then return out end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        out.Humanoid = hum.Name
        out.Health = tostring(math.floor(hum.Health))
        out.MaxHealth = tostring(math.floor(hum.MaxHealth))
        out.WalkSpeed = tostring(hum.WalkSpeed)
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then out.Position = string.format("%.0f, %.0f, %.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then out.Tool = tool.Name end
    return out
end

local function getServerMeta()
    local ping = 0
    pcall(function()
        local item = Stats.Network.ServerStatsItem["Data Ping"]
        if item then ping = math.floor(item:GetValue()) end
    end)
    local sec = math.floor(workspace.DistributedGameTime or 0)
    local execName = "Unknown"
    if type(identifyexecutor) == "function" then
        local ok, name = pcall(identifyexecutor)
        if ok and type(name) == "string" then execName = name end
    end
    return {
        PlaceId = tostring(game.PlaceId),
        JobId = tostring(game.JobId),
        Version = tostring(game.PlaceVersion),
        Players = #Players:GetPlayers() .. "/" .. Players.MaxPlayers,
        Time = string.format("%dh %dm", math.floor(sec/3600), math.floor((sec%3600)/60)),
        Ping = ping .. " ms",
        Executor = execName
    }
end

local function getPlayerData()
    local sources = {
        {n="Attributes", d=try(scanAttributes)},
        {n="ValueBase", d=try(scanValueBase)},
        {n="GC", d=try(scanGC)},
        {n="Tools", d=try(scanTools)}
    }
    local used = {}
    local function pick(keys)
        for _, src in ipairs(sources) do
            if src.d then
                for _, k in ipairs(keys) do
                    if src.d[k] ~= nil then
                        used[src.n] = (used[src.n] or 0) + 1
                        return src.d[k]
                    end
                end
            end
        end
        return nil
    end

    local d = {Name=LocalPlayer.Name, UserId=tostring(LocalPlayer.UserId)}
    d.Level = firstNonNil(pick({"Level","Lvl"}), "Unknown")
    d.Clan = firstNonNil(pick({"Clan","Family"}), "Unknown")
    d.Breathing = firstNonNil(pick({"Breathing","Breath"}), "Unknown")
    d.BloodDemonArt = firstNonNil(pick({"BloodDemonArt","BDA"}), "Unknown")
    d.Race = firstNonNil(pick({"Race","Path"}), "Unknown")
    d.Sword = firstNonNil(pick({"Sword","Weapon"}), "Unknown")
    d.Mastery = firstNonNil(pick({"Mastery"}), "Unknown")
    d.Prestiges = firstNonNil(pick({"Prestige","Prestiges"}), "Unknown")
    d.Buffs = firstNonNil(pick({"Buffs"}), "None")
    d.Debuffs = firstNonNil(pick({"Debuffs"}), "None")

    local s = {}
    for k, v in pairs(used) do table.insert(s, k .. "(" .. v .. ")") end
    d._sources = #s > 0 and table.concat(s, ", ") or "None"
    d._spy = #remoteLog
    return d
end
local function buildReport()
    local m = getServerMeta()
    local d = getPlayerData()
    local c = getCharacterStats()
    return table.concat({
        "=== WL2 PROFILE REPORT ===",
        "PlaceId: " .. m.PlaceId,
        "JobId: " .. m.JobId,
        "Version: " .. m.Version,
        "Players: " .. m.Players,
        "Session: " .. m.Time,
        "Ping: " .. m.Ping,
        "Executor: " .. m.Executor,
        "Sources: " .. d._sources .. " | RemoteLogs: " .. d._spy,
        "---",
        "Name: " .. d.Name .. " (" .. d.UserId .. ")",
        "Level: " .. tostring(d.Level) .. " | Prestige: " .. tostring(d.Prestiges) .. " | Mastery: " .. tostring(d.Mastery),
        "Race: " .. tostring(d.Race) .. " | Clan: " .. tostring(d.Clan),
        "Breathing: " .. tostring(d.Breathing) .. " | BDA: " .. tostring(d.BloodDemonArt),
        "Sword: " .. tostring(d.Sword) .. " | Tool: " .. tostring(c.Tool),
        "Buffs: " .. tostring(d.Buffs) .. " | Debuffs: " .. tostring(d.Debuffs),
        "HP: " .. c.Health .. "/" .. c.MaxHealth .. " | Speed: " .. c.WalkSpeed,
        "Pos: " .. c.Position,
        "=========================="
    }, "\n")
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WL2_ProfileReport"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 56, 0, 56)
ToggleBtn.Position = UDim2.new(0, 20, 0.5, -28)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 255)
ToggleBtn.Text = "WL2"
ToggleBtn.TextColor3 = Color3.new(1,1,1)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 14)

local Main = Instance.new("Frame")
Main.Size = isMobile and UDim2.new(0.92, 0, 0.82, 0) or UDim2.new(0, 500, 0, 600)
Main.Position = isMobile and UDim2.new(0.04, 0, 0.09, 0) or UDim2.new(0.5, -250, 0.5, -300)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "WL2 Profile Report"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 34, 0, 34)
CloseBtn.Position = UDim2.new(1, -42, 0.5, -17)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local Body = Instance.new("TextBox")
Body.Size = UDim2.new(1, -20, 1, -110)
Body.Position = UDim2.new(0, 10, 0, 50)
Body.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
Body.TextColor3 = Color3.fromRGB(220, 225, 235)
Body.Font = Enum.Font.Code
Body.TextSize = 12
Body.TextEditable = false
Body.MultiLine = true
Body.ClearTextOnFocus = false
Body.TextXAlignment = Enum.TextXAlignment.Left
Body.TextYAlignment = Enum.TextYAlignment.Top
Body.Text = buildReport()
Body.Parent = Main
Instance.new("UICorner", Body).CornerRadius = UDim.new(0, 8)

local CopyBtn = Instance.new("TextButton")
CopyBtn.Size = UDim2.new(0.55, -15, 0, 42)
CopyBtn.Position = UDim2.new(0, 10, 1, -52)
CopyBtn.BackgroundColor3 = Color3.fromRGB(60, 140, 255)
CopyBtn.Text = "Copy Report"
CopyBtn.TextColor3 = Color3.new(1,1,1)
CopyBtn.Font = Enum.Font.GothamBold
CopyBtn.Parent = Main
Instance.new("UICorner", CopyBtn).CornerRadius = UDim.new(0, 8)

local RefreshBtn = Instance.new("TextButton")
RefreshBtn.Size = UDim2.new(0.45, -15, 0, 42)
RefreshBtn.Position = UDim2.new(0.55, 5, 1, -52)
RefreshBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
RefreshBtn.Text = "Refresh"
RefreshBtn.TextColor3 = Color3.new(1,1,1)
RefreshBtn.Font = Enum.Font.GothamBold
RefreshBtn.Parent = Main
Instance.new("UICorner", RefreshBtn).CornerRadius = UDim.new(0, 8)

CopyBtn.MouseButton1Click:Connect(function()
    local ok, m = copyText(buildReport())
    CopyBtn.Text = ok and "Copied!" or "Saved File"
    task.wait(1.5)
    CopyBtn.Text = "Copy Report"
end)

RefreshBtn.MouseButton1Click:Connect(function()
    Body.Text = buildReport()
end)

ToggleBtn.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

startRemoteSpy()