--!strict
-- Generates the main ground map, outpost plots, and resource node clusters.
-- All 3D props spawn through AssetRegistry so Studio/Creator Store models drop in seamlessly.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local AssetRegistry = require(Shared:WaitForChild("AssetRegistry"))

local WorldBuilder = {}

export type PlotInfo = {
	index: number,
	origin: Vector3,
	folder: Folder,
	coreModel: Model,
	buildingsFolder: Folder,
	turretsFolder: Folder,
	owner: Player?,
	coreHp: number,
	maxCoreHp: number,
	wallHp: number,
}

local plots: { PlotInfo } = {}
local nodesFolder: Folder

function WorldBuilder.build(): ({ PlotInfo }, Folder)
	local existing = workspace:FindFirstChild("World")
	if existing then
		existing:Destroy()
	end

	local world = Instance.new("Folder")
	world.Name = "World"
	world.Parent = workspace

	-- Base ground island
	local ground = Instance.new("Part")
	ground.Name = "Ground"
	ground.Size = Vector3.new(520, 4, 520)
	ground.Position = Vector3.new(0, -2, 0)
	ground.Color = Color3.fromRGB(72, 108, 68)
	ground.Material = Enum.Material.Grass
	ground.Anchored = true
	ground.Parent = world

	-- Central dirt road ring
	local plaza = Instance.new("Part")
	plaza.Name = "CentralPlaza"
	plaza.Size = Vector3.new(120, 0.3, 120)
	plaza.Position = Vector3.new(0, 0.1, 0)
	plaza.Color = Color3.fromRGB(116, 102, 86)
	plaza.Material = Enum.Material.Slate
	plaza.Anchored = true
	plaza.Parent = world

	-- Resource nodes folder
	nodesFolder = Instance.new("Folder")
	nodesFolder.Name = "ResourceNodes"
	nodesFolder.Parent = world

	-- Build plots in a circle around the central plaza
	local plotsFolder = Instance.new("Folder")
	plotsFolder.Name = "Plots"
	plotsFolder.Parent = world

	table.clear(plots)
	local radius = 140
	for i = 1, GameConfig.MAX_PLOTS do
		local angle = ((i - 1) / GameConfig.MAX_PLOTS) * math.pi * 2
		local origin = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)

		local pFolder = Instance.new("Folder")
		pFolder.Name = "Plot_" .. tostring(i)
		pFolder.Parent = plotsFolder

		local pad = Instance.new("Part")
		pad.Name = "PlotPad"
		pad.Size = Vector3.new(64, 0.5, 64)
		pad.Position = origin + Vector3.new(0, 0.25, 0)
		pad.Color = Color3.fromRGB(58, 64, 72)
		pad.Material = Enum.Material.Concrete
		pad.Anchored = true
		pad.Parent = pFolder

		local coreModel = AssetRegistry.spawn("Outpost_Core", CFrame.new(origin + Vector3.new(0, 0.5, 0)), pFolder)

		local buildingsFolder = Instance.new("Folder")
		buildingsFolder.Name = "Buildings"
		buildingsFolder.Parent = pFolder

		local turretsFolder = Instance.new("Folder")
		turretsFolder.Name = "Turrets"
		turretsFolder.Parent = pFolder

		table.insert(plots, {
			index = i,
			origin = origin,
			folder = pFolder,
			coreModel = coreModel,
			buildingsFolder = buildingsFolder,
			turretsFolder = turretsFolder,
			owner = nil,
			coreHp = GameConfig.BASE_CORE_HP,
			maxCoreHp = GameConfig.BASE_CORE_HP,
			wallHp = 0,
		})
	end

	-- Scatter wood & scrap nodes in the central and outer rings
	for i = 1, 24 do
		local angle = (i / 24) * math.pi * 2
		local r = (i % 2 == 0) and 42 or 78
		local pos = Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r)
		local nodeType = (i % 3 == 0) and "scrap" or "wood"
		local cfg = GameConfig.ResourceNodes[nodeType]
		local model = AssetRegistry.spawn(cfg.assetKey, CFrame.new(pos), nodesFolder)
		model:SetAttribute("NodeType", nodeType)
		model:SetAttribute("Hp", cfg.maxHp)
		model:SetAttribute("MaxHp", cfg.maxHp)
	end

	return plots, nodesFolder
end

function WorldBuilder.getPlots(): { PlotInfo }
	return plots
end

function WorldBuilder.assignPlot(player: Player): PlotInfo?
	for _, plot in ipairs(plots) do
		if plot.owner == nil then
			plot.owner = player
			plot.coreHp = plot.maxCoreHp
			return plot
		end
	end
	return nil
end

function WorldBuilder.releasePlot(player: Player)
	for _, plot in ipairs(plots) do
		if plot.owner == player then
			plot.owner = nil
			plot.buildingsFolder:ClearAllChildren()
			plot.turretsFolder:ClearAllChildren()
			plot.wallHp = 0
			plot.coreHp = plot.maxCoreHp
		end
	end
end

return WorldBuilder
