local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local HumanoidDescriptionAssets = require(AvatarWorkshop.Utils.HumanoidDescriptionAssets)

local function toHex(color: Color3): string -- 6 equivalent calls inferred from this helper
	return "#" .. string.upper(color:ToHex())
end

local function roundToEndpointIncrement(scale: number): number -- 6 equivalent calls inferred from this helper
	return math.round(scale * 100) / 100
end

local function toVector(vector: Vector3?, vector3: Vector3) -- 3 equivalent calls inferred from this helper
	if vector == nil or vector == vector3 then
		return nil
	end
	return { X = vector.X, Y = vector.Y, Z = vector.Z }
end

local function addAsset(assets, id: number, meta) -- 6 equivalent calls inferred from this helper
	if id ~= 0 then
		table.insert(assets, { id = id, meta = meta })
	end
end

local function getDynamicHeadMeta(humanoidDescription)
	local headShape
	for _, bodyPartDescription in humanoidDescription:GetChildren() do
		if
			bodyPartDescription:IsA("BodyPartDescription")
			and bodyPartDescription.BodyPart == Enum.BodyPart.Head
			and bodyPartDescription.HeadShape ~= ""
			and bodyPartDescription.HeadShape ~= "Default"
		then
			headShape = bodyPartDescription.HeadShape
		end
	end

	local success, result = pcall(function()
		return humanoidDescription.StaticFacialAnimation
	end)
	local staticFacialAnimation = if success and result == true then true else nil
	if headShape == nil and staticFacialAnimation == nil then
		return nil
	end
	return { version = 1, headShape = headShape, staticFacialAnimation = staticFacialAnimation }
end

local function getAccessoryMeta(accessory)
	local v = {
		version = 1,
		order = if accessory.IsLayered then accessory.Order else nil,
		puffiness = if accessory.IsLayered then accessory.Puffiness else nil,
		position = toVector(accessory.Position, Vector3.zero), -- inferred equivalent call
		rotation = toVector(accessory.Rotation, Vector3.zero), -- inferred equivalent call
		scale = toVector(accessory.Scale, Vector3.one), -- inferred equivalent call
	}

	if v.order == nil and v.puffiness == nil and v.position == nil and v.rotation == nil and v.scale == nil then
		return nil
	end
	return v
end

local function getAssets(p)
	local humanoidDescription = p.humanoidDescription
	local assets = {}

	addAsset(assets, humanoidDescription.Head, getDynamicHeadMeta(humanoidDescription)) -- inferred equivalent call

	for _, id in {
		humanoidDescription.Torso,
		humanoidDescription.LeftArm,
		humanoidDescription.RightArm,
		humanoidDescription.LeftLeg,
		humanoidDescription.RightLeg,
		humanoidDescription.Face,
		humanoidDescription.Shirt,
		humanoidDescription.Pants,
		humanoidDescription.GraphicTShirt,
		humanoidDescription.IdleAnimation,
		humanoidDescription.WalkAnimation,
		humanoidDescription.RunAnimation,
		humanoidDescription.JumpAnimation,
		humanoidDescription.FallAnimation,
		humanoidDescription.ClimbAnimation,
		humanoidDescription.SwimAnimation,
		humanoidDescription.MoodAnimation,
	} do
		addAsset(assets, id) -- inferred equivalent call
	end

	for _, accessory in humanoidDescription:GetAccessories(true) do
		addAsset(assets, accessory.AssetId, getAccessoryMeta(accessory)) -- inferred equivalent call
	end

	for _, child in humanoidDescription:GetChildren() do
		if child:IsA("MakeupDescription") then
			addAsset(assets, child.AssetId, { version = 1, order = child.Order }) -- inferred equivalent call
		elseif child:IsA("AvatarEffectDescription") then
			addAsset(assets, child.AssetId) -- inferred equivalent call
		end
	end

	addAsset(assets, p.gearId or 0) -- inferred equivalent call

	return assets
end

local function createOutfitRequestFromAvatarState(p, name: string)
	local humanoidDescription = p.humanoidDescription
	return {
		outfitDefinition = {
			updateOutfitModel = {
				name = name,
				bodyColors = {
					headColor = toHex(humanoidDescription.HeadColor), -- inferred equivalent call
					torsoColor = toHex(humanoidDescription.TorsoColor), -- inferred equivalent call
					rightArmColor = toHex(humanoidDescription.RightArmColor), -- inferred equivalent call
					leftArmColor = toHex(humanoidDescription.LeftArmColor), -- inferred equivalent call
					rightLegColor = toHex(humanoidDescription.RightLegColor), -- inferred equivalent call
					leftLegColor = toHex(humanoidDescription.LeftLegColor), -- inferred equivalent call
				},
				assets = getAssets(p),
				scale = {
					height = roundToEndpointIncrement(humanoidDescription.HeightScale), -- inferred equivalent call
					width = roundToEndpointIncrement(humanoidDescription.WidthScale), -- inferred equivalent call
					head = roundToEndpointIncrement(humanoidDescription.HeadScale), -- inferred equivalent call
					depth = roundToEndpointIncrement(humanoidDescription.DepthScale), -- inferred equivalent call
					proportion = roundToEndpointIncrement(humanoidDescription.ProportionScale), -- inferred equivalent call
					bodyType = roundToEndpointIncrement(humanoidDescription.BodyTypeScale), -- inferred equivalent call
				},
				playerAvatarType = if p.rigType == Enum.HumanoidRigType.R6 then 1 else 3,
			},
		},
	}
end

return createOutfitRequestFromAvatarState