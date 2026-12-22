--!strict
-- Stylized procedural fallback models so the game runs immediately in Studio
-- before swapping in Creator Store models via ServerStorage.AssetTemplates or AssetConfig.assetId.

local ProceduralFallbacks = {}

local function makePart(name: string, size: Vector3, color: Color3, material: Enum.Material, parent: Instance, offset: CFrame?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if offset then
		p.CFrame = offset
	end
	p.Parent = parent
	return p
end

local function makeModel(name: string): (Model, Part)
	local m = Instance.new("Model")
	m.Name = name
	local root = makePart("Primary", Vector3.new(4, 1, 4), Color3.fromRGB(70, 76, 86), Enum.Material.Metal, m, CFrame.new(0, 0.5, 0))
	root.Transparency = 0
	m.PrimaryPart = root
	return m, root
end

local function buildTurret(name: string, accent: Color3, barrelLen: number): Model
	local m, root = makeModel(name)
	root.Size = Vector3.new(5, 1, 5)
	makePart("Pedestal", Vector3.new(3.2, 4, 3.2), Color3.fromRGB(58, 64, 74), Enum.Material.Metal, m, CFrame.new(0, 3, 0))
	local head = makePart("Head", Vector3.new(3, 2, 3.5), accent, Enum.Material.SmoothPlastic, m, CFrame.new(0, 5.5, 0))
	local barrel = makePart("Barrel", Vector3.new(0.8, 0.8, barrelLen), Color3.fromRGB(36, 40, 48), Enum.Material.Metal, m, CFrame.new(0, 5.5, -barrelLen * 0.5 - 1))
	local muzzle = Instance.new("Attachment")
	muzzle.Name = "Muzzle"
	muzzle.Position = Vector3.new(0, 0, -barrelLen * 0.5)
	muzzle.Parent = barrel
	head.Name = "TurretHead"
	return m
end

local function buildZombie(name: string, skin: Color3, scale: number): Model
	local m = Instance.new("Model")
	m.Name = name
	local torso = makePart("Primary", Vector3.new(2 * scale, 2.4 * scale, 1.2 * scale), Color3.fromRGB(64, 72, 68), Enum.Material.SmoothPlastic, m, CFrame.new(0, 3 * scale, 0))
	torso.CanCollide = false
	m.PrimaryPart = torso
	local head = makePart("Head", Vector3.new(1.4 * scale, 1.4 * scale, 1.4 * scale), skin, Enum.Material.SmoothPlastic, m, CFrame.new(0, 4.9 * scale, 0))
	head.CanCollide = false
	local eyes = makePart("Eyes", Vector3.new(0.9 * scale, 0.25 * scale, 0.2 * scale), Color3.fromRGB(255, 68, 68), Enum.Material.Neon, m, CFrame.new(0, 5.0 * scale, -0.7 * scale))
	eyes.CanCollide = false
	makePart("LeftArm", Vector3.new(0.7 * scale, 2.0 * scale, 0.7 * scale), skin, Enum.Material.SmoothPlastic, m, CFrame.new(-1.4 * scale, 3.2 * scale, -0.5 * scale) * CFrame.Angles(math.rad(-75), 0, 0)).CanCollide = false
	makePart("RightArm", Vector3.new(0.7 * scale, 2.0 * scale, 0.7 * scale), skin, Enum.Material.SmoothPlastic, m, CFrame.new(1.4 * scale, 3.2 * scale, -0.5 * scale) * CFrame.Angles(math.rad(-75), 0, 0)).CanCollide = false
	return m
end

function ProceduralFallbacks.build(key: string): Model
	if key == "outpost_core" then
		local m, root = makeModel("Outpost_Core")
		root.Size = Vector3.new(8, 1.5, 8)
		makePart("CorePillar", Vector3.new(4, 9, 4), Color3.fromRGB(52, 64, 82), Enum.Material.Metal, m, CFrame.new(0, 5.5, 0))
		makePart("EnergyOrb", Vector3.new(3.2, 3.2, 3.2), Color3.fromRGB(72, 220, 255), Enum.Material.Neon, m, CFrame.new(0, 11.5, 0)).Shape = Enum.PartType.Ball
		return m
	elseif key == "building_scrap" then
		local m, root = makeModel("Building_ScrapCollector")
		root.Size = Vector3.new(6, 1, 6)
		makePart("Frame", Vector3.new(5, 4, 5), Color3.fromRGB(168, 112, 48), Enum.Material.CorrodedMetal, m, CFrame.new(0, 3, 0))
		return m
	elseif key == "building_timber" then
		local m, root = makeModel("Building_TimberMill")
		root.Size = Vector3.new(7, 1, 7)
		makePart("Mill", Vector3.new(6, 4.5, 5), Color3.fromRGB(132, 92, 54), Enum.Material.WoodPlanks, m, CFrame.new(0, 3.25, 0))
		return m
	elseif key == "building_wood_wall" then
		local m, root = makeModel("Building_WoodWall")
		root.Size = Vector3.new(28, 5, 2)
		root.Color = Color3.fromRGB(138, 96, 52)
		root.Material = Enum.Material.WoodPlanks
		root.CFrame = CFrame.new(0, 2.5, 0)
		return m
	elseif key == "building_steel_wall" then
		local m, root = makeModel("Building_SteelWall")
		root.Size = Vector3.new(32, 6.5, 2.5)
		root.Color = Color3.fromRGB(82, 90, 102)
		root.Material = Enum.Material.DiamondPlate
		root.CFrame = CFrame.new(0, 3.25, 0)
		return m
	elseif key == "building_armory" then
		local m, root = makeModel("Building_Armory")
		root.Size = Vector3.new(8, 1, 6)
		makePart("Bench", Vector3.new(6, 3.5, 3), Color3.fromRGB(92, 68, 52), Enum.Material.Wood, m, CFrame.new(0, 2.5, 0))
		makePart("Rack", Vector3.new(6, 4, 0.8), Color3.fromRGB(48, 54, 62), Enum.Material.Metal, m, CFrame.new(0, 4.5, -2.2))
		return m
	elseif key == "building_generator" then
		local m, root = makeModel("Building_Generator")
		root.Size = Vector3.new(6, 1, 6)
		makePart("Body", Vector3.new(4.5, 4.5, 4.5), Color3.fromRGB(54, 72, 96), Enum.Material.Metal, m, CFrame.new(0, 3.25, 0))
		makePart("Glow", Vector3.new(1.5, 3, 4.8), Color3.fromRGB(255, 214, 68), Enum.Material.Neon, m, CFrame.new(0, 3.25, 0))
		return m
	elseif key == "building_medbay" then
		local m, root = makeModel("Building_MedBay")
		root.Size = Vector3.new(7, 1, 7)
		makePart("Tent", Vector3.new(6, 5, 6), Color3.fromRGB(235, 240, 248), Enum.Material.SmoothPlastic, m, CFrame.new(0, 3.5, 0))
		makePart("Cross", Vector3.new(2.6, 0.8, 0.2), Color3.fromRGB(224, 64, 68), Enum.Material.Neon, m, CFrame.new(0, 4, 3.1))
		makePart("Cross2", Vector3.new(0.8, 2.6, 0.2), Color3.fromRGB(224, 64, 68), Enum.Material.Neon, m, CFrame.new(0, 4, 3.1))
		return m
	elseif key == "building_bunker" then
		local m, root = makeModel("Building_CommandBunker")
		root.Size = Vector3.new(12, 1, 12)
		makePart("Shell", Vector3.new(10, 6.5, 10), Color3.fromRGB(64, 72, 82), Enum.Material.Concrete, m, CFrame.new(0, 4, 0))
		makePart("Beacon", Vector3.new(2, 2, 2), Color3.fromRGB(168, 110, 250), Enum.Material.Neon, m, CFrame.new(0, 8.2, 0)).Shape = Enum.PartType.Ball
		return m
	elseif key == "turret_sentry" then
		return buildTurret("Turret_Sentry", Color3.fromRGB(78, 174, 250), 3.6)
	elseif key == "turret_shotgun" then
		return buildTurret("Turret_Shotgun", Color3.fromRGB(246, 158, 62), 2.8)
	elseif key == "turret_sniper" then
		return buildTurret("Turret_Sniper", Color3.fromRGB(108, 224, 134), 6.2)
	elseif key == "turret_tesla" then
		local m = buildTurret("Turret_Tesla", Color3.fromRGB(168, 110, 250), 1.6)
		local orb = makePart("TeslaOrb", Vector3.new(2.2, 2.2, 2.2), Color3.fromRGB(130, 220, 255), Enum.Material.Neon, m, CFrame.new(0, 7.6, 0))
		orb.Shape = Enum.PartType.Ball
		return m
	elseif key == "node_tree" then
		local m, root = makeModel("Node_Tree")
		root.Size = Vector3.new(2, 6, 2)
		root.Color = Color3.fromRGB(108, 72, 42)
		root.Material = Enum.Material.Wood
		root.CFrame = CFrame.new(0, 3, 0)
		local leaves = makePart("Leaves", Vector3.new(5.5, 5.5, 5.5), Color3.fromRGB(58, 132, 68), Enum.Material.Grass, m, CFrame.new(0, 7.5, 0))
		leaves.Shape = Enum.PartType.Ball
		return m
	elseif key == "node_scrap" then
		local m, root = makeModel("Node_Scrap")
		root.Size = Vector3.new(4, 2.5, 3.5)
		root.Color = Color3.fromRGB(136, 98, 64)
		root.Material = Enum.Material.CorrodedMetal
		root.CFrame = CFrame.new(0, 1.25, 0)
		makePart("Plate", Vector3.new(2.8, 1.2, 2.4), Color3.fromRGB(102, 112, 124), Enum.Material.Metal, m, CFrame.new(0.4, 2.4, -0.2) * CFrame.Angles(0.2, 0.5, 0.1))
		return m
	elseif key == "zombie_walker" then
		return buildZombie("Zombie_Walker", Color3.fromRGB(102, 152, 98), 1.0)
	elseif key == "zombie_runner" then
		return buildZombie("Zombie_Runner", Color3.fromRGB(184, 108, 92), 0.9)
	elseif key == "zombie_brute" then
		return buildZombie("Zombie_Brute", Color3.fromRGB(82, 116, 86), 1.4)
	elseif key == "zombie_spitter" then
		return buildZombie("Zombie_Spitter", Color3.fromRGB(136, 198, 78), 1.05)
	elseif key == "zombie_boss" then
		return buildZombie("Zombie_Boss", Color3.fromRGB(118, 68, 148), 2.1)
	end

	local fallback, _ = makeModel(key)
	return fallback
end

return ProceduralFallbacks
