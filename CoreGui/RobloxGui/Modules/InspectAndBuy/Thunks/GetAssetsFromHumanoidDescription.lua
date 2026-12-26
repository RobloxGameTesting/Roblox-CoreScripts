local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local GetProductInfo = require(Package.Thunks.GetProductInfo)
local GetVersionInfo = require(Package.Thunks.GetVersionInfo)
local AssetInfo = require(Package.Models.AssetInfo)
local SetAssets = require(Package.Actions.SetAssets)
local SetEquippedAssets = require(Package.Actions.SetEquippedAssets)
local Constants = require(Package.Constants)
local GetAssetBundles = require(Package.Thunks.GetAssetBundles)
local BatchGetAssets = require(Package.Thunks.BatchGetAssets)

local FFlagAXEnableRegionalFilteringofAssets = require(Package.Flags.FFlagAXEnableRegionalFilteringofAssets)

local v = {}

local function getAssetIds(object)
	local assetInfos = {}

	for k, key in pairs(Constants.AssetTypeIdStringToHumanoidDescriptionProp) do
		if Constants.AssetTypeIdToAccessoryTypeEnum[k] == nil then
			for _, v in pairs(string.split(object[key] or "")) do
				if tonumber(v) and v ~= "0" then
					table.insert(assetInfos, AssetInfo.fromHumanoidDescription(v))
				end
			end
		end
	end

	local accessories = object:GetAccessories(true)
	for _, accessory in pairs(accessories) do
		assetInfos[#assetInfos + 1] = AssetInfo.fromHumanoidDescription(accessory.AssetId)
	end

	local emotes = object:GetEmotes()

	for _, emote in pairs(emotes) do
		for _, v in pairs(emote) do
			assetInfos[#assetInfos + 1] = AssetInfo.fromHumanoidDescription(v)
		end
	end

	return assetInfos
end

local function GetAssetsFromHumanoidDescription(object, flag)
	return Thunk.new(script.Name, v, function(object2, _)
		local assetIds = getAssetIds(object)
		if flag then
			object2:dispatch(SetEquippedAssets(assetIds))
		elseif FFlagAXEnableRegionalFilteringofAssets then
			object2:dispatch(BatchGetAssets(assetIds))
		else
			for _, assetId in ipairs(assetIds) do
				coroutine.wrap(function()
					object2:dispatch(GetProductInfo(assetId.assetId))

					if assetId.parentBundleId == nil then
						object2:dispatch(GetAssetBundles(assetId.assetId))
					end

					object2:dispatch(GetVersionInfo(assetId.assetId))
				end)()
			end
			object2:dispatch(SetAssets(assetIds))
		end
	end)
end

return GetAssetsFromHumanoidDescription