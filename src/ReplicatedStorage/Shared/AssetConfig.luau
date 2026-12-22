--!strict
-- Declarative catalog for 3D assets.
-- To use high-quality Creator Store / Studio models:
--   1. Drop the model inside ServerStorage/AssetTemplates and match `templateName`, OR
--   2. Paste a Creator Store numeric ID into `assetId`.
-- If neither is set, AssetRegistry automatically spawns a clean procedural fallback.

export type AssetEntry = {
	templateName: string?,
	assetId: number?,
	fallback: string,
	scale: number?,
	pivotOffset: CFrame?,
}

local AssetConfig: { [string]: AssetEntry } = {
	Outpost_Core = { templateName = "Outpost_Core", assetId = nil, fallback = "outpost_core", scale = 1 },
	Building_ScrapCollector = { templateName = "Building_ScrapCollector", assetId = nil, fallback = "building_scrap", scale = 1 },
	Building_TimberMill = { templateName = "Building_TimberMill", assetId = nil, fallback = "building_timber", scale = 1 },
	Building_WoodWall = { templateName = "Building_WoodWall", assetId = nil, fallback = "building_wood_wall", scale = 1 },
	Building_SteelWall = { templateName = "Building_SteelWall", assetId = nil, fallback = "building_steel_wall", scale = 1 },
	Building_Armory = { templateName = "Building_Armory", assetId = nil, fallback = "building_armory", scale = 1 },
	Building_Generator = { templateName = "Building_Generator", assetId = nil, fallback = "building_generator", scale = 1 },
	Building_MedBay = { templateName = "Building_MedBay", assetId = nil, fallback = "building_medbay", scale = 1 },
	Building_CommandBunker = { templateName = "Building_CommandBunker", assetId = nil, fallback = "building_bunker", scale = 1 },

	Turret_Sentry = { templateName = "Turret_Sentry", assetId = nil, fallback = "turret_sentry", scale = 1 },
	Turret_Shotgun = { templateName = "Turret_Shotgun", assetId = nil, fallback = "turret_shotgun", scale = 1 },
	Turret_Sniper = { templateName = "Turret_Sniper", assetId = nil, fallback = "turret_sniper", scale = 1 },
	Turret_Tesla = { templateName = "Turret_Tesla", assetId = nil, fallback = "turret_tesla", scale = 1 },

	Node_Tree = { templateName = "Node_Tree", assetId = nil, fallback = "node_tree", scale = 1 },
	Node_Scrap = { templateName = "Node_Scrap", assetId = nil, fallback = "node_scrap", scale = 1 },

	Zombie_Walker = { templateName = "Zombie_Walker", assetId = nil, fallback = "zombie_walker", scale = 1 },
	Zombie_Runner = { templateName = "Zombie_Runner", assetId = nil, fallback = "zombie_runner", scale = 1 },
	Zombie_Brute = { templateName = "Zombie_Brute", assetId = nil, fallback = "zombie_brute", scale = 1 },
	Zombie_Spitter = { templateName = "Zombie_Spitter", assetId = nil, fallback = "zombie_spitter", scale = 1 },
	Zombie_Boss = { templateName = "Zombie_Boss", assetId = nil, fallback = "zombie_boss", scale = 1.4 },
}

return AssetConfig
