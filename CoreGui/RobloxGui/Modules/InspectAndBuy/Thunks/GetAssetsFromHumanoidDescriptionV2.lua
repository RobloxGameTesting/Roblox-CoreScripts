local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local AssetInfo = require(Package.Models.AssetInfo)
local SetEquippedAssets = require(Package.Actions.SetEquippedAssets)
local Constants = require(Package.Constants)
local GetAvatarPreview = require(Package.Thunks.GetAvatarPreview)
local SendCounter = require(Package.Thunks.SendCounter)

local CorePackages = game:GetService("CorePackages")
local Promise = require(CorePackages.Packages.Promise)
local AvatarExperienceFlags = require(CorePackages.Workspace.Packages.AvatarExperienceFlags)
local AvatarBackground = require(CorePackages.Workspace.Packages.DataHydration.AvatarBackground)
local FFlagAXInspectAndBuyMakeupSupport = AvatarExperienceFlags.FFlagAXInspectAndBuyMakeupSupport
local FFlagAXInspectAndBuyAvatarBackground = AvatarExperienceFlags.FFlagAXInspectAndBuyAvatarBackground
local FFlagAXInspectAndBuySpawnEffects = AvatarExperienceFlags.FFlagAXInspectAndBuySpawnEffects

local v = {}

local function getAssetIds(instance)
	local assetInfos = {}

	local flag = false

	for k, key in Constants.AssetTypeIdStringToHumanoidDescriptionProp do
		if Constants.AssetTypeIdToAccessoryTypeEnum[k] == nil then
			local text = instance[key] or ""

			local flag2 = k == tostring(Enum.AssetType.Head.Value) or k == tostring(Enum.AssetType.DynamicHead.Value)
			if not flag or not flag2 then
				if flag2 then
					flag = true
				end
				for _, v in string.split(text) do
					if tonumber(v) and v ~= "0" then
						table.insert(assetInfos, AssetInfo.fromHumanoidDescription(v))
					end
				end
			end
		end
	end
	local accessories = instance:GetAccessories(true)
	for _, accessory in accessories do
		assetInfos[#assetInfos + 1] = AssetInfo.fromHumanoidDescriptionAccessory(accessory)
	end

	local emotes = instance:GetEmotes()

	for _, emote in emotes do
		for _, v in emote do
			assetInfos[#assetInfos + 1] = AssetInfo.fromHumanoidDescription(v)
		end
	end

	if FFlagAXInspectAndBuyMakeupSupport then
		for _, makeupDescription in instance:GetChildren() do
			if makeupDescription:IsA("MakeupDescription") and makeupDescription.AssetId > 0 then
				assetInfos[#assetInfos + 1] = AssetInfo.fromHumanoidDescription(makeupDescription.AssetId)
			end
		end
	end

	if FFlagAXInspectAndBuySpawnEffects then
		for _, avatarEffectDescription in instance:GetChildren() do
			if avatarEffectDescription:IsA("AvatarEffectDescription") and avatarEffectDescription.AssetId > 0 then
				assetInfos[#assetInfos + 1] = AssetInfo.fromHumanoidDescription(avatarEffectDescription.AssetId)
			end
		end
	end

	return assetInfos
end

local function withEquippedBackground(object, assetIds, playerId)
	if playerId == nil or playerId == "" then
		return Promise.resolve(assetIds)
	end
	return AvatarBackground.getAvatarBackgroundStore(false).awaitAvatarBackground(playerId)
		:andThen(function(p)
			if not p.assetId then
				return assetIds
			end
			local clone = table.clone(assetIds)
			table.insert(clone, AssetInfo.fromHumanoidDescription(p.assetId))
			return clone
		end)
		:catch(function()
			object:dispatch(SendCounter(Constants.Counters.GetAvatarBackground .. Constants.CounterSuffix.RequestFailed))
			return assetIds
		end)
end

local function dispatchPreviewWithEquippedBackground(object, assetIds, callback) -- 1 equivalent call inferred from this helper
	withEquippedBackground(object, assetIds, object:getState().playerId):andThen(function(p)
		if callback and not callback() then
			return
		end
		object:dispatch(GetAvatarPreview(p))
	end)
end

local function GetAssetsFromHumanoidDescriptionV2(instance, flag, callback)
	return Thunk.new(script.Name, v, function(object, _)
		local assetIds = getAssetIds(instance)
		if flag then
			object:dispatch(SetEquippedAssets(assetIds))
		elseif FFlagAXInspectAndBuyAvatarBackground then
			dispatchPreviewWithEquippedBackground(object, assetIds, callback) -- inferred equivalent call
		else
			object:dispatch(GetAvatarPreview(assetIds))
		end
	end)
end

return GetAssetsFromHumanoidDescriptionV2