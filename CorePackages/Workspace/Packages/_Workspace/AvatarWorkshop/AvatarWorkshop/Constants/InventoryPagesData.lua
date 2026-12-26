local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local Screens = require(AvatarWorkshop.Navigation.Screens)
local TileShape = require(AvatarWorkshop.Constants.TileShape)

local FocusType = AvatarExperienceModel.Enums.FocusType
local InventoryOutfitType = AvatarExperienceModel.Enums.InventoryOutfitType

return {
	[Screens.Inventory.Avatars] = {
		outfitInventoryTypes = { InventoryOutfitType.Avatar },
		tileShape = "Tall",
		showTitles = true,
	},

	[Screens.Inventory.Body.FullBody] = {
		outfitInventoryTypes = { InventoryOutfitType.Body },
	},

	[Screens.Inventory.Body.Head] = {
		outfitInventoryTypes = { InventoryOutfitType.DynamicHead },
		focusType = FocusType.Head,
	},

	[Screens.Inventory.Body.Hair] = {
		assetTypes = { Enum.AvatarAssetType.HairAccessory },
		focusType = FocusType.Head,
		focusPadding = 1.7,
	},

	[Screens.Inventory.Clothing.Top] = {
		assetTypes = {
			Enum.AvatarAssetType.TShirtAccessory,
			Enum.AvatarAssetType.ShirtAccessory,
			Enum.AvatarAssetType.SweaterAccessory,
		},
		focusType = FocusType.Arms,
	},

	[Screens.Inventory.Clothing.Outterwear] = {
		assetTypes = { Enum.AvatarAssetType.JacketAccessory },
		focusType = FocusType.Arms,
	},

	[Screens.Inventory.Clothing.Bottom] = {
		assetTypes = {
			Enum.AvatarAssetType.PantsAccessory,
			Enum.AvatarAssetType.ShortsAccessory,
			Enum.AvatarAssetType.DressSkirtAccessory,
		},
		focusType = FocusType.Legs,
	},

	[Screens.Inventory.Clothing.Shoes] = {
		outfitInventoryTypes = { InventoryOutfitType.Shoes },
		focusType = FocusType.Legs,
	},

	[Screens.Inventory.Clothing.ClassicShirt] = {
		assetTypes = { Enum.AvatarAssetType.Shirt },
		focusType = FocusType.Arms,
	},

	[Screens.Inventory.Clothing.ClassicPants] = {
		assetTypes = { Enum.AvatarAssetType.Pants },
		focusType = FocusType.Legs,
	},

	[Screens.Inventory.Clothing.ClassicTShirt] = {
		assetTypes = { Enum.AvatarAssetType.TShirt },
		focusType = FocusType.Arms,
	},

	[Screens.Inventory.Accessories.Hat] = {
		assetTypes = { Enum.AvatarAssetType.Hat },
		focusType = FocusType.Head,
		focusPadding = 1.7,
	},

	[Screens.Inventory.Accessories.Face] = {
		assetTypes = { Enum.AvatarAssetType.FaceAccessory },
		focusType = FocusType.Face,
		focusPadding = 1.7,
	},

	[Screens.Inventory.Accessories.Neck] = {
		assetTypes = { Enum.AvatarAssetType.NeckAccessory },
		focusType = FocusType.Neck,
	},

	[Screens.Inventory.Accessories.Back] = {
		assetTypes = { Enum.AvatarAssetType.BackAccessory },
		focusType = FocusType.Arms,
		focusPadding = 1.3,
	},

	[Screens.Inventory.Accessories.Waist] = {
		assetTypes = { Enum.AvatarAssetType.WaistAccessory },
		focusType = FocusType.Waist,
		focusPadding = 1.3,
	},

	[Screens.Inventory.Accessories.Shoulder] = {
		assetTypes = { Enum.AvatarAssetType.ShoulderAccessory },
		focusType = FocusType.Shoulders,
	},

	[Screens.Inventory.Accessories.Front] = {
		assetTypes = { Enum.AvatarAssetType.FrontAccessory },
		focusType = FocusType.Arms,
	},

	[Screens.Inventory.Accessories.Gear] = {
		assetTypes = { Enum.AvatarAssetType.Gear },
		focusType = FocusType.Arms,
	},

	[Screens.Inventory.Animations.FullSet] = {
		outfitInventoryTypes = { InventoryOutfitType.Animations },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Animations.Idle] = {
		assetTypes = { Enum.AvatarAssetType.IdleAnimation },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Animations.Walk] = {
		assetTypes = { Enum.AvatarAssetType.WalkAnimation },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Animations.Run] = {
		assetTypes = { Enum.AvatarAssetType.RunAnimation },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Animations.Jump] = {
		assetTypes = { Enum.AvatarAssetType.JumpAnimation },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Animations.Fall] = {
		assetTypes = { Enum.AvatarAssetType.FallAnimation },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Animations.Climb] = {
		assetTypes = { Enum.AvatarAssetType.ClimbAnimation },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Animations.Swim] = {
		assetTypes = { Enum.AvatarAssetType.SwimAnimation },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Emotes] = {
		assetTypes = { Enum.AvatarAssetType.EmoteAnimation },
		focusPadding = 0.95,
	},

	[Screens.Inventory.Makeup.Looks] = {
		outfitInventoryTypes = {
			InventoryOutfitType.CreatedMakeup,
			InventoryOutfitType.PurchasedMakeup,
		},
		focusType = FocusType.Face,
	},

	[Screens.Inventory.Makeup.Eyes] = {
		assetTypes = { Enum.AvatarAssetType.EyeMakeup },
		focusType = FocusType.Face,
	},

	[Screens.Inventory.Makeup.Lips] = {
		assetTypes = { Enum.AvatarAssetType.LipMakeup },
		focusType = FocusType.Face,
	},

	[Screens.Inventory.Makeup.Face] = {
		assetTypes = { Enum.AvatarAssetType.FaceMakeup },
		focusType = FocusType.Face,
	},

	[Screens.Inventory.Makeup.Eyelashes] = {
		assetTypes = { Enum.AvatarAssetType.EyelashAccessory },
		focusType = FocusType.Face,
	},

	[Screens.Inventory.Makeup.Eyebrows] = {
		assetTypes = { Enum.AvatarAssetType.EyebrowAccessory },
		focusType = FocusType.Face,
	},
}