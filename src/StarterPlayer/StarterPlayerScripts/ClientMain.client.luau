--!strict
-- Client HUD, Wave Timer, and Build/Upgrade/Rebirth panel for Outpost: Zombie Survival Tycoon.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local UITheme = require(Shared:WaitForChild("UITheme"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateRemote = remotes:WaitForChild("StateUpdate") :: RemoteEvent
local waveRemote = remotes:WaitForChild("WaveUpdate") :: RemoteEvent
local buyBuildingRemote = remotes:WaitForChild("BuyBuilding") :: RemoteEvent
local upgradeToolRemote = remotes:WaitForChild("UpgradeTool") :: RemoteEvent
local rebirthRemote = remotes:WaitForChild("RequestRebirth") :: RemoteEvent

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "OutpostHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local function addCorner(parent: Instance, radius: UDim?)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius or UITheme.CornerRadius
	c.Parent = parent
end

local function makeLabel(parent: Instance, text: string, size: UDim2, pos: UDim2, textSize: number, color: Color3, font: Enum.Font?): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Size = size
	lbl.Position = pos
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextSize = textSize
	lbl.TextColor3 = color
	lbl.Font = font or UITheme.FontBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = parent
	return lbl
end

-- Top Wave Banner
local waveBar = Instance.new("Frame")
waveBar.Size = UDim2.new(0, 320, 0, 48)
waveBar.Position = UDim2.new(0.5, -160, 0, 14)
waveBar.BackgroundColor3 = UITheme.Surface
waveBar.BorderSizePixel = 0
waveBar.Parent = screenGui
addCorner(waveBar)

local waveLabel = makeLabel(waveBar, "DAY • WAVE 1 • 90s", UDim2.new(1, -20, 1, 0), UDim2.new(0, 10, 0, 0), 16, UITheme.AccentGold, UITheme.FontBold)
waveLabel.TextXAlignment = Enum.TextXAlignment.Center

-- Top-Left Resources Panel
local resPanel = Instance.new("Frame")
resPanel.Size = UDim2.new(0, 220, 0, 128)
resPanel.Position = UDim2.new(0, 16, 0, 14)
resPanel.BackgroundColor3 = UITheme.Surface
resPanel.BorderSizePixel = 0
resPanel.Parent = screenGui
addCorner(resPanel)

local cashLabel = makeLabel(resPanel, "Cash: $0", UDim2.new(1, -20, 0, 26), UDim2.new(0, 12, 0, 10), 16, UITheme.AccentGreen)
local woodLabel = makeLabel(resPanel, "Wood: 0", UDim2.new(1, -20, 0, 24), UDim2.new(0, 12, 0, 38), 14, UITheme.TextPrimary, UITheme.FontMedium)
local scrapLabel = makeLabel(resPanel, "Scrap: 0", UDim2.new(1, -20, 0, 24), UDim2.new(0, 12, 0, 62), 14, UITheme.AccentBlue, UITheme.FontMedium)
local rebirthLabel = makeLabel(resPanel, "Rebirths: 0 (x1.0)", UDim2.new(1, -20, 0, 24), UDim2.new(0, 12, 0, 90), 13, UITheme.AccentPurple, UITheme.FontMedium)

-- Toggle Build Menu Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 140, 0, 42)
toggleBtn.Position = UDim2.new(1, -156, 0, 16)
toggleBtn.BackgroundColor3 = UITheme.AccentBlue
toggleBtn.Text = "OUTPOST BUILD"
toggleBtn.TextColor3 = UITheme.Background
toggleBtn.Font = UITheme.FontBold
toggleBtn.TextSize = 14
toggleBtn.BorderSizePixel = 0
toggleBtn.Parent = screenGui
addCorner(toggleBtn)

-- Right-side Build & Upgrade Panel
local buildPanel = Instance.new("Frame")
buildPanel.Size = UDim2.new(0, 290, 0, 410)
buildPanel.Position = UDim2.new(1, -306, 0, 68)
buildPanel.BackgroundColor3 = UITheme.Background
buildPanel.BorderSizePixel = 0
buildPanel.Visible = false
buildPanel.Parent = screenGui
addCorner(buildPanel)

toggleBtn.MouseButton1Click:Connect(function()
	buildPanel.Visible = not buildPanel.Visible
end)

makeLabel(buildPanel, "BUILD & UPGRADE", UDim2.new(1, -20, 0, 30), UDim2.new(0, 12, 0, 8), 15, UITheme.TextPrimary)

local toolBtn = Instance.new("TextButton")
toolBtn.Size = UDim2.new(1, -24, 0, 36)
toolBtn.Position = UDim2.new(0, 12, 0, 42)
toolBtn.BackgroundColor3 = UITheme.AccentGold
toolBtn.TextColor3 = UITheme.Background
toolBtn.Font = UITheme.FontBold
toolBtn.TextSize = 13
toolBtn.Text = "Upgrade Tool"
toolBtn.BorderSizePixel = 0
toolBtn.Parent = buildPanel
addCorner(toolBtn)

toolBtn.MouseButton1Click:Connect(function()
	upgradeToolRemote:FireServer()
end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -24, 1, -138)
scroll.Position = UDim2.new(0, 12, 0, 86)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 6
scroll.CanvasSize = UDim2.new(0, 0, 0, #GameConfig.Buildings * 48)
scroll.Parent = buildPanel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = scroll

local buildingButtons: { [string]: TextButton } = {}
for _, bCfg in ipairs(GameConfig.Buildings) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -8, 0, 40)
	btn.BackgroundColor3 = UITheme.SurfaceAlt
	btn.TextColor3 = UITheme.TextPrimary
	btn.Font = UITheme.FontMedium
	btn.TextSize = 13
	btn.Text = bCfg.name .. " — $" .. tostring(bCfg.cost)
	btn.BorderSizePixel = 0
	btn.Parent = scroll
	addCorner(btn, UDim.new(0, 8))

	btn.MouseButton1Click:Connect(function()
		buyBuildingRemote:FireServer(bCfg.id)
	end)
	buildingButtons[bCfg.id] = btn
end

local rebirthBtn = Instance.new("TextButton")
rebirthBtn.Size = UDim2.new(1, -24, 0, 38)
rebirthBtn.Position = UDim2.new(0, 12, 1, -46)
rebirthBtn.BackgroundColor3 = UITheme.AccentPurple
rebirthBtn.TextColor3 = UITheme.TextPrimary
rebirthBtn.Font = UITheme.FontBold
rebirthBtn.TextSize = 13
rebirthBtn.Text = "REBIRTH ($100,000)"
rebirthBtn.BorderSizePixel = 0
rebirthBtn.Parent = buildPanel
addCorner(rebirthBtn)

rebirthBtn.MouseButton1Click:Connect(function()
	rebirthRemote:FireServer()
end)

stateRemote.OnClientEvent:Connect(function(data: any)
	if not data then
		return
	end
	local mult = 1 + ((data.rebirths or 0) * GameConfig.REBIRTH_BONUS_PER_LEVEL)
	cashLabel.Text = "Cash: $" .. tostring(math.floor(data.cash or 0))
	woodLabel.Text = "Wood: " .. tostring(math.floor(data.wood or 0))
	scrapLabel.Text = "Scrap: " .. tostring(math.floor(data.scrap or 0))
	rebirthLabel.Text = string.format("Rebirths: %d (x%.1f)", data.rebirths or 0, mult)

	local nextTool = GameConfig.Tools[(data.toolIndex or 1) + 1]
	if nextTool then
		toolBtn.Text = "Upgrade: " .. nextTool.name .. " ($" .. tostring(nextTool.cost) .. ")"
	else
		toolBtn.Text = "Tool MAXED"
	end

	local rCost = GameConfig.getRebirthCashCost(data.rebirths or 0)
	rebirthBtn.Text = "REBIRTH ($" .. tostring(rCost) .. ")"

	for _, bCfg in ipairs(GameConfig.Buildings) do
		local btn = buildingButtons[bCfg.id]
		if btn then
			if data.buildings and data.buildings[bCfg.id] then
				btn.BackgroundColor3 = UITheme.AccentGreen
				btn.TextColor3 = UITheme.Background
				btn.Text = bCfg.name .. " [BUILT]"
			else
				btn.BackgroundColor3 = UITheme.SurfaceAlt
				btn.TextColor3 = UITheme.TextPrimary
				local woodText = (bCfg.woodCost and bCfg.woodCost > 0) and (" + " .. tostring(bCfg.woodCost) .. "W") or ""
				btn.Text = bCfg.name .. " — $" .. tostring(bCfg.cost) .. woodText
			end
		end
	end
end)

waveRemote.OnClientEvent:Connect(function(wState: any)
	if not wState then
		return
	end
	if wState.phase == "NIGHT" then
		waveLabel.TextColor3 = UITheme.AccentRed
		waveLabel.Text = string.format("NIGHT • WAVE %d • %d LEFT • %ds", wState.wave, wState.zombiesRemaining or 0, wState.timeLeft or 0)
	elseif wState.phase == "DUSK" then
		waveLabel.TextColor3 = UITheme.AccentGold
		waveLabel.Text = string.format("DUSK WARNING • WAVE %d • %ds", wState.wave, wState.timeLeft or 0)
	else
		waveLabel.TextColor3 = UITheme.AccentGreen
		waveLabel.Text = string.format("DAY • WAVE %d • %ds", wState.wave, wState.timeLeft or 0)
	end
end)
