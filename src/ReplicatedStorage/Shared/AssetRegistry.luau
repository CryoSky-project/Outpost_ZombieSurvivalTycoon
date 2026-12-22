--!strict
-- Resolves 3D assets by priority:
--   1. ServerStorage/AssetTemplates/<templateName>  (local Creator Store / Studio models)
--   2. InsertService:LoadAsset(assetId)             (server-only, cached)
--   3. ProceduralFallbacks.build(fallback)          (always works immediately)

local InsertService = game:GetService("InsertService")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local AssetConfig = require(script.Parent.AssetConfig)
local ProceduralFallbacks = require(script.Parent.ProceduralFallbacks)

local AssetRegistry = {}
local templateCache: { [string]: Model } = {}

local function getTemplatesFolder(): Folder?
	if RunService:IsServer() then
		return ServerStorage:FindFirstChild("AssetTemplates") :: Folder?
	end
	return nil
end

local function normalizeModel(instance: Instance): Model
	if instance:IsA("Model") then
		return instance
	end
	local wrapper = Instance.new("Model")
	wrapper.Name = instance.Name
	instance.Parent = wrapper
	if instance:IsA("BasePart") then
		wrapper.PrimaryPart = instance
	end
	return wrapper
end

local function resolvePrototype(key: string): Model
	local cached = templateCache[key]
	if cached then
		return cached
	end

	local entry = AssetConfig[key]
	assert(entry ~= nil, "AssetRegistry: Unknown asset key '" .. tostring(key) .. "'")

	local proto: Model? = nil

	local folder = getTemplatesFolder()
	if folder and entry.templateName then
		local found = folder:FindFirstChild(entry.templateName)
		if found then
			proto = normalizeModel(found:Clone())
		end
	end

	if not proto and RunService:IsServer() and entry.assetId then
		local ok, loaded = pcall(function()
			return InsertService:LoadAsset(entry.assetId :: number)
		end)
		if ok and loaded then
			local child = loaded:GetChildren()[1]
			if child then
				proto = normalizeModel(child:Clone())
			end
			loaded:Destroy()
		else
			warn("AssetRegistry: Failed to load assetId " .. tostring(entry.assetId) .. " for '" .. key .. "', using fallback.")
		end
	end

	if not proto then
		proto = ProceduralFallbacks.build(entry.fallback)
	end

	proto.Name = key
	if entry.scale and entry.scale ~= 1 then
		pcall(function()
			proto:ScaleTo(entry.scale :: number)
		end)
	end

	templateCache[key] = proto
	return proto
end

function AssetRegistry.spawn(key: string, targetCFrame: CFrame, parent: Instance?): Model
	local entry = AssetConfig[key]
	local model = resolvePrototype(key):Clone()
	local offset = (entry and entry.pivotOffset) or CFrame.identity
	model:PivotTo(targetCFrame * offset)
	if parent then
		model.Parent = parent
	end
	return model
end

function AssetRegistry.clearCache(key: string?)
	if key then
		templateCache[key] = nil
	else
		table.clear(templateCache)
	end
end

return AssetRegistry
