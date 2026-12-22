--!strict
-- Attaches ProximityPrompts to resource nodes (Pine Trees & Scrap Piles)
-- and handles harvesting, yield multipliers, and timed respawning.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local ResourceManager = {}

local function setModelVisible(model: Model, visible: boolean)
	for _, inst in ipairs(model:GetDescendants()) do
		if inst:IsA("BasePart") then
			inst.Transparency = visible and 0 or 1
			inst.CanCollide = visible
		elseif inst:IsA("ProximityPrompt") then
			inst.Enabled = visible
		end
	end
end

function ResourceManager.bindNodes(nodesFolder: Folder, onHarvest: (Player, string, number) -> ())
	for _, child in ipairs(nodesFolder:GetChildren()) do
		if child:IsA("Model") then
			local nodeType = child:GetAttribute("NodeType") :: string?
			if nodeType and GameConfig.ResourceNodes[nodeType] then
				local cfg = GameConfig.ResourceNodes[nodeType]
				local primary = child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
				if primary then
					local prompt = Instance.new("ProximityPrompt")
					prompt.ActionText = nodeType == "wood" and "Chop Wood" or "Scavenge Scrap"
					prompt.ObjectText = cfg.name
					prompt.HoldDuration = 0.6
					prompt.MaxActivationDistance = 12
					prompt.Parent = primary

					prompt.Triggered:Connect(function(player: Player)
						local hp = (child:GetAttribute("Hp") :: number?) or cfg.maxHp
						if hp <= 0 then
							return
						end
						onHarvest(player, nodeType, cfg.yield)
						hp -= 15
						if hp <= 0 then
							child:SetAttribute("Hp", 0)
							setModelVisible(child, false)
							task.delay(cfg.respawn, function()
								if child.Parent then
									child:SetAttribute("Hp", cfg.maxHp)
									setModelVisible(child, true)
								end
							end)
						else
							child:SetAttribute("Hp", hp)
						end
					end)
				end
			end
		end
	end
end

return ResourceManager
