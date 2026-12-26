local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local PreBuildFilterTypes = require(AvatarWorkshop.PreBuildFilters.PreBuildFilterTypes)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local getEquippedAssetIdsOfTypes = require(AvatarWorkshop.Utils.getEquippedAssetIdsOfTypes)

local keys = {
	Enum.AvatarAssetType.Head,
	Enum.AvatarAssetType.Face,
	Enum.AvatarAssetType.Torso,
	Enum.AvatarAssetType.LeftArm,
	Enum.AvatarAssetType.RightArm,
	Enum.AvatarAssetType.LeftLeg,
	Enum.AvatarAssetType.RightLeg,
	Enum.AvatarAssetType.Shirt,
	Enum.AvatarAssetType.Pants,
	Enum.AvatarAssetType.TShirt,
}
for key in AvatarAssetTypeMappings.assetTypeToAccessoryType do
	table.insert(keys, key)
end
for key in AvatarAssetTypeMappings.assetTypeToMakeupType do
	table.insert(keys, key)
end

local function getSignature(p, kind: string, rigType): string
	local humanoidDescription = p.humanoidDescription
	local list = {}

	if kind == "full" then
		table.insert(list, tostring(p.rigType))
	end
	if kind ~= "inPlace" then
		local equippedAssetIdsOfTypes = getEquippedAssetIdsOfTypes(p, keys)

		table.sort(equippedAssetIdsOfTypes)
		table.insert(list, table.concat(equippedAssetIdsOfTypes, ","))

		local assetIds = {}
		for _, avatarEffectDescription in humanoidDescription:GetChildren() do
			if
				avatarEffectDescription:IsA("AvatarEffectDescription")
				and avatarEffectDescription.EffectType == Enum.AvatarEffectType.Spawn
			then
				table.insert(assetIds, tostring(avatarEffectDescription.AssetId))
			end
		end
		table.sort(assetIds)
		table.insert(list, table.concat(assetIds, ","))
	end

	local flag = rigType ~= Enum.HumanoidRigType.R6
	table.insert(
		list,
		table.concat({
			if flag then humanoidDescription.HeightScale else 0,
			if flag then humanoidDescription.WidthScale else 0,
			if flag then humanoidDescription.HeadScale else 0,
			if flag then humanoidDescription.BodyTypeScale else 0,
			if flag then humanoidDescription.ProportionScale else 0,
			humanoidDescription.RunAnimation,
			humanoidDescription.WalkAnimation,
			humanoidDescription.FallAnimation,
			humanoidDescription.JumpAnimation,
			humanoidDescription.IdleAnimation,
			humanoidDescription.SwimAnimation,
			humanoidDescription.ClimbAnimation,
			humanoidDescription.MoodAnimation,
		}, ",")
	)

	return table.concat(list, "|")
end

local function isAvatarStateAffected(data, items, value: string?): boolean
	local v = {
		humanoidDescription = data.humanoidDescription:Clone(),
		rigType = data.rigType,
		gearId = data.gearId,
	}
	for _, item in items do
		v = item(v)
	end
	local v2 = value or "full"
	return getSignature(v, v2, v.rigType) ~= getSignature(data, v2, v.rigType)
end

return isAvatarStateAffected