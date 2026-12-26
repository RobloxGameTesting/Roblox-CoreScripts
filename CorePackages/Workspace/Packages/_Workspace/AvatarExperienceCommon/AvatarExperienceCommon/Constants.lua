local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local LabelAbuseTypeMapping = require(script.Parent.LabelAbuseTypeMapping)
local CategoryTypes = require(script.Parent.Types.CategoryTypes.CategoryTypes)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local OutfitTypes = require(script.Parent.Enums.OutfitTypes)
local InventoryOutfitType = AvatarExperienceModel.Enums.InventoryOutfitType
local FFlagAXCatalogMakeupSupport = AvatarExperienceFlags.FFlagAXCatalogMakeupSupport

local v = table.freeze({
	height = 1,
	width = 1,
	depth = 1,
	head = 1,
	bodyType = 0,
	proportion = 0,
})

local v2 = {
	["1"] = "Body",
	["2"] = "AvatarAnimations",
	["3"] = "Shoes",
	["4"] = "DynamicHead",
}

local byName = {}
local names = {}
local enumItems = Enum.AvatarAssetType:GetEnumItems()
for _, enumItem in enumItems do
	byName[enumItem.Name] = tostring(enumItem.Value)
	names[tostring(enumItem.Value)] = enumItem.Name
end

local keys = {
	[tostring(Enum.AssetType.Hat.Value)] = Enum.AccessoryType.Hat,
	[tostring(Enum.AssetType.HairAccessory.Value)] = Enum.AccessoryType.Hair,
	[tostring(Enum.AssetType.FaceAccessory.Value)] = Enum.AccessoryType.Face,
	[tostring(Enum.AssetType.NeckAccessory.Value)] = Enum.AccessoryType.Neck,
	[tostring(Enum.AssetType.ShoulderAccessory.Value)] = Enum.AccessoryType.Shoulder,
	[tostring(Enum.AssetType.FrontAccessory.Value)] = Enum.AccessoryType.Front,
	[tostring(Enum.AssetType.BackAccessory.Value)] = Enum.AccessoryType.Back,
	[tostring(Enum.AssetType.WaistAccessory.Value)] = Enum.AccessoryType.Waist,
	[tostring(Enum.AssetType.TShirtAccessory.Value)] = Enum.AccessoryType.TShirt,
	[tostring(Enum.AssetType.ShirtAccessory.Value)] = Enum.AccessoryType.Shirt,
	[tostring(Enum.AssetType.PantsAccessory.Value)] = Enum.AccessoryType.Pants,
	[tostring(Enum.AssetType.JacketAccessory.Value)] = Enum.AccessoryType.Jacket,
	[tostring(Enum.AssetType.SweaterAccessory.Value)] = Enum.AccessoryType.Sweater,
	[tostring(Enum.AssetType.ShortsAccessory.Value)] = Enum.AccessoryType.Shorts,
	[tostring(Enum.AssetType.LeftShoeAccessory.Value)] = Enum.AccessoryType.LeftShoe,
	[tostring(Enum.AssetType.RightShoeAccessory.Value)] = Enum.AccessoryType.RightShoe,
	[tostring(Enum.AssetType.DressSkirtAccessory.Value)] = Enum.AccessoryType.DressSkirt,
	[tostring(Enum.AssetType.EyebrowAccessory.Value)] = Enum.AccessoryType.Eyebrow,
	[tostring(Enum.AssetType.EyelashAccessory.Value)] = Enum.AccessoryType.Eyelash,
}

local dict = {}
for k, key in keys do
	dict[key] = k
end

local v3 = {
	[tostring(Enum.AssetType.TShirt.Value)] = "GraphicTShirt",
	[tostring(Enum.AssetType.Hat.Value)] = "HatAccessory",
	[tostring(Enum.AssetType.Shirt.Value)] = "Shirt",
	[tostring(Enum.AssetType.Pants.Value)] = "Pants",
	[tostring(Enum.AssetType.Head.Value)] = "Head",
	[tostring(Enum.AssetType.Face.Value)] = "Face",
	[tostring(Enum.AssetType.Torso.Value)] = "Torso",
	[tostring(Enum.AssetType.RightArm.Value)] = "RightArm",
	[tostring(Enum.AssetType.LeftArm.Value)] = "LeftArm",
	[tostring(Enum.AssetType.LeftLeg.Value)] = "LeftLeg",
	[tostring(Enum.AssetType.RightLeg.Value)] = "RightLeg",
	[tostring(Enum.AssetType.HairAccessory.Value)] = "HairAccessory",
	[tostring(Enum.AssetType.FaceAccessory.Value)] = "FaceAccessory",
	[tostring(Enum.AssetType.NeckAccessory.Value)] = "NeckAccessory",
	[tostring(Enum.AssetType.ShoulderAccessory.Value)] = "ShouldersAccessory",
	[tostring(Enum.AssetType.FrontAccessory.Value)] = "FrontAccessory",
	[tostring(Enum.AssetType.BackAccessory.Value)] = "BackAccessory",
	[tostring(Enum.AssetType.WaistAccessory.Value)] = "WaistAccessory",
	[tostring(Enum.AssetType.ClimbAnimation.Value)] = "ClimbAnimation",
	[tostring(Enum.AssetType.FallAnimation.Value)] = "FallAnimation",
	[tostring(Enum.AssetType.IdleAnimation.Value)] = "IdleAnimation",
	[tostring(Enum.AssetType.JumpAnimation.Value)] = "JumpAnimation",
	[tostring(Enum.AssetType.RunAnimation.Value)] = "RunAnimation",
	[tostring(Enum.AssetType.SwimAnimation.Value)] = "SwimAnimation",
	[tostring(Enum.AssetType.WalkAnimation.Value)] = "WalkAnimation",
	[tostring(Enum.AssetType.MoodAnimation.Value)] = "MoodAnimation",

	[tostring(Enum.AssetType.DynamicHead.Value)] = "Head",
}

local v4 = {
	bodyType = "BodyTypeScale",
	head = "HeadScale",
	height = "HeightScale",
	proportion = "ProportionScale",
	depth = "DepthScale",
	width = "WidthScale",
}

local v5 = {
	headColor3 = "HeadColor",
	leftArmColor3 = "LeftArmColor",
	leftLegColor3 = "LeftLegColor",
	rightArmColor3 = "RightArmColor",
	rightLegColor3 = "RightLegColor",
	torsoColor3 = "TorsoColor",
}

local v6 = {
	IS_LEFT = "IS_LEFT",
	IS_RIGHT = "IS_RIGHT",
}

local v7 = {
	Seen = "AXTooltipSeen",
	TimeDismiss = "AXTooltipTimeDismiss",
	ClickDismiss = "AXTooltipClickDismiss",
	CallbackDismiss = "AXTooltipCallbackDismiss",
}

local v8 = {
	CreateOutfitKey = "avatar.createOutfit",
	CreateMakeupLookKey = FFlagAXCatalogMakeupSupport and "avatar.createMakeupLook" or nil,
}

local v9 = {
	[byName.EyebrowAccessory] = 0,
	[byName.EyelashAccessory] = 1,
	[byName.Pants] = 2,
	[byName.Shirt] = 3,
	[byName.TShirt] = 4,
	[byName.LeftShoeAccessory] = 5,
	[byName.RightShoeAccessory] = 5,
	[byName.PantsAccessory] = 6,
	[byName.ShortsAccessory] = 7,
	[byName.DressSkirtAccessory] = 8,
	[byName.TShirtAccessory] = 9,
	[byName.ShirtAccessory] = 10,
	[byName.SweaterAccessory] = 11,
	[byName.JacketAccessory] = 12,
	[byName.HairAccessory] = 13,
}

local v10 = {
	[tostring(Enum.AssetType.TShirtAccessory.Value)] = Enum.AccessoryType.TShirt,
	[tostring(Enum.AssetType.ShirtAccessory.Value)] = Enum.AccessoryType.Shirt,
	[tostring(Enum.AssetType.PantsAccessory.Value)] = Enum.AccessoryType.Pants,
	[tostring(Enum.AssetType.JacketAccessory.Value)] = Enum.AccessoryType.Jacket,
	[tostring(Enum.AssetType.SweaterAccessory.Value)] = Enum.AccessoryType.Sweater,
	[tostring(Enum.AssetType.ShortsAccessory.Value)] = Enum.AccessoryType.Shorts,
	[tostring(Enum.AssetType.LeftShoeAccessory.Value)] = Enum.AccessoryType.LeftShoe,
	[tostring(Enum.AssetType.RightShoeAccessory.Value)] = Enum.AccessoryType.RightShoe,
	[tostring(Enum.AssetType.DressSkirtAccessory.Value)] = Enum.AccessoryType.DressSkirt,
	[tostring(Enum.AssetType.HairAccessory.Value)] = Enum.AccessoryType.Hair,
	[tostring(Enum.AssetType.EyebrowAccessory.Value)] = Enum.AccessoryType.Eyebrow,
	[tostring(Enum.AssetType.EyelashAccessory.Value)] = Enum.AccessoryType.Eyelash,
}

local v11 = {
	[byName.EyeMakeup] = true,
	[byName.FaceMakeup] = true,
	[byName.LipMakeup] = true,
	[byName.EyebrowAccessory] = true,
	[byName.EyelashAccessory] = true,
}

local v12 = {
	Avatar = "Avatar",
	Makeup = "Makeup",
	Outfit = "Outfit",
	AvatarMoment = "AvatarMoment",
}

local v13 = {
	[byName.EyeMakeup] = Enum.MakeupType.Eye,
	[byName.FaceMakeup] = Enum.MakeupType.Face,
	[byName.LipMakeup] = Enum.MakeupType.Lip,
}

local makeups = {
	[Enum.MakeupType.Eye] = byName.EyeMakeup,
	[Enum.MakeupType.Face] = byName.FaceMakeup,
	[Enum.MakeupType.Lip] = byName.LipMakeup,
}

local v14 = {
	[byName.FaceMakeup] = 0,
	[byName.LipMakeup] = 1,
	[byName.EyeMakeup] = 2,
}

local v15 = {
	Head = Enum.BodyPart.Head,
	LeftArm = Enum.BodyPart.LeftArm,
	LeftLeg = Enum.BodyPart.LeftLeg,
	RightArm = Enum.BodyPart.RightArm,
	RightLeg = Enum.BodyPart.RightLeg,
	Torso = Enum.BodyPart.Torso,
}

local v16 = {
	AttributeKey = "IXP_LAYER",
	TagName = "WIDGET",
}

local v17 = {
	[InventoryOutfitType.Body] = OutfitTypes.Avatar,
	[InventoryOutfitType.Avatar] = OutfitTypes.Avatar,
	[InventoryOutfitType.DynamicHead] = OutfitTypes.DynamicHead,
	[InventoryOutfitType.Shoes] = OutfitTypes.Shoes,
	[InventoryOutfitType.Animations] = OutfitTypes.Animations,
	[InventoryOutfitType.PurchasedMakeup] = OutfitTypes.Makeup,
	[InventoryOutfitType.CreatedMakeup] = OutfitTypes.Makeup,
}

local InventoryTypeIdToInventoryOutfitType = AvatarExperienceModel.Constants.InventoryTypeIdToInventoryOutfitType
local InventoryOutfitTypeToInventoryTypeId = AvatarExperienceModel.Constants.InventoryOutfitTypeToInventoryTypeId

return {
	BODY_BUNDLE_TYPE_ID = "1",
	SPAWN_EFFECT_ASSET_TYPE_ID_STRING = "97",
	AVATAR_ANIMATIONS_BUNDLE_TYPE_ID = "2",
	SHOES_BUNDLE_TYPE_ID = "3",
	DYNAMIC_HEAD_BUNDLE_TYPE_ID = "4",
	DEFAULT_AVATAR_SCALES = v,
	BUNDLE_TYPE_ID_STRING_TO_NAME_FOR_BACKEND = v2,
	ASSET_TYPE_TO_ACCESSORY_TYPE = keys,
	ACCESSORY_TYPE_TO_ASSET_TYPE = dict,
	ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP = v3,
	HUMANOID_DESCRIPTION_SCALE_TO_NAME = v4,
	BODY_PART_FOR_SKIN_COLORING_ID_TO_HUMANOID_DESCRIPTION = v5,
	ASSET_TYPE_NAME_TO_ID_STRING = byName,
	ASSET_TYPE_ID_STRING_TO_NAME = names,
	NAVIGATION_DIRECTION = v6,
	LANDSCAPE_UI_WIDTH_PERCENTAGE = 0.6,
	LANDSCAPE_SCENE_WIDTH_PERCENTAGE = 0.4,
	AVATAR_BLOCKY_DEFAULT_BUNDLE_ID = "356",
	AX_TOOLTIP_STORAGE_KEY = "AXTooltipStorageKey",
	AX_TOOLTIP_COUNTERS = v7,
	AVATAR_EDITOR_CONSTANTS = v8,
	LAYERED_CLOTHING_ORDER = v9,
	LAYERED_ASSET_TYPES = v10,
	ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE = v13,
	MAKEUP_TYPE_TO_ASSET_TYPE_ID = makeups,
	LAYERED_MAKEUP_ORDER = v14,
	MAKEUP_LOOK_ASSET_TYPES = v11,
	MAX_MAKEUP_LAYERS = 6,
	LOOK_TYPE = v12,
	MIN_MAKEUP_ITEMS_FOR_LAYERING_BUTTON = 2,
	LabelAbuseTypeMapping = LabelAbuseTypeMapping,
	BODY_PART_NAME_TO_ENUM = v15,
	STATIC_FACIAL_ANIMATION = "StaticFacialAnimation",
	NON_EDITABLE_MAKEUP_GRANT_KEY = "NonEditableMakeup",
	INVENTORY_OUTFIT_TYPE_TO_OUTFIT_TYPE = v17,
	INVENTORY_TYPE_ID_TO_INVENTORY_OUTFIT_TYPE = InventoryTypeIdToInventoryOutfitType,
	INVENTORY_OUTFIT_TYPE_TO_INVENTORY_TYPE_ID = InventoryOutfitTypeToInventoryTypeId,
	IXP_WIDGET_LAYER_EXPOSURE = v16,
}