local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local PreBuildFilterTypes = require(AvatarWorkshop.PreBuildFilters.PreBuildFilterTypes)
local ExperienceAvatarSettingsTypes = require(AvatarWorkshop.Utils.ExperienceAvatarSettings.ExperienceAvatarSettingsTypes)

local byAvatarType = {
	[Enum.GameAvatarType.R6] = Enum.HumanoidRigType.R6,
	[Enum.GameAvatarType.R15] = Enum.HumanoidRigType.R15,
}

local dict = {}
for k, key in AvatarAssetTypeMappings.assetTypeToAccessoryType do
	dict[key] = k
end

local keys = {
	Enum.AvatarAssetType.Hat,
	Enum.AvatarAssetType.HairAccessory,
	Enum.AvatarAssetType.FaceAccessory,
	Enum.AvatarAssetType.NeckAccessory,
	Enum.AvatarAssetType.ShoulderAccessory,
	Enum.AvatarAssetType.FrontAccessory,
	Enum.AvatarAssetType.BackAccessory,
	Enum.AvatarAssetType.WaistAccessory,
}

local accessories = {
	Enum.AvatarAssetType.TShirtAccessory,
	Enum.AvatarAssetType.ShirtAccessory,
	Enum.AvatarAssetType.PantsAccessory,
	Enum.AvatarAssetType.DressSkirtAccessory,
	Enum.AvatarAssetType.JacketAccessory,
	Enum.AvatarAssetType.SweaterAccessory,
	Enum.AvatarAssetType.LeftShoeAccessory,
	Enum.AvatarAssetType.RightShoeAccessory,
	Enum.AvatarAssetType.ShortsAccessory,
}

local keys2 = {
	[Enum.AvatarAssetType.TShirtAccessory] = "Tops",
	[Enum.AvatarAssetType.ShirtAccessory] = "Tops",
	[Enum.AvatarAssetType.PantsAccessory] = "Bottoms",
	[Enum.AvatarAssetType.ShortsAccessory] = "Bottoms",
	[Enum.AvatarAssetType.DressSkirtAccessory] = "Bottoms",
	[Enum.AvatarAssetType.JacketAccessory] = "Outerwear",
	[Enum.AvatarAssetType.SweaterAccessory] = "Outerwear",
	[Enum.AvatarAssetType.LeftShoeAccessory] = "LeftShoes",
	[Enum.AvatarAssetType.RightShoeAccessory] = "RightShoes",
}

local orders = {
	Tops = 7,
	Bottoms = 6,
	Outerwear = 8,
	LeftShoes = 5,
	RightShoes = 5,
}

local functions = {
	[Enum.AvatarAssetType.Head] = function(p, head)
		p.Head = head
	end,
	[Enum.AvatarAssetType.Torso] = function(p, torso)
		p.Torso = torso
	end,
	[Enum.AvatarAssetType.LeftArm] = function(p, leftArm)
		p.LeftArm = leftArm
	end,
	[Enum.AvatarAssetType.RightArm] = function(p, rightArm)
		p.RightArm = rightArm
	end,
	[Enum.AvatarAssetType.LeftLeg] = function(p, leftLeg)
		p.LeftLeg = leftLeg
	end,
	[Enum.AvatarAssetType.RightLeg] = function(p, rightLeg)
		p.RightLeg = rightLeg
	end,
	[Enum.AvatarAssetType.Shirt] = function(p, shirt)
		p.Shirt = shirt
	end,
	[Enum.AvatarAssetType.Pants] = function(p, pants)
		p.Pants = pants
	end,
	[Enum.AvatarAssetType.TShirt] = function(p, graphicTShirt)
		p.GraphicTShirt = graphicTShirt
	end,
}

local function applyDescriptionPropertyOverrides(humanoidDescription, assetOverrides) -- 1 equivalent call inferred from this helper
	for k, assetOverride in assetOverrides do
		local fn = functions[k]
		if fn then
			fn(humanoidDescription, assetOverride)
		end
	end
end

local function clearAnimationPacks(humanoidDescription) -- 1 equivalent call inferred from this helper
	humanoidDescription.RunAnimation = 0
	humanoidDescription.WalkAnimation = 0
	humanoidDescription.FallAnimation = 0
	humanoidDescription.JumpAnimation = 0
	humanoidDescription.IdleAnimation = 0
	humanoidDescription.SwimAnimation = 0
	humanoidDescription.ClimbAnimation = 0
end

local function applyAccessoryOverrides(humanoidDescription, assetOverrides, isR15: boolean)
	local list = {}
	local flag = false

	for _, accessory in humanoidDescription:GetAccessories(true) do
		local entry = dict[accessory.AccessoryType]
		local v = entry ~= nil and assetOverrides[entry] ~= nil and (isR15 or keys2[entry] == nil)
		if accessory.AssetId == 0 or v then
			flag = true
		else
			table.insert(list, accessory)
		end
	end

	for _, key in keys do
		local assetId = assetOverrides[key]
		if assetId and assetId > 0 then
			flag = true
			table.insert(list, {
				AssetId = assetId,
				AccessoryType = AvatarAssetTypeMappings.assetTypeToAccessoryType[key],
				IsLayered = false,
			})
		end
	end

	local accessories2 = if isR15 then accessories else {}
	local set = {}
	for _, accessory in accessories2 do
		local assetId = assetOverrides[accessory]
		local key = keys2[accessory]
		if assetId and assetId > 0 and not set[key] then
			flag = true
			set[key] = true
			table.insert(list, {
				AssetId = assetId,
				AccessoryType = AvatarAssetTypeMappings.assetTypeToAccessoryType[accessory],
				IsLayered = true,
				Order = orders[key],
				Puffiness = 1,
			})
		end
	end

	if flag then
		humanoidDescription:SetAccessories(list, true)
	end
end

local function clampScales(humanoidDescription, scaleLimits)
	local function clamp(scale: number, range: NumberRange): number -- 5 equivalent calls inferred from this helper
		return math.clamp(scale, range.Min, range.Max)
	end

	humanoidDescription.HeightScale = clamp(humanoidDescription.HeightScale, scaleLimits.height) -- inferred equivalent call
	humanoidDescription.WidthScale = clamp(humanoidDescription.WidthScale, scaleLimits.width) -- inferred equivalent call
	humanoidDescription.HeadScale = clamp(humanoidDescription.HeadScale, scaleLimits.head) -- inferred equivalent call
	humanoidDescription.BodyTypeScale = clamp(humanoidDescription.BodyTypeScale, scaleLimits.bodyType) -- inferred equivalent call
	humanoidDescription.ProportionScale = clamp(humanoidDescription.ProportionScale, scaleLimits.proportion) -- inferred equivalent call
end

local function createAvatarSettingsFilter(data)
	local v = if data.avatarType then byAvatarType[data.avatarType] else nil

	local animationPacksMode = data.animationPacksMode
	local isStandardR15 = animationPacksMode ~= nil
		and (
			animationPacksMode == Enum.AvatarSettingsAnimationPacksMode.StandardR15
			or animationPacksMode == Enum.AvatarSettingsAnimationPacksMode.StandardR6
		)

	return function(data2)
		local rigType = v or data2.rigType
		local humanoidDescription = data2.humanoidDescription

		local isR15 = rigType == Enum.HumanoidRigType.R15

		applyDescriptionPropertyOverrides(humanoidDescription, data.assetOverrides) -- inferred equivalent call
		applyAccessoryOverrides(humanoidDescription, data.assetOverrides, isR15)

		if data.scaleLimits then
			clampScales(humanoidDescription, data.scaleLimits)
		end

		if isR15 and isStandardR15 then
			clearAnimationPacks(humanoidDescription) -- inferred equivalent call
		end

		return {
			humanoidDescription = humanoidDescription,
			rigType = rigType,
			gearId = data2.gearId,
		}
	end
end

return createAvatarSettingsFilter