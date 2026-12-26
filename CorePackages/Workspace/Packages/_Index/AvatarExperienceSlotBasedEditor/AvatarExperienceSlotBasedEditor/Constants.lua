local Types = require(script.Parent.Types)
local InventoryFilters = require(script.Parent.Enums.InventoryFilters)
local SlotType = require(script.Parent.Enums.SlotType)
local Constants = {}
local Categories = require(script.Parent.Enums.Categories)

local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local AvatarEditorSubcategories = AvatarExperienceModel.Enums.AvatarEditorSubcategories
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagRemoveClassicHeadsAndFaces = AvatarExperienceFlags.FFlagRemoveClassicHeadsAndFaces
local FFlagAXMigrateBuilderIcons = AvatarExperienceFlags.FFlagAXMigrateBuilderIcons
local FFlagAXSlotsDesktopRedesign = AvatarExperienceFlags.FFlagAXSlotsDesktopRedesign
local FFlagAXInventoryDurablesExpiredFilter = AvatarExperienceFlags.FFlagAXInventoryDurablesExpiredFilter
local FFlagAXCustomizeBackgrounds = AvatarExperienceFlags.FFlagAXCustomizeBackgrounds
local FFlagAXDownrankMakeupCustomize = AvatarExperienceFlags.FFlagAXDownrankMakeupCustomize
local FFlagAXSpawnEffects = AvatarExperienceFlags.FFlagAXSpawnEffects
local FFlagAXSpawnEffectsNewIcon = AvatarExperienceFlags.FFlagAXSpawnEffectsNewIcon
local FFlagAXEnableInventorySearch = AvatarExperienceFlags.FFlagAXEnableInventorySearch

local iconName = require(parent.Foundation).Enums.IconName
local iconVariant = require(parent.Foundation).Enums.IconVariant

local icons = {
	FullBody = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonStanding, variant = iconVariant.Filled }
		else "icons/menu/clothing/body_on",

	ClassicHead = if FFlagAXMigrateBuilderIcons
		then { name = iconName.HeadBlank, variant = iconVariant.Filled }
		else "icons/menu/clothing/classicHead_on",

	Hair = if FFlagAXMigrateBuilderIcons
		then { name = iconName.HeadFemale, variant = iconVariant.Filled }
		else "icons/menu/clothing/hair_on",

	Faces = if FFlagAXMigrateBuilderIcons
		then { name = iconName.FaceWinking, variant = iconVariant.Filled }
		else "icons/menu/clothing/faces_on",

	Clothing = if FFlagAXMigrateBuilderIcons
		then { name = iconName.ClothesHanger, variant = iconVariant.Filled }
		else "icons/menu/clothing/clothing_on",

	Jackets = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Jacket, variant = iconVariant.Filled }
		else "icons/menu/clothing/jackets_on",

	Shirts = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Shirt, variant = iconVariant.Filled }
		else "icons/menu/clothing/shirts_on",

	Pants = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Pants, variant = iconVariant.Filled }
		else "icons/menu/clothing/pants_on",

	Shoes = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Shoe, variant = iconVariant.Filled }
		else "icons/menu/clothing/shoes_on",

	ClassicTShirts = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Tshirt_2dText, variant = iconVariant.Filled }
		else "icons/menu/clothing/classicTshirts_on",

	ClassicShirts = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Shirt_2dText, variant = iconVariant.Filled }
		else "icons/menu/clothing/classicShirts_on",

	ClassicPants = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Pants_2dText, variant = iconVariant.Filled }
		else "icons/menu/clothing/classicPants_on",

	Accessories = if FFlagAXMigrateBuilderIcons
		then { name = iconName.BowTie, variant = iconVariant.Filled }
		else "icons/menu/clothing/accessories_off",

	Head = if FFlagAXMigrateBuilderIcons
		then { name = iconName.HatFedora, variant = iconVariant.Filled }
		else "icons/menu/clothing/hats_on",

	Face = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Glasses, variant = iconVariant.Filled }
		else "icons/menu/clothing/eyes_on",

	Neck = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Necklace, variant = iconVariant.Filled }
		else "icons/menu/clothing/neck_off",

	Shoulder = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Parrot, variant = iconVariant.Filled }
		else "icons/menu/clothing/shoulder_on",

	Front = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Purse, variant = iconVariant.Filled }
		else "icons/menu/clothing/front_on",

	Back = if FFlagAXMigrateBuilderIcons
		then { name = iconName.ButterflyWings, variant = iconVariant.Filled }
		else "icons/menu/clothing/back_on",

	Waist = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Belt, variant = iconVariant.Filled }
		else "icons/menu/clothing/waist_on",

	Gear = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Sword, variant = iconVariant.Filled }
		else "icons/menu/clothing/gear_on",

	Animation = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonTeleport, variant = iconVariant.Filled }
		else "icons/menu/clothing/animation_off",

	Idle = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonStanding, variant = iconVariant.Filled }
		else "icons/menu/clothing/idle_on",

	Walk = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonWalking, variant = iconVariant.Filled }
		else "icons/menu/clothing/walk_off",

	Jump = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonJumping, variant = iconVariant.Filled }
		else "icons/menu/clothing/jump_off",

	Fall = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonFalling, variant = iconVariant.Filled }
		else "icons/menu/clothing/fall_off",

	Climb = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonClimbing, variant = iconVariant.Filled }
		else "icons/menu/clothing/climb_off",

	Swim = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonSwimming, variant = iconVariant.Filled }
		else "icons/menu/clothing/swim_off",

	Emote = if FFlagAXMigrateBuilderIcons
		then { name = iconName.SquareFaceWavingHand, variant = iconVariant.Filled }
		else "icons/controls/emoteOn",

	Reset = if FFlagAXMigrateBuilderIcons
		then { name = iconName.ArrowSpinClockwise, variant = iconVariant.Regular }
		else "icons/actions/reset",

	Undo = if FFlagAXMigrateBuilderIcons
		then { name = iconName.ArrowCurlToLeft, variant = iconVariant.Regular }
		else "icons/actions/edit/undo",

	Redo = if FFlagAXMigrateBuilderIcons
		then { name = iconName.ArrowCurlToRight, variant = iconVariant.Regular }
		else "icons/actions/edit/redo",

	Torso = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Torso, variant = iconVariant.Filled }
		else "icons/menu/clothing/torsos_on",

	Arm = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Arm, variant = iconVariant.Filled }
		else "icons/menu/clothing/arms_on",

	Leg = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Leg, variant = iconVariant.Filled }
		else "icons/menu/clothing/legs_on",

	Inventory = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Backpack, variant = iconVariant.Regular }
		else "icons/menu/inventoryOff",

	Adjust = if FFlagAXMigrateBuilderIcons
		then { name = iconName.ThreeSlidersHorizontal, variant = iconVariant.Regular }
		else "icons/actions/adjust",

	Success = if FFlagAXMigrateBuilderIcons
		then { name = iconName.CheckLarge, variant = iconVariant.Filled }
		else "icons/status/success_small",

	Add = if FFlagAXMigrateBuilderIcons
		then { name = iconName.CirclePlus, variant = iconVariant.Regular }
		else "icons/actions/edit/add",

	Build = if FFlagAXMigrateBuilderIcons
		then { name = iconName.PersonStandingDualArrowsVertical, variant = iconVariant.Filled }
		else "icons/menu/clothing/build_on",

	Eyelashes = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Eyelashes, variant = iconVariant.Regular }
		else iconName.Eyelashes,
	Eyebrows = if FFlagAXMigrateBuilderIcons
		then { name = iconName.Eyebrows, variant = iconVariant.Regular }
		else iconName.Eyebrows,
	Backgrounds = { name = iconName.Image, variant = iconVariant.Filled },
	SpawnEffects = {
		name =
			if FFlagAXSpawnEffectsNewIcon then iconName.PersonStandingInEllipse else iconName.SquareDashedPersonStanding,
		variant = iconVariant.Filled,
	},
}

local bodyAssetTypes = {
	Enum.AssetType.LeftLeg,
	Enum.AssetType.RightLeg,
	Enum.AssetType.LeftArm,
	Enum.AssetType.RightArm,
	Enum.AssetType.Torso,
	Enum.AssetType.Head,
	Enum.AssetType.DynamicHead,
}

local list = { Categories.All, Categories.Avatars, Categories.Body }
if not FFlagAXDownrankMakeupCustomize then
	table.insert(list, Categories.Makeup)
end
table.insert(list, Categories.Clothing)
table.insert(list, Categories.Accessories)
if FFlagAXCustomizeBackgrounds then
	table.insert(list, Categories.Backgrounds)
end
table.insert(list, Categories.Animations)
table.insert(list, Categories.Emotes)
if FFlagAXDownrankMakeupCustomize then
	table.insert(list, Categories.Makeup)
end

local dict = {}
for i, item in list do
	dict[item] = i - 1
end

local slotEditorCategories = {
	[Categories.All] = {
		name = "All",
		nameTranslationKey = FFlagAXSlotsDesktopRedesign and "Feature.Avatar.Heading.All"
			or "Feature.Catalog.Label.Avatars",

		index = dict[Categories.All],
		slots = {},
		hide = true,
		disableScrollAway = if FFlagAXEnableInventorySearch then true else nil,
	},
	[Categories.Avatars] = {
		name = "Avatars",
		nameTranslationKey = "Feature.Catalog.Label.Avatars",
		index = dict[Categories.Avatars],
		slots = {},
	},
	[Categories.Body] = {
		name = "Body",
		nameTranslationKey = "Feature.Catalog.Label.Body",
		index = dict[Categories.Body],
		slots = if not FFlagRemoveClassicHeadsAndFaces
			then {
				{
					name = "Body",
					nameTranslationKey = "Feature.Catalog.Label.FullBody",
					editorSubcategory = AvatarEditorSubcategories.PurchasedCharacters,
					assetTypes = {},
				},
				{
					nameTranslationKey = "Feature.Avatar.Label.Hair",
					icon = icons.Hair,
					editorSubcategory = AvatarEditorSubcategories.Hair,
					assetTypes = { Enum.AvatarAssetType.HairAccessory },
				},
				{
					nameTranslationKey = "Feature.Avatar.Label.Head",
					icon = icons.ClassicHead,
					editorSubcategory = AvatarEditorSubcategories.Heads,
					assetTypes = { Enum.AvatarAssetType.DynamicHead, Enum.AvatarAssetType.Head },
				},
				{
					name = "Classic Face",
					nameTranslationKey = "Feature.Avatar.Label.Face",
					icon = icons.Faces,
					editorSubcategory = AvatarEditorSubcategories.ClassicFaces,
					assetTypes = { Enum.AvatarAssetType.Face },
				},
				{
					name = "Build",
					nameTranslationKey = "Feature.Avatar.Label.Build",
					assetTypes = {},
					icon = icons.Build,
					editorSubcategory = AvatarEditorSubcategories.Build,
				},
				{
					name = "Skin",
					nameTranslationKey = "Feature.Avatar.Label.Skin",
					editorSubcategory = AvatarEditorSubcategories.Skin,
					assetTypes = {},
				},
			}
			else {
				{
					name = "Body",
					nameTranslationKey = "Feature.Catalog.Label.FullBody",
					editorSubcategory = AvatarEditorSubcategories.PurchasedCharacters,
					assetTypes = {},
				},
				{
					nameTranslationKey = "Feature.Avatar.Label.Hair",
					icon = icons.Hair,
					editorSubcategory = AvatarEditorSubcategories.Hair,
					assetTypes = { Enum.AvatarAssetType.HairAccessory },
				},
				{
					nameTranslationKey = "Feature.Avatar.Label.Head",
					icon = icons.ClassicHead,
					editorSubcategory = AvatarEditorSubcategories.Heads,
					assetTypes = { Enum.AvatarAssetType.DynamicHead },
				},
				{
					name = "Build",
					nameTranslationKey = "Feature.Avatar.Label.Build",
					assetTypes = {},
					icon = icons.Build,
					editorSubcategory = AvatarEditorSubcategories.Build,
				},
				{
					name = "Skin",
					nameTranslationKey = "Feature.Avatar.Label.Skin",
					editorSubcategory = AvatarEditorSubcategories.Skin,
					assetTypes = {},
				},
			},
	},
	[Categories.Makeup] = {
		name = "Makeup",
		nameTranslationKey = "Feature.Avatar.Label.Makeup",
		index = dict[Categories.Makeup],
		resetSlotOnClearAll = true,
		slots = {
			{
				nameTranslationKey = "Feature.Avatar.Label.Eyelashes",
				icon = icons.Eyelashes,
				editorSubcategory = AvatarEditorSubcategories.MakeupLooks,
				eligibleSubcategories = {
					AvatarEditorSubcategories.MakeupLooks,
					AvatarEditorSubcategories.EyeMakeup,
					AvatarEditorSubcategories.FaceMakeup,
					AvatarEditorSubcategories.LipMakeup,
				},
				assetTypes = {},
				hide = true,
			},
			{
				slotType = SlotType.LayeredSlot,
				layerLimit = 6,
				name = "Makeup",
				nameTranslationKey = "Feature.Avatar.Label.MakeupLayer",
				eligibleSubcategories = {
					AvatarEditorSubcategories.EyeMakeup,
					AvatarEditorSubcategories.FaceMakeup,
					AvatarEditorSubcategories.LipMakeup,
				},
				editorSubcategory = AvatarEditorSubcategories.EyeMakeup,
				assetTypes = {
					Enum.AvatarAssetType.EyeMakeup,
					Enum.AvatarAssetType.FaceMakeup,
					Enum.AvatarAssetType.LipMakeup,
				},
				deselectable = true,
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Eyelashes",
				icon = icons.Eyelashes,
				editorSubcategory = AvatarEditorSubcategories.Eyelashes,
				assetTypes = { Enum.AvatarAssetType.EyelashAccessory },
				deselectable = true,
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Eyebrows",
				icon = icons.Eyebrows,
				editorSubcategory = AvatarEditorSubcategories.Eyebrows,
				assetTypes = { Enum.AvatarAssetType.EyebrowAccessory },
				deselectable = true,
			},
		},
	},
	[Categories.Clothing] = {
		name = "Clothing",
		nameTranslationKey = "Feature.Catalog.Label.Clothing",
		index = dict[Categories.Clothing],
		slots = {
			{
				nameTranslationKey = "Feature.Avatar.Label.Top",
				icon = icons.Shirts,
				editorSubcategory = AvatarEditorSubcategories.Tops,
				assetTypes = {
					Enum.AvatarAssetType.ShirtAccessory,
					Enum.AvatarAssetType.TShirtAccessory,
					Enum.AvatarAssetType.SweaterAccessory,
				},
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Outerwear",
				icon = icons.Jackets,
				editorSubcategory = AvatarEditorSubcategories.Outerwear,
				assetTypes = { Enum.AvatarAssetType.JacketAccessory },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Bottom",
				icon = icons.Pants,
				editorSubcategory = AvatarEditorSubcategories.Bottoms,
				assetTypes = {
					Enum.AvatarAssetType.PantsAccessory,
					Enum.AvatarAssetType.ShortsAccessory,
					Enum.AvatarAssetType.DressSkirtAccessory,
				},
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Shoes",
				icon = icons.Shoes,
				editorSubcategory = AvatarEditorSubcategories.Shoes,
				assetTypes = { Enum.AvatarAssetType.RightShoeAccessory },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.ShirtClassic",
				icon = icons.ClassicShirts,
				editorSubcategory = AvatarEditorSubcategories.ClassicShirts,
				assetTypes = { Enum.AvatarAssetType.Shirt },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.PantsClassic",
				icon = icons.ClassicPants,
				editorSubcategory = AvatarEditorSubcategories.ClassicPants,
				assetTypes = { Enum.AvatarAssetType.Pants },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.TShirtClassic",
				icon = icons.ClassicTShirts,
				editorSubcategory = AvatarEditorSubcategories.ClassicTShirts,
				assetTypes = { Enum.AvatarAssetType.TShirt },
			},
		},
	},
	[Categories.Accessories] = {
		name = "Accessories",
		nameTranslationKey = "Feature.Catalog.LabelAccessories",
		index = dict[Categories.Accessories],
		slots = {
			{
				name = "Head",
				nameTranslationKey = "Feature.Avatar.Label.Head",
				icon = icons.Head,
				editorSubcategory = AvatarEditorSubcategories.Hats,
				assetTypes = { Enum.AvatarAssetType.Hat },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Face",
				icon = icons.Face,
				editorSubcategory = AvatarEditorSubcategories.Face,
				assetTypes = { Enum.AvatarAssetType.FaceAccessory },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Neck",
				icon = icons.Neck,
				editorSubcategory = AvatarEditorSubcategories.Neck,
				assetTypes = { Enum.AvatarAssetType.NeckAccessory },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Back",
				icon = icons.Back,
				editorSubcategory = AvatarEditorSubcategories.Back,
				assetTypes = { Enum.AvatarAssetType.BackAccessory },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Waist",
				icon = icons.Waist,
				editorSubcategory = AvatarEditorSubcategories.Waist,
				assetTypes = { Enum.AvatarAssetType.WaistAccessory },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Shoulder",
				icon = icons.Shoulder,
				editorSubcategory = AvatarEditorSubcategories.Shoulder,
				assetTypes = { Enum.AvatarAssetType.ShoulderAccessory },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Front",
				icon = icons.Front,
				editorSubcategory = AvatarEditorSubcategories.Front,
				assetTypes = { Enum.AvatarAssetType.FrontAccessory },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Gear",
				icon = icons.Gear,
				editorSubcategory = AvatarEditorSubcategories.Gear,
				assetTypes = { Enum.AvatarAssetType.Gear },
			},
		},
	},
	[Categories.Backgrounds] = if FFlagAXCustomizeBackgrounds
		then {
			name = "Backgrounds",
			nameTranslationKey = "Feature.Catalog.Label.Backgrounds",
			index = dict[Categories.Backgrounds],
			slots = {},
		}
		else nil,
	[Categories.Animations] = {
		name = "Animations",
		nameTranslationKey = "Feature.Avatar.Heading.Animations",
		index = dict[Categories.Animations],
		slots = {
			{
				nameTranslationKey = "Feature.Avatar.Label.AnimationFullSet",
				icon = icons.Animation,
				editorSubcategory = AvatarEditorSubcategories.AnimationFullSets,
				assetTypes = { Enum.AvatarAssetType.IdleAnimation },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Idle",
				icon = icons.Idle,
				editorSubcategory = AvatarEditorSubcategories.IdleAnimations,
				assetTypes = { Enum.AvatarAssetType.IdleAnimation },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Walk",
				icon = icons.Walk,
				editorSubcategory = AvatarEditorSubcategories.WalkAnimations,
				assetTypes = { Enum.AvatarAssetType.WalkAnimation },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Run",
				icon = icons.Animation,
				editorSubcategory = AvatarEditorSubcategories.RunAnimations,
				assetTypes = { Enum.AvatarAssetType.RunAnimation },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Jump",
				icon = icons.Jump,
				editorSubcategory = AvatarEditorSubcategories.JumpAnimations,
				assetTypes = { Enum.AvatarAssetType.JumpAnimation },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Fall",
				icon = icons.Fall,
				editorSubcategory = AvatarEditorSubcategories.FallAnimations,
				assetTypes = { Enum.AvatarAssetType.FallAnimation },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Climb",
				icon = icons.Climb,
				editorSubcategory = AvatarEditorSubcategories.ClimbAnimations,
				assetTypes = { Enum.AvatarAssetType.ClimbAnimation },
			},
			{
				nameTranslationKey = "Feature.Avatar.Label.Swim",
				icon = icons.Swim,
				editorSubcategory = AvatarEditorSubcategories.SwimAnimations,
				assetTypes = { Enum.AvatarAssetType.SwimAnimation },
			},
		},
	},
	[Categories.Emotes] = {
		name = "Emotes",
		nameTranslationKey = "Feature.Catalog.Label.Emotes",
		index = dict[Categories.Emotes],
		slots = {},
	},
}

if FFlagAXSpawnEffects then
	table.insert(slotEditorCategories[Categories.Animations].slots, 1, {
		nameTranslationKey = "Feature.Avatar.Label.Spawn",
		icon = icons.SpawnEffects,
		editorSubcategory = AvatarEditorSubcategories.SpawnEffects,

		assetTypes = { (Enum.AvatarAssetType:FromValue(97)) },
	})
end

local inventoryFilterToAvailabilityStatus
if FFlagAXInventoryDurablesExpiredFilter then
	inventoryFilterToAvailabilityStatus = { [InventoryFilters.Expired] = 2 }
end

Constants.Categories = Categories
Constants.SlotEditorCategories = slotEditorCategories
Constants.Icons = icons
Constants.BodyAssetTypes = bodyAssetTypes
Constants.InventoryFilterToAvailabilityStatus = inventoryFilterToAvailabilityStatus
Constants.ActionBarHeight = 64

return Constants