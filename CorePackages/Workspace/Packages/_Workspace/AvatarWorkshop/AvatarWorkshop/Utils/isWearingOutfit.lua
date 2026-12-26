local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local HumanoidDescriptionAssets = require(AvatarWorkshop.Utils.HumanoidDescriptionAssets)
local getOutfitKind = require(AvatarWorkshop.Utils.getOutfitKind)

local assetTypeToAccessoryType = AvatarAssetTypeMappings.assetTypeToAccessoryType

local enableFacsDisableOverride2 = game:GetEngineFeature("EnableFacsDisableOverride2")

local set = {
	[assetTypeToAccessoryType[Enum.AvatarAssetType.EyebrowAccessory]] = true,
	[assetTypeToAccessoryType[Enum.AvatarAssetType.EyelashAccessory]] = true,
}

local function isSameNumber(a: number?, b: number?): boolean -- 9 equivalent calls inferred from this helper
	if a == nil or b == nil then
		return a == b
	end
	return math.abs(a - b) < 0.001
end

local function isSameVector(a: Vector3?, b: Vector3?) -- 3 equivalent calls inferred from this helper
	if a == nil or b == nil then
		return a == b
	end
	return isSameNumber(a.X, b.X) and isSameNumber(a.Y, b.Y) and isSameNumber(a.Z, b.Z) -- inferred equivalent call
end

local function isSameAdjustment(accessory, accessory2) -- 1 equivalent call inferred from this helper
	return isSameVector(accessory.Position, accessory2.Position) -- inferred equivalent call
		and isSameVector(accessory.Rotation, accessory2.Rotation) -- inferred equivalent call
		and isSameVector(accessory.Scale, accessory2.Scale) -- inferred equivalent call
end

local function getWornAssetIds(p) -- 2 equivalent calls inferred from this helper
	local idSet = {}
	for _, equippedAssetId in HumanoidDescriptionAssets.getEquippedAssetIds(p.humanoidDescription) do
		idSet[equippedAssetId] = true
	end
	if p.gearId then
		idSet[p.gearId] = true
	end
	return idSet
end

local function getAccessoriesById(humanoidDescription) -- 2 equivalent calls inferred from this helper
	local accessoriesByAssetId = {}
	for _, accessory in HumanoidDescriptionAssets.getAccessories(humanoidDescription) do
		accessoriesByAssetId[accessory.AssetId] = accessory
	end
	return accessoriesByAssetId
end

local function getLayeredClothingOrders(accessories)
	local orders = {}
	for k, accessory in accessories do
		if accessory.IsLayered and accessory.Order then
			orders[k] = accessory.Order
		end
	end
	return orders
end

local function getMakeupOrders(humanoidDescription)
	local ordersByAssetId = {}
	for _, makeupDescription in humanoidDescription:GetChildren() do
		if makeupDescription:IsA("MakeupDescription") then
			ordersByAssetId[makeupDescription.AssetId] = makeupDescription.Order
		end
	end
	return ordersByAssetId
end

local function getMakeupIds(humanoidDescription, accessories)
	local makeupIds = {}
	for makeupId in getMakeupOrders(humanoidDescription) do
		table.insert(makeupIds, makeupId)
	end
	for makeupId, accessory in accessories do
		if set[accessory.AccessoryType] then
			table.insert(makeupIds, makeupId)
		end
	end
	return makeupIds
end

local function getHeadShape(humanoidDescription) -- 2 equivalent calls inferred from this helper
	local headPartDescription = HumanoidDescriptionAssets.getHeadPartDescription(humanoidDescription)
	return if headPartDescription then headPartDescription.HeadShape else nil
end

local function keepsOrder(orders, orders2): boolean
	for k, order in orders do
		local order2 = orders2[k]
		if order2 == nil then
			continue
		end
		for k2, order3 in orders do
			local order4 = orders2[k2]
			if order4 ~= nil and order3 > order and order4 < order2 then
				return false
			end
		end
	end
	return true
end

local function isWearingOutfit(p, kind: string, p2): boolean
	local humanoidDescription = p.humanoidDescription
	local humanoidDescription2 = p2.humanoidDescription
	local wornAssetIds = getWornAssetIds(p) -- inferred equivalent call
	local wornAssetIds2 = getWornAssetIds(p2) -- inferred equivalent call
	for k in wornAssetIds do
		if not wornAssetIds2[k] then
			return false
		end
	end
	if kind == "DynamicHead" then
		return humanoidDescription.Head ~= 0
	end
	local accessories = getAccessoriesById(humanoidDescription) -- inferred equivalent call
	local accessories2 = getAccessoriesById(humanoidDescription2) -- inferred equivalent call
	for k, accessory in accessories do
		local accessory2 = accessories2[k]
		if accessory2 == nil or not isSameAdjustment(accessory, accessory2) then -- inferred equivalent call
			return false
		end
	end

	if
		humanoidDescription.Head ~= 0
		and (
			getHeadShape(humanoidDescription) ~= getHeadShape(humanoidDescription2) -- inferred equivalent call
			or enableFacsDisableOverride2
				and humanoidDescription.StaticFacialAnimation ~= humanoidDescription2.StaticFacialAnimation
		)
	then
		return false
	end

	if
		not keepsOrder(getLayeredClothingOrders(accessories), getLayeredClothingOrders(accessories2))
		or not keepsOrder(getMakeupOrders(humanoidDescription), getMakeupOrders(humanoidDescription2))
	then
		return false
	end

	if kind == "EditableAvatar" or kind == "FullyQualifiedOutfit" then
		if
			p2.rigType ~= p.rigType
			or not isSameNumber(humanoidDescription2.HeightScale, humanoidDescription.HeightScale) -- inferred equivalent call
			or not isSameNumber(humanoidDescription2.WidthScale, humanoidDescription.WidthScale) -- inferred equivalent call
			or not isSameNumber(humanoidDescription2.HeadScale, humanoidDescription.HeadScale) -- inferred equivalent call
			or not isSameNumber(humanoidDescription2.DepthScale, humanoidDescription.DepthScale) -- inferred equivalent call
			or not isSameNumber(humanoidDescription2.ProportionScale, humanoidDescription.ProportionScale) -- inferred equivalent call
			or not isSameNumber(humanoidDescription2.BodyTypeScale, humanoidDescription.BodyTypeScale) -- inferred equivalent call
		then
			return false
		end

		if
			kind == "EditableAvatar"
			and (
				humanoidDescription2.HeadColor:ToHex() ~= humanoidDescription.HeadColor:ToHex()
				or humanoidDescription2.TorsoColor:ToHex() ~= humanoidDescription.TorsoColor:ToHex()
				or humanoidDescription2.LeftArmColor:ToHex() ~= humanoidDescription.LeftArmColor:ToHex()
				or humanoidDescription2.RightArmColor:ToHex() ~= humanoidDescription.RightArmColor:ToHex()
				or humanoidDescription2.LeftLegColor:ToHex() ~= humanoidDescription.LeftLegColor:ToHex()
				or humanoidDescription2.RightLegColor:ToHex() ~= humanoidDescription.RightLegColor:ToHex()
			)
		then
			return false
		end

		local spawnEffect
		if HumanoidDescriptionAssets.getSpawnEffect(humanoidDescription) then
			spawnEffect = nil
		else
			spawnEffect = HumanoidDescriptionAssets.getSpawnEffect(humanoidDescription2)
		end
		for assetId in wornAssetIds2 do
			if not (wornAssetIds[assetId] or spawnEffect and assetId == spawnEffect.AssetId) then
				return false
			end
		end
	elseif kind == "Makeup" then
		for _, makeupId in getMakeupIds(humanoidDescription2, accessories2) do
			if not wornAssetIds[makeupId] then
				return false
			end
		end
	end
	return true
end

return isWearingOutfit