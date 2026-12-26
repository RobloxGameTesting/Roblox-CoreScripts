local AvatarEditorService = game:GetService("AvatarEditorService")
local CorePackages = game:GetService("CorePackages")

local Promise = require(CorePackages.Packages.Promise)

local currentHumanoid
local instance

local function removeDefaultClothing(instance, resolve, reject)
	local avatarRulesAsync = AvatarEditorService:GetAvatarRulesAsync()

	if not avatarRulesAsync.DefaultClothingAssetLists then
		reject("No default clothing in avatar rules")
		return
	end

	local defaultShirtAssetIds = avatarRulesAsync.DefaultClothingAssetLists.DefaultShirtAssetIds
	local defaultPantAssetIds = avatarRulesAsync.DefaultClothingAssetLists.DefaultPantAssetIds

	if not defaultShirtAssetIds or not defaultPantAssetIds then
		reject("No default clothing ids in avatar rules")
		return
	end

	local v
	for _, defaultShirtAssetId in ipairs(defaultShirtAssetIds) do
		if defaultShirtAssetId == instance.Shirt then
			v = v or instance:Clone()
			v.Shirt = 0
		end
	end

	for _, defaultPantAssetId in ipairs(defaultPantAssetIds) do
		if defaultPantAssetId == instance.Pants then
			v = v or instance:Clone()
			v.Pants = 0
		end
	end

	resolve(v or instance)
end

local function GetConformedHumanoidDescription(humanoid, flag)
	if humanoid == currentHumanoid then
		if flag then
			return Promise.resolve(instance)
		end
		return Promise.new(function(resolve, reject)
			removeDefaultClothing(instance, resolve, reject)
		end)
	end

	return Promise.new(function(resolve, reject)
		coroutine.wrap(function()
			local success, result = pcall(function()
				return AvatarEditorService:ConformToAvatarRulesAsync(humanoid)
			end)

			if success then
				currentHumanoid = humanoid
				instance = result

				if flag then
					resolve(result)
				else
					removeDefaultClothing(result, resolve, reject)
				end
			else
				reject(result)
			end
		end)()
	end)
end

return GetConformedHumanoidDescription