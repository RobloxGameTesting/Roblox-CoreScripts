local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local HumanoidDescriptionAssets = require(AvatarWorkshop.Utils.HumanoidDescriptionAssets)

local assetTypeFromId = AvatarAssetTypeMappings.assetTypeFromId

local enableFacsDisableOverride2 = game:GetEngineFeature("EnableFacsDisableOverride2")

local function toVector3(vector): Vector3? -- 3 equivalent calls inferred from this helper
	return if vector then Vector3.new(vector.X, vector.Y, vector.Z) else nil
end

local function applyHeadMeta(object, meta) -- 1 equivalent call inferred from this helper
	if enableFacsDisableOverride2 then
		local staticFacialAnimation = if meta then meta.staticFacialAnimation else nil
		object.StaticFacialAnimation = staticFacialAnimation == true
	end
	local headShape = if meta then meta.headShape else nil
	local headPartDescription = HumanoidDescriptionAssets.getHeadPartDescription(object)
	if headPartDescription then
		headPartDescription.HeadShape = (headShape == nil or headShape == "Default") and "" or headShape
	end
end

local function wearOutfitAssets(object, p)
	local accessories = HumanoidDescriptionAssets.getAccessories(object)
	local id
	for _, asset in p.assets do
		local avatarAssetType = assetTypeFromId[asset.assetType.id]
		if avatarAssetType == nil then
		elseif avatarAssetType == Enum.AvatarAssetType.Gear then
			id = asset.id
		else
			local meta = asset.meta
			local order = if meta then meta.order else nil
			local accessoryInfo = HumanoidDescriptionAssets.createAccessoryInfo(asset.id, avatarAssetType, order)
			if accessoryInfo then
				if meta then
					accessoryInfo.Position = toVector3(meta.position) -- inferred equivalent call
					accessoryInfo.Rotation = toVector3(meta.rotation) -- inferred equivalent call
					accessoryInfo.Scale = toVector3(meta.scale) -- inferred equivalent call
				end
				table.insert(accessories, accessoryInfo)
			elseif HumanoidDescriptionAssets.setPropertyAsset(object, avatarAssetType, asset.id) then
				if
					avatarAssetType == Enum.AvatarAssetType.Head
					or avatarAssetType == Enum.AvatarAssetType.DynamicHead
				then
					applyHeadMeta(object, meta) -- inferred equivalent call
				end
			else
				HumanoidDescriptionAssets.addChildAsset(object, avatarAssetType, asset.id, order)
			end
		end
	end
	object:SetAccessories(accessories, true)
	return id
end

return wearOutfitAssets