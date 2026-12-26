local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent

local AvatarScreen = require(AvatarExperienceNavigation.Enums.AvatarScreen)
local UnifiedLoggingSurface = require(AvatarExperienceNavigation.Enums.UnifiedLoggingSurface)
local Cryo = require(parent.Cryo)
local Dash = require(parent.Dash)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXEditorSubcategoryFilters = AvatarExperienceFlags.FFlagAXEditorSubcategoryFilters
local FFlagAXEnableExpiredUserLookCheckout = AvatarExperienceFlags.FFlagAXEnableExpiredUserLookCheckout
local FFlagAXOutfitPageRevamp = AvatarExperienceFlags.FFlagAXOutfitPageRevamp
local FFlagAXAvatarFoldersEnabled = AvatarExperienceFlags.FFlagAXAvatarFoldersEnabled
local FFlagAXBackgroundGenerationAnalytics = AvatarExperienceFlags.FFlagAXBackgroundGenerationAnalytics
local FFlagAXPhotoboothMomentsPage = AvatarExperienceFlags.FFlagAXPhotoboothMomentsPage
local FFlagAXPhotoboothMomentsLogging = AvatarExperienceFlags.FFlagAXPhotoboothMomentsLogging
local FFlagAXEnableInventorySearch = AvatarExperienceFlags.FFlagAXEnableInventorySearch
local FFlagAXInventorySearchUnifiedLogging = AvatarExperienceFlags.FFlagAXInventorySearchUnifiedLogging
local FFlagAXFavoritesSavedLogging = AvatarExperienceFlags.FFlagAXFavoritesSavedLogging

local defineFastFlag = game:DefineFastFlag("AXKeepTryOnsInAvatarEditor", false)
local FFlagAXFixAvatarScreenVR = AvatarExperienceFlags.FFlagAXFixAvatarScreenVR
local FFlagAXGifting = AvatarExperienceFlags.FFlagAXGifting
local FFlagAXMakeupReleaseFTUX = AvatarExperienceFlags.FFlagAXMakeupReleaseFTUX
local FFlagAXCatalogMakeupSupport = AvatarExperienceFlags.FFlagAXCatalogMakeupSupport
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagEditProfileImageV2Enabled = require(parent.SharedFlags).FFlagEditProfileImageV2Enabled

local v = {
	isTransparent = false,
	coversSceneWhenExpanded = false,
	isTryOnOutfitResetPage = false,
	isRefinementPage = false,
	refinementButtonVisible = false,
	VRPanelRoundedCorners = false,
	VRPanelPlacement = "Center",
}

local dict = {
	[AvatarScreen.AccessoryAdjustment] = {
		isRefinementPage = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.AvatarExperienceLandingPage] = { isTryOnOutfitResetPage = true },
	[AvatarScreen.AvatarExperienceRoot] = {},

	[AvatarScreen.AvatarBackground] = { isTransparent = false },
	[AvatarScreen.BackgroundGeneration] = {
		analyticsData = if FFlagAXBackgroundGenerationAnalytics
			then { unifiedLoggingSurface = UnifiedLoggingSurface.BACKGROUND_GENERATION }
			else nil,
	},

	[AvatarScreen.Catalog] = {
		refinementButtonVisible = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CATALOG },
	},
	[AvatarScreen.CatalogContextMenu] = { VRPanelPlacement = "Right" },
	[AvatarScreen.CatalogSearch] = {
		refinementButtonVisible = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.SEARCH_RESULTS },
	},
	[AvatarScreen.CatalogSearchLanding] = {
		refinementButtonVisible = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.SEARCH_LANDING_PAGE },
	},
	[AvatarScreen.ItemDetails] = {
		isTransparent = true,
		coversSceneWhenExpanded = true,
		VRPanelPlacement = "Right",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.ITEM_DETAILS },
	},
	[AvatarScreen.OutfitDetails] = {
		isTransparent = true,
		coversSceneWhenExpanded = true,
		VRPanelPlacement = "Right",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.ITEM_DETAILS },
	},
	[AvatarScreen.ItemOwnershipPage] = {
		isTransparent = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.ITEM_DETAILS },
	},
	[AvatarScreen.CreateOrUpdateOutfitMenu] = { VRPanelPlacement = "Left" },
	[AvatarScreen.LayeredClothingSort] = {
		isRefinementPage = true,
		VRPanelPlacement = "Center",
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.LCSortContextMenu] = { VRPanelPlacement = "Right" },
	[AvatarScreen.AvatarEditor] = {
		isTryOnOutfitResetPage = not defineFastFlag,
		refinementButtonVisible = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.AvatarRefinement] = {
		VRPanelPlacement = "Right",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.ManageOutfitPage] = {
		isTransparent = false,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.ProfilePictureEditorEmotes] = { isTryOnOutfitResetPage = true },
	[AvatarScreen.ResellersPage] = {
		isTransparent = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.ITEM_DETAILS },
	},
	[AvatarScreen.SellItemPage] = {
		isTransparent = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.ITEM_DETAILS },
	},
	[AvatarScreen.SellItemPeekView] = {
		isTransparent = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.ITEM_DETAILS },
	},
	[AvatarScreen.SortAndFilters] = {
		isTransparent = true,
		VRPanelPlacement = "Left",
	},
	[AvatarScreen.TryOnItem] = {
		isTransparent = false,
		VRPanelPlacement = "Right",
		VRPanelRoundedCorners = true,

		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.ITEM_DETAILS },
	},
	[AvatarScreen.UpdateOutfitPage] = {
		isTransparent = true,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
	},
	[AvatarScreen.AdjustAccessoryView] = {
		isTransparent = false,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.HeadRefinement] = {
		isRefinementPage = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.LookDetails] = {
		isTransparent = true,
		coversSceneWhenExpanded = true,
		VRPanelPlacement = "Right",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.ITEM_DETAILS },
	},
	[AvatarScreen.ContextMenu] = { VRPanelPlacement = "Right" },
	[AvatarScreen.MySharedAvatars] = {
		isTryOnOutfitResetPage = true,
		refinementButtonVisible = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.FavoritesSaved] = {
		refinementButtonVisible = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = if FFlagAXFavoritesSavedLogging
			then { unifiedLoggingSurface = UnifiedLoggingSurface.FAVORITES_SAVED_PAGE }
			else nil,
	},

	[AvatarScreen.CommunityAvatarEntryMenu] = { VRPanelPlacement = "Left" },
	[AvatarScreen.SearchLandingFocusedWidgetPage] = {
		refinementButtonVisible = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.SEARCH_LANDING_PAGE },
	},
	[AvatarScreen.BodyShape] = {
		isRefinementPage = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.AvatarSwitcher] = {
		isTransparent = false,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
	[AvatarScreen.EditEmotes] = {
		isTransparent = false,
		isTryOnOutfitResetPage = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	},
}

if FFlagAXOutfitPageRevamp then
	dict[AvatarScreen.AddOutfitDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.DuplicateOutfitDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
	}
	dict[AvatarScreen.DuplicateOutfitNameDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
	}
	dict[AvatarScreen.RenameOutfitDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Right",
	}
	dict[AvatarScreen.DeleteOutfitDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Right",
	}
	dict[AvatarScreen.BulkDeleteOutfitDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
	}
	dict[AvatarScreen.ManageOutfitsPage] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
end

if FFlagAXAvatarFoldersEnabled then
	dict[AvatarScreen.CreateFolderDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.RenameFolderDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.DuplicateFolderNameDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.FolderNameNotAllowedDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.FolderLimitReachedDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.FolderErrorDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.DeleteFolderPrompt] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.SelectFolderMenu] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.RemoveFromFolderDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
	dict[AvatarScreen.FolderItemsErrorDialog] = {
		isTransparent = false,
		VRPanelPlacement = "Left",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
end

if FFlagAXFixAvatarScreenVR then
	if FFlagAXCatalogMakeupSupport then
		dict[AvatarScreen.MakeupMax6LayersPrompt] = {
			isTransparent = false,
			VRPanelPlacement = "Left",
			VRPanelRoundedCorners = true,
		}
	end

	if FFlagAXMakeupReleaseFTUX then
		dict[AvatarScreen.MakeupReleaseFtuxPrompt] = {
			isTransparent = false,
			VRPanelPlacement = "Left",
			VRPanelRoundedCorners = true,
		}
	end
end

if FFlagAXEditorSubcategoryFilters then
	dict[AvatarScreen.SubcategoryFiltersDropdown] = {
		isTransparent = true,
		VRPanelPlacement = "Left",
	}
end

dict[AvatarScreen.Checkout] = {
	isTransparent = true,
	coversSceneWhenExpanded = true,
	VRPanelPlacement = "Right",
	VRPanelRoundedCorners = true,
	analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CATALOG },
}

if FFlagAXEnableProfileTab then
	dict[AvatarScreen.Profile] = {
		refinementButtonVisible = true,
		isTryOnOutfitResetPage = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
	}
end

if FFlagAXEnableExpiredUserLookCheckout then
	dict[AvatarScreen.ExpiredUserLookActionBar] = {
		isTransparent = true,
		VRPanelPlacement = "Right",
		VRPanelRoundedCorners = true,
	}
	dict[AvatarScreen.ExpiredUserLookCheckout] = {
		isTransparent = true,
		coversSceneWhenExpanded = true,
		VRPanelPlacement = "Right",
		VRPanelRoundedCorners = true,
		analyticsData = { unifiedLoggingSurface = UnifiedLoggingSurface.CUSTOMIZE },
	}
end

if FFlagAXGifting then
	dict[AvatarScreen.SendGiftRecipientPicker] = {
		isTransparent = true,
		VRPanelPlacement = "Left",
	}
	dict[AvatarScreen.SendGiftReview] = {
		isTransparent = true,
		VRPanelPlacement = "Left",
	}
end

if FFlagEditProfileImageV2Enabled then
	dict[AvatarScreen.EditProfileImage] = { isTryOnOutfitResetPage = true }
	dict[AvatarScreen.AppCatalogContextMenuHost] = { isTransparent = true }
end

if FFlagAXPhotoboothMomentsPage then
	dict[AvatarScreen.PhotoboothMomentsPage] = {
		isTryOnOutfitResetPage = true,
		analyticsData = if FFlagAXPhotoboothMomentsLogging
			then { unifiedLoggingSurface = UnifiedLoggingSurface.PHOTOBOOTH_MOMENTS }
			else nil,
	}
end

if FFlagAXEnableInventorySearch then
	dict[AvatarScreen.InventorySearchLanding] = {
		refinementButtonVisible = true,
		VRPanelPlacement = "None",
		VRPanelRoundedCorners = true,
		analyticsData = if FFlagAXInventorySearchUnifiedLogging
			then { unifiedLoggingSurface = UnifiedLoggingSurface.INVENTORY_SEARCH_LANDING_PAGE }
			else nil,
	}
end

local AvatarScreenProperties = {}

for _, key in AvatarScreen do
	AvatarScreenProperties[key] = Cryo.Dictionary.join(v, dict[key] or {})
end

return AvatarScreenProperties