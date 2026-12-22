--!strict
-- Central balance & progression configuration for Outpost: Zombie Survival Tycoon

local GameConfig = {}

GameConfig.DAY_DURATION = 90
GameConfig.DUSK_DURATION = 15
GameConfig.NIGHT_DURATION = 75

GameConfig.BASE_CORE_HP = 1000
GameConfig.PLOT_SPACING = 110
GameConfig.MAX_PLOTS = 8

GameConfig.REBIRTH_WAVE_REQ = 15
GameConfig.REBIRTH_CASH_BASE = 100000
GameConfig.REBIRTH_CASH_MULT = 2.5
GameConfig.REBIRTH_BONUS_PER_LEVEL = 0.5
GameConfig.REBIRTH_CORE_HP_BONUS = 0.1

GameConfig.Tools = {
	{ id = "rust_hatchet", name = "Rust Hatchet", cost = 0, harvest = 10, damage = 12, rate = 1.1 },
	{ id = "iron_axe", name = "Iron Axe", cost = 250, harvest = 22, damage = 20, rate = 1.2 },
	{ id = "crowbar_saw", name = "Crowbar Saw", cost = 1100, harvest = 45, damage = 35, rate = 1.4 },
	{ id = "plasma_cutter", name = "Plasma Cutter", cost = 4500, harvest = 95, damage = 60, rate = 1.8 },
	{ id = "rail_bat", name = "Tactical Rail-Bat", cost = 18000, harvest = 180, damage = 110, rate = 2.0 },
}

GameConfig.Buildings = {
	{
		id = "scrap_collector_1",
		name = "Scrap Collector",
		cost = 100,
		woodCost = 0,
		assetKey = "Building_ScrapCollector",
		offset = Vector3.new(-16, 0, -10),
		cashPerSec = 4,
		scrapPerSec = 0.2,
		order = 1,
	},
	{
		id = "timber_mill",
		name = "Timber Mill",
		cost = 300,
		woodCost = 15,
		assetKey = "Building_TimberMill",
		offset = Vector3.new(16, 0, -10),
		woodPerSec = 0.35,
		order = 2,
	},
	{
		id = "wood_barricade",
		name = "Wooden Barricade",
		cost = 500,
		woodCost = 40,
		assetKey = "Building_WoodWall",
		offset = Vector3.new(0, 0, 22),
		wallHp = 500,
		order = 3,
	},
	{
		id = "watchtower_1",
		name = "Watchtower + Sentry",
		cost = 900,
		woodCost = 60,
		assetKey = "Turret_Sentry",
		offset = Vector3.new(-14, 0, 14),
		turretId = "sentry",
		order = 4,
	},
	{
		id = "armory_bench",
		name = "Armory Bench",
		cost = 1600,
		woodCost = 80,
		assetKey = "Building_Armory",
		offset = Vector3.new(0, 0, -18),
		order = 5,
	},
	{
		id = "steel_gate",
		name = "Steel Gate & Wall",
		cost = 3200,
		woodCost = 120,
		assetKey = "Building_SteelWall",
		offset = Vector3.new(0, 0, 26),
		wallHp = 2200,
		order = 6,
	},
	{
		id = "power_generator",
		name = "Power Generator",
		cost = 5500,
		woodCost = 150,
		assetKey = "Building_Generator",
		offset = Vector3.new(-20, 0, 2),
		turretRateMult = 1.3,
		order = 7,
	},
	{
		id = "med_bay",
		name = "Med-Bay",
		cost = 9000,
		woodCost = 200,
		assetKey = "Building_MedBay",
		offset = Vector3.new(20, 0, 2),
		playerRegen = 10,
		order = 8,
	},
	{
		id = "turret_slot_2",
		name = "Shotgun Tower",
		cost = 14000,
		woodCost = 250,
		assetKey = "Turret_Shotgun",
		offset = Vector3.new(14, 0, 14),
		turretId = "shotgun",
		order = 9,
	},
	{
		id = "turret_slot_3",
		name = "Sniper Nest",
		cost = 24000,
		woodCost = 350,
		assetKey = "Turret_Sniper",
		offset = Vector3.new(-14, 0, -18),
		turretId = "sniper",
		order = 10,
	},
	{
		id = "turret_slot_4",
		name = "Tesla Coil",
		cost = 40000,
		woodCost = 500,
		assetKey = "Turret_Tesla",
		offset = Vector3.new(14, 0, -18),
		turretId = "tesla",
		order = 11,
	},
	{
		id = "command_bunker",
		name = "Command Bunker",
		cost = 75000,
		woodCost = 800,
		assetKey = "Building_CommandBunker",
		offset = Vector3.new(0, 0, 0),
		unlocksRebirth = true,
		order = 12,
	},
}

GameConfig.Turrets = {
	sentry = { name = "Sentry Gun", damage = 14, rate = 3.0, range = 45, aoe = 0 },
	shotgun = { name = "Shotgun Tower", damage = 48, rate = 1.1, range = 28, aoe = 10 },
	sniper = { name = "Sniper Nest", damage = 110, rate = 0.6, range = 95, aoe = 0 },
	flamer = { name = "Flamer Turret", damage = 22, rate = 5.0, range = 24, aoe = 8 },
	tesla = { name = "Tesla Coil", damage = 65, rate = 1.5, range = 50, aoe = 14 },
}

GameConfig.Zombies = {
	walker = { name = "Walker", baseHp = 60, damage = 10, speed = 10, cash = 18, scrap = 1, assetKey = "Zombie_Walker", minWave = 1 },
	runner = { name = "Runner", baseHp = 40, damage = 8, speed = 17, cash = 24, scrap = 1, assetKey = "Zombie_Runner", minWave = 3 },
	brute = { name = "Brute", baseHp = 280, damage = 35, speed = 7, cash = 75, scrap = 4, assetKey = "Zombie_Brute", minWave = 5 },
	spitter = { name = "Spitter", baseHp = 110, damage = 18, speed = 11, cash = 45, scrap = 2, assetKey = "Zombie_Spitter", minWave = 7 },
	boss = { name = "Juggernaut", baseHp = 1500, damage = 65, speed = 6, cash = 500, scrap = 20, assetKey = "Zombie_Boss", minWave = 5 },
}

GameConfig.ResourceNodes = {
	wood = { name = "Pine Tree", maxHp = 40, yield = 12, respawn = 18, assetKey = "Node_Tree" },
	scrap = { name = "Scrap Pile", maxHp = 55, yield = 8, respawn = 22, assetKey = "Node_Scrap" },
}

function GameConfig.getWaveZombieCount(wave: number): number
	return math.floor(6 + wave * 2.4)
end

function GameConfig.getZombieHp(baseHp: number, wave: number): number
	return math.floor(baseHp * (1.22 ^ math.max(0, wave - 1)))
end

function GameConfig.getWaveClearReward(wave: number): (number, number)
	local cash = math.floor(150 * wave * (1 + 0.1 * wave))
	local scrap = wave * 5
	return cash, scrap
end

function GameConfig.getRebirthCashCost(rebirths: number): number
	return math.floor(GameConfig.REBIRTH_CASH_BASE * (GameConfig.REBIRTH_CASH_MULT ^ rebirths))
end

return GameConfig
