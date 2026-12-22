--!strict
-- Handles player data persistence, defaults, and leaderstats.

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

export type PlayerData = {
	cash: number,
	wood: number,
	scrap: number,
	cores: number,
	rebirths: number,
	toolIndex: number,
	bestWave: number,
	buildings: { [string]: boolean },
}

local DATASTORE_NAME = "OutpostSurvivalTycoon_v1"
local store = nil
pcall(function()
	store = DataStoreService:GetDataStore(DATASTORE_NAME)
end)

local DataManager = {}
local cache: { [number]: PlayerData } = {}

local function defaultData(): PlayerData
	return {
		cash = 150,
		wood = 20,
		scrap = 10,
		cores = 0,
		rebirths = 0,
		toolIndex = 1,
		bestWave = 0,
		buildings = {},
	}
end

function DataManager.load(player: Player): PlayerData
	local data = defaultData()
	if store and not RunService:IsStudio() then
		local ok, saved = pcall(function()
			return store:GetAsync("u_" .. tostring(player.UserId))
		end)
		if ok and typeof(saved) == "table" then
			for k, v in pairs(saved) do
				if (data :: any)[k] ~= nil then
					(data :: any)[k] = v
				end
			end
			if typeof(saved.buildings) == "table" then
				data.buildings = saved.buildings
			end
		end
	end
	cache[player.UserId] = data

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local cashVal = Instance.new("IntValue")
	cashVal.Name = "Cash"
	cashVal.Value = math.floor(data.cash)
	cashVal.Parent = leaderstats

	local waveVal = Instance.new("IntValue")
	waveVal.Name = "BestWave"
	waveVal.Value = data.bestWave
	waveVal.Parent = leaderstats

	local rebirthVal = Instance.new("IntValue")
	rebirthVal.Name = "Rebirths"
	rebirthVal.Value = data.rebirths
	rebirthVal.Parent = leaderstats

	return data
end

function DataManager.get(player: Player): PlayerData?
	return cache[player.UserId]
end

function DataManager.syncLeaderstats(player: Player)
	local data = cache[player.UserId]
	local ls = player:FindFirstChild("leaderstats")
	if not data or not ls then
		return
	end
	local cashVal = ls:FindFirstChild("Cash") :: IntValue?
	if cashVal then cashVal.Value = math.floor(data.cash) end
	local waveVal = ls:FindFirstChild("BestWave") :: IntValue?
	if waveVal then waveVal.Value = data.bestWave end
	local rebirthVal = ls:FindFirstChild("Rebirths") :: IntValue?
	if rebirthVal then rebirthVal.Value = data.rebirths end
end

function DataManager.save(player: Player)
	local data = cache[player.UserId]
	if not data or not store or RunService:IsStudio() then
		return
	end
	pcall(function()
		store:SetAsync("u_" .. tostring(player.UserId), data)
	end)
end

function DataManager.remove(player: Player)
	DataManager.save(player)
	cache[player.UserId] = nil
end

return DataManager
