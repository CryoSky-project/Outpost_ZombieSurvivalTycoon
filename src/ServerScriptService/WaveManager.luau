--!strict
-- Controls the Day / Dusk / Night cycle, zombie wave spawning, movement toward active plots,
-- automated turret firing, and wave clear bonuses.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local AssetRegistry = require(Shared:WaitForChild("AssetRegistry"))

local WaveManager = {}

export type ActiveZombie = {
	model: Model,
	hp: number,
	maxHp: number,
	speed: number,
	damage: number,
	cashReward: number,
	scrapReward: number,
	targetPlot: any,
	attackCooldown: number,
}

local activeZombies: { ActiveZombie } = {}
local zombiesFolder: Folder? = nil

local state = {
	phase = "DAY",
	wave = 1,
	timeLeft = GameConfig.DAY_DURATION,
	zombiesRemaining = 0,
}

function WaveManager.getState()
	return state
end

local function pickZombieType(wave: number): string
	if wave >= 7 and math.random() < 0.2 then
		return "spitter"
	elseif wave >= 5 and math.random() < 0.22 then
		return "brute"
	elseif wave >= 3 and math.random() < 0.3 then
		return "runner"
	end
	return "walker"
end

local function spawnZombie(zType: string, targetPlot: any, wave: number)
	if not zombiesFolder then
		return
	end
	local cfg = GameConfig.Zombies[zType]
	local angle = math.random() * math.pi * 2
	local spawnPos = targetPlot.origin + Vector3.new(math.cos(angle) * 58, 0, math.sin(angle) * 58)
	local model = AssetRegistry.spawn(cfg.assetKey, CFrame.new(spawnPos), zombiesFolder)
	local maxHp = GameConfig.getZombieHp(cfg.baseHp, wave)

	table.insert(activeZombies, {
		model = model,
		hp = maxHp,
		maxHp = maxHp,
		speed = cfg.speed,
		damage = cfg.damage,
		cashReward = cfg.cash,
		scrapReward = cfg.scrap,
		targetPlot = targetPlot,
		attackCooldown = 0,
	})
end

function WaveManager.start(
	getPlots: () -> { any },
	onKill: (Player, number, number) -> (),
	onWaveClear: (number, number, number) -> (),
	broadcastState: (any) -> ()
)
	local world = workspace:FindFirstChild("World")
	zombiesFolder = Instance.new("Folder")
	zombiesFolder.Name = "Zombies"
	zombiesFolder.Parent = world or workspace

	-- Main phase loop
	task.spawn(function()
		while true do
			-- DAY
			state.phase = "DAY"
			state.timeLeft = GameConfig.DAY_DURATION
			Lighting.ClockTime = 14
			while state.timeLeft > 0 do
				broadcastState(state)
				task.wait(1)
				state.timeLeft -= 1
			end

			-- DUSK
			state.phase = "DUSK"
			state.timeLeft = GameConfig.DUSK_DURATION
			Lighting.ClockTime = 18.2
			while state.timeLeft > 0 do
				broadcastState(state)
				task.wait(1)
				state.timeLeft -= 1
			end

			-- NIGHT
			state.phase = "NIGHT"
			state.timeLeft = GameConfig.NIGHT_DURATION
			Lighting.ClockTime = 1.5
			local plots = getPlots()
			local activePlots = {}
			for _, p in ipairs(plots) do
				if p.owner ~= nil then
					table.insert(activePlots, p)
				end
			end

			local count = GameConfig.getWaveZombieCount(state.wave)
			if #activePlots > 0 then
				for i = 1, count do
					local target = activePlots[((i - 1) % #activePlots) + 1]
					local zType = pickZombieType(state.wave)
					spawnZombie(zType, target, state.wave)
				end
				if state.wave % 5 == 0 then
					spawnZombie("boss", activePlots[1], state.wave)
				end
			end

			while state.timeLeft > 0 and #activeZombies > 0 do
				state.zombiesRemaining = #activeZombies
				broadcastState(state)
				task.wait(1)
				state.timeLeft -= 1
			end

			-- Clear leftover zombies at dawn
			for _, z in ipairs(activeZombies) do
				if z.model then z.model:Destroy() end
			end
			table.clear(activeZombies)
			state.zombiesRemaining = 0

			local cashBonus, scrapBonus = GameConfig.getWaveClearReward(state.wave)
			onWaveClear(state.wave, cashBonus, scrapBonus)
			state.wave += 1
		end
	end)

	-- Movement & attack tick
	task.spawn(function()
		local dt = 0.2
		while true do
			for i = #activeZombies, 1, -1 do
				local z = activeZombies[i]
				if not z.model or not z.model.Parent or z.hp <= 0 then
					if z.model and z.model.Parent then
						z.model:Destroy()
					end
					table.remove(activeZombies, i)
				else
					local current = z.model:GetPivot().Position
					local targetPos = z.targetPlot.origin
					local diff = Vector3.new(targetPos.X - current.X, 0, targetPos.Z - current.Z)
					local dist = diff.Magnitude
					if dist > 6 then
						local step = diff.Unit * (z.speed * dt)
						local nextPos = current + step
						z.model:PivotTo(CFrame.lookAt(nextPos, Vector3.new(targetPos.X, nextPos.Y, targetPos.Z)))
					else
						z.attackCooldown -= dt
						if z.attackCooldown <= 0 then
							z.attackCooldown = 1.2
							if z.targetPlot.wallHp > 0 then
								z.targetPlot.wallHp = math.max(0, z.targetPlot.wallHp - z.damage)
							else
								z.targetPlot.coreHp = math.max(0, z.targetPlot.coreHp - z.damage)
							end
						end
					end
				end
			end
			task.wait(dt)
		end
	end)

	-- Turret auto-fire tick
	task.spawn(function()
		while true do
			if #activeZombies > 0 then
				for _, plot in ipairs(getPlots()) do
					if plot.owner then
						for _, turret in ipairs(plot.turretsFolder:GetChildren()) do
							if turret:IsA("Model") then
								local turretId = (turret:GetAttribute("TurretId") :: string?) or "sentry"
								local tCfg = GameConfig.Turrets[turretId]
								if tCfg then
									local tPos = turret:GetPivot().Position
									local bestIdx = -1
									local bestDist = tCfg.range
									for idx, z in ipairs(activeZombies) do
										local d = (z.model:GetPivot().Position - tPos).Magnitude
										if d <= bestDist then
											bestDist = d
											bestIdx = idx
										end
									end
									if bestIdx > 0 then
										local z = activeZombies[bestIdx]
										z.hp -= tCfg.damage
										if z.hp <= 0 then
											onKill(plot.owner, z.cashReward, z.scrapReward)
											if z.model then z.model:Destroy() end
											table.remove(activeZombies, bestIdx)
										end
									end
								end
							end
						end
					end
				end
			end
			task.wait(0.6)
		end
	end)
end

return WaveManager
