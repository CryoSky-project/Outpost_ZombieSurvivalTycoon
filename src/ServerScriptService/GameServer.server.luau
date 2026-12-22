--!strict
-- Main server bootstrap for Outpost: Zombie Survival Tycoon.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local AssetRegistry = require(Shared:WaitForChild("AssetRegistry"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local WorldBuilder = require(script.Parent:WaitForChild("WorldBuilder"))
local ResourceManager = require(script.Parent:WaitForChild("ResourceManager"))
local WaveManager = require(script.Parent:WaitForChild("WaveManager"))

-- Setup RemoteEvents
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local stateRemote = Instance.new("RemoteEvent")
stateRemote.Name = "StateUpdate"
stateRemote.Parent = remotes

local buyBuildingRemote = Instance.new("RemoteEvent")
buyBuildingRemote.Name = "BuyBuilding"
buyBuildingRemote.Parent = remotes

local upgradeToolRemote = Instance.new("RemoteEvent")
upgradeToolRemote.Name = "UpgradeTool"
upgradeToolRemote.Parent = remotes

local rebirthRemote = Instance.new("RemoteEvent")
rebirthRemote.Name = "RequestRebirth"
rebirthRemote.Parent = remotes

local waveRemote = Instance.new("RemoteEvent")
waveRemote.Name = "WaveUpdate"
waveRemote.Parent = remotes

local function getMultiplier(data: DataManager.PlayerData): number
	return 1 + (data.rebirths * GameConfig.REBIRTH_BONUS_PER_LEVEL)
end

local function pushPlayerState(player: Player)
	local data = DataManager.get(player)
	if not data then
		return
	end
	DataManager.syncLeaderstats(player)
	stateRemote:FireClient(player, data)
end

local function spawnBuildingForPlot(plot: WorldBuilder.PlotInfo, bCfg: any)
	local targetFolder = bCfg.turretId and plot.turretsFolder or plot.buildingsFolder
	if targetFolder:FindFirstChild(bCfg.id) then
		return
	end
	local model = AssetRegistry.spawn(bCfg.assetKey, CFrame.new(plot.origin + bCfg.offset), targetFolder)
	model.Name = bCfg.id
	if bCfg.turretId then
		model:SetAttribute("TurretId", bCfg.turretId)
	end
	if bCfg.wallHp then
		plot.wallHp = math.max(plot.wallHp, bCfg.wallHp)
	end
end

-- Build world
local _, nodesFolder = WorldBuilder.build()

-- Bind resource harvesting
ResourceManager.bindNodes(nodesFolder, function(player: Player, nodeType: string, baseYield: number)
	local data = DataManager.get(player)
	if not data then
		return
	end
	local tool = GameConfig.Tools[data.toolIndex] or GameConfig.Tools[1]
	local yield = math.floor(baseYield * (tool.harvest / 10) * getMultiplier(data))
	if nodeType == "wood" then
		data.wood += yield
	else
		data.scrap += yield
		data.cash += math.floor(yield * 2)
	end
	pushPlayerState(player)
end)

-- Player lifecycle
Players.PlayerAdded:Connect(function(player: Player)
	local data = DataManager.load(player)
	local plot = WorldBuilder.assignPlot(player)
	if plot then
		plot.maxCoreHp = math.floor(GameConfig.BASE_CORE_HP * (1 + data.rebirths * GameConfig.REBIRTH_CORE_HP_BONUS))
		plot.coreHp = plot.maxCoreHp
		for _, bCfg in ipairs(GameConfig.Buildings) do
			if data.buildings[bCfg.id] then
				spawnBuildingForPlot(plot, bCfg)
			end
		end
	end

	player.CharacterAdded:Connect(function(char)
		task.wait(0.2)
		if plot then
			local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrp then
				hrp.CFrame = CFrame.new(plot.origin + Vector3.new(0, 4, 18))
			end
		end
	end)

	pushPlayerState(player)
end)

Players.PlayerRemoving:Connect(function(player: Player)
	WorldBuilder.releasePlot(player)
	DataManager.remove(player)
end)

-- Remote handlers
buyBuildingRemote.OnServerEvent:Connect(function(player: Player, buildingId: string)
	local data = DataManager.get(player)
	if not data or typeof(buildingId) ~= "string" then
		return
	end
	if data.buildings[buildingId] then
		return
	end
	local bCfg = nil
	for _, b in ipairs(GameConfig.Buildings) do
		if b.id == buildingId then
			bCfg = b
			break
		end
	end
	if not bCfg then
		return
	end
	if data.cash < bCfg.cost or data.wood < (bCfg.woodCost or 0) then
		return
	end
	data.cash -= bCfg.cost
	data.wood -= (bCfg.woodCost or 0)
	data.buildings[buildingId] = true

	for _, plot in ipairs(WorldBuilder.getPlots()) do
		if plot.owner == player then
			spawnBuildingForPlot(plot, bCfg)
			break
		end
	end
	pushPlayerState(player)
end)

upgradeToolRemote.OnServerEvent:Connect(function(player: Player)
	local data = DataManager.get(player)
	if not data then
		return
	end
	local nextIndex = data.toolIndex + 1
	local nextTool = GameConfig.Tools[nextIndex]
	if not nextTool or data.cash < nextTool.cost then
		return
	end
	data.cash -= nextTool.cost
	data.toolIndex = nextIndex
	pushPlayerState(player)
end)

rebirthRemote.OnServerEvent:Connect(function(player: Player)
	local data = DataManager.get(player)
	if not data then
		return
	end
	local cost = GameConfig.getRebirthCashCost(data.rebirths)
	if data.cash < cost and not (data.buildings["command_bunker"] and data.bestWave >= GameConfig.REBIRTH_WAVE_REQ) then
		return
	end
	data.rebirths += 1
	data.cores += 1
	data.cash = 200
	data.wood = 25
	data.scrap = 15
	data.toolIndex = 1
	table.clear(data.buildings)
	for _, plot in ipairs(WorldBuilder.getPlots()) do
		if plot.owner == player then
			plot.buildingsFolder:ClearAllChildren()
			plot.turretsFolder:ClearAllChildren()
			plot.wallHp = 0
			plot.maxCoreHp = math.floor(GameConfig.BASE_CORE_HP * (1 + data.rebirths * GameConfig.REBIRTH_CORE_HP_BONUS))
			plot.coreHp = plot.maxCoreHp
		end
	end
	pushPlayerState(player)
end)

-- Passive tycoon income loop
task.spawn(function()
	while true do
		task.wait(1)
		for _, player in ipairs(Players:GetPlayers()) do
			local data = DataManager.get(player)
			if data then
				local mult = getMultiplier(data)
				local cashGain = 2 * mult
				local woodGain = 0
				local scrapGain = 0
				for _, bCfg in ipairs(GameConfig.Buildings) do
					if data.buildings[bCfg.id] then
						cashGain += (bCfg.cashPerSec or 0) * mult
						woodGain += (bCfg.woodPerSec or 0) * mult
						scrapGain += (bCfg.scrapPerSec or 0) * mult
					end
				end
				data.cash += cashGain
				data.wood += woodGain
				data.scrap += scrapGain
				pushPlayerState(player)
			end
		end
	end
end)

-- Start WaveManager
WaveManager.start(
	WorldBuilder.getPlots,
	function(killer: Player, cashReward: number, scrapReward: number)
		local data = DataManager.get(killer)
		if data then
			local mult = getMultiplier(data)
			data.cash += math.floor(cashReward * mult)
			data.scrap += math.floor(scrapReward * mult)
			pushPlayerState(killer)
		end
	end,
	function(wave: number, cashBonus: number, scrapBonus: number)
		for _, player in ipairs(Players:GetPlayers()) do
			local data = DataManager.get(player)
			if data then
				local mult = getMultiplier(data)
				data.cash += math.floor(cashBonus * mult)
				data.scrap += math.floor(scrapBonus * mult)
				if wave > data.bestWave then
					data.bestWave = wave
				end
				pushPlayerState(player)
			end
		end
	end,
	function(waveState: any)
		waveRemote:FireAllClients(waveState)
	end
)
