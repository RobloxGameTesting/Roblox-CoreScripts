local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local mutedError = require(parent.Loggers).mutedError
local HUMANOID_DESCRIPTION_SCALE_TO_NAME = require(AvatarExperienceCommon.Constants).HUMANOID_DESCRIPTION_SCALE_TO_NAME
local setHumanoidDescriptionColorsFromBodyColor3s = require(script.Parent.setHumanoidDescriptionColorsFromBodyColor3s)
local setMakeupDescriptions = require(script.Parent.setMakeupDescriptions)
local createHumanoidDescriptionAccessoryInfo = require(script.Parent.createHumanoidDescriptionAccessoryInfo)
local isMakeupAssetType = require(AvatarExperienceCommon.Utils.isMakeupAssetType)
local isSpawnEffectAssetType = require(AvatarExperienceCommon.Utils.isSpawnEffectAssetType)
local isValidAssetTypeForOutfitType = require(AvatarExperienceCommon.Utils.isValidAssetTypeForOutfitType)

local Constants = require(AvatarExperienceCommon.Constants)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagHeadRefinementFacialAnimationToggle = AvatarExperienceFlags.FFlagHeadRefinementFacialAnimationToggle
local FFlagAXSpawnEffectSaveRoundTrip = AvatarExperienceFlags.FFlagAXSpawnEffectSaveRoundTrip

local CategoryTypes = require(AvatarExperienceCommon.Types.CategoryTypes.CategoryTypes)

local function getHumanoidDescriptionFromStateForOutfitType(humanoid, p)
	local humanoidDescription = Instance.new("HumanoidDescription")
	local equippedAssets = humanoid.AvatarEditor.Character.EquippedAssets
	local avatarScales = humanoid.AvatarEditor.Character.AvatarScales

	local staticFacialAnimation

	if equippedAssets then
		local humanoidDescriptionAccessoryInfos = {}
		for k, equippedAsset in equippedAssets do
			if not isValidAssetTypeForOutfitType(k, p) then
				continue
			end

			local assetIds = {}
			local entry = Constants.ASSET_TYPE_TO_ACCESSORY_TYPE[k]
			for assetId, v in equippedAsset do
				if entry then
					table.insert(
						humanoidDescriptionAccessoryInfos,
						createHumanoidDescriptionAccessoryInfo(k, assetId, v)
					)
				else
					table.insert(assetIds, assetId)
				end
			end
			if entry == nil and #assetIds > 0 then
				local key = Constants.ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP[k]
				local text = table.concat(assetIds, ",")
				if key then
					if Constants.BODY_PART_NAME_TO_ENUM[key] then
						local bodyPartDescription = Instance.new("BodyPartDescription")
						bodyPartDescription.AssetId = assetIds[1]
						bodyPartDescription.Parent = humanoidDescription
						bodyPartDescription.BodyPart = Constants.BODY_PART_NAME_TO_ENUM[key]

						if k == Constants.ASSET_TYPE_NAME_TO_ID_STRING.DynamicHead then
							local headShape
							for _, assetId in assetIds do
								local entry2 = equippedAsset[assetId]

								if
									FFlagHeadRefinementFacialAnimationToggle
									and entry2
									and entry2.staticFacialAnimation ~= nil
								then
									staticFacialAnimation = entry2.staticFacialAnimation
								end
								if entry2 and entry2.headShape then
									if entry2.headShape == "Default" then
										headShape = nil
										break
									end

									headShape = entry2.headShape
									break
								end
							end
							if headShape then
								bodyPartDescription.HeadShape = headShape
							end
						end
					else
						humanoidDescription[key] = text
					end
				elseif
					k ~= Constants.ASSET_TYPE_NAME_TO_ID_STRING.Gear
					and not isMakeupAssetType(k)
					and (not FFlagAXSpawnEffectSaveRoundTrip or not isSpawnEffectAssetType(k))
				then
					mutedError(
						string.format(
							"assetTypeId: %s not recognized as member of humanoidDescription",
							tostring(k)
						)
					)
				end
			end
		end
		humanoidDescription:SetAccessories(humanoidDescriptionAccessoryInfos, true)
		setMakeupDescriptions(humanoidDescription, equippedAssets)
		if FFlagHeadRefinementFacialAnimationToggle and staticFacialAnimation ~= nil then
			humanoidDescription[Constants.STATIC_FACIAL_ANIMATION] = staticFacialAnimation
		end
	end

	if avatarScales then
		for k, avatarScale in avatarScales do
			local key = HUMANOID_DESCRIPTION_SCALE_TO_NAME[k]
			humanoidDescription[key] = avatarScale
		end
	end

	setHumanoidDescriptionColorsFromBodyColor3s(humanoidDescription, humanoid.AvatarEditor.Character.BodyColor3s)

	return humanoidDescription
end

return getHumanoidDescriptionFromStateForOutfitType