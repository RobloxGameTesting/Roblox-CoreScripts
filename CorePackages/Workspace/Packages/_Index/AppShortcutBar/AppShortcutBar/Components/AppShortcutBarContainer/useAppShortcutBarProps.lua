local UserInputService = game:GetService("UserInputService")

local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local FocusNavigationEventNameEnum = require(parent.FocusNavigationUtils).FocusNavigationEventNameEnum
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local AppShortcutBar2 = require(AppShortcutBar.Components.AppShortcutBar)
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext
local Responsive = require(parent.Responsive)

local useHeldProgressByEvent = require(AppShortcutBar.Hooks.AppShortcutBarContext).useHeldProgressByEvent
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLastInputMethod = require(parent.FocusNavigationUtils).useLastInputMethod
local useDesignTokens = require(parent.Style).useDesignTokens
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useSignalState = require(parent.SignalsReact).useSignalState
local useIsTvRemoteDevice = require(parent.RoactUtils).Hooks.useIsTvRemoteDevice
local useIsRealGamepadConnected = require(parent.RoactUtils).Hooks.useIsRealGamepadConnected
local useExternalEvent = require(parent.RoactUtils).Hooks.useExternalEvent
local Display = require(parent.Display)

local defineFastFlag = game:DefineFastFlag("NoShortcutBarWithTvRemote", false)
local FFlagStickyShortcutBarTvRemoteWithGamepad = require(AppShortcutBar.Flags).FFlagStickyShortcutBarTvRemoteWithGamepad
local FFlagShortcutBarPlatformGamepadIcons = require(AppShortcutBar.Flags).FFlagShortcutBarPlatformGamepadIcons

local SharedFlags = require(parent.SharedFlags)

local FFlagAXMigrateEquipSlotsInputBindingsToRoactGamepad = SharedFlags.FFlagAXMigrateEquipSlotsInputBindingsToRoactGamepad
local FFlagAXMigrateEmoteMenuFromRoactGamepad = SharedFlags.FFlagAXMigrateEmoteMenuFromRoactGamepad

local FFlagAXMigrateAdjustAccessoryViewToFocusNavigation = SharedFlags.FFlagAXMigrateAdjustAccessoryViewToFocusNavigation

local FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation = SharedFlags.FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation
local FFlagLuaAppResponsiveEnginePreferredInput = SharedFlags.FFlagLuaAppResponsiveEnginePreferredInput
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagEnableStickyShortcutBarOnAllPlatforms = SharedFlags.FFlagEnableStickyShortcutBarOnAllPlatforms
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane

local dict = {
	[Enum.KeyCode.Thumbstick1] = {
		vertical = "rbxasset://textures/ui/Controls/DesignSystem/Thumbstick1Vertical.png",
		horizontal = "rbxasset://textures/ui/Controls/DesignSystem/Thumbstick1Horizontal.png",
	},
	[Enum.KeyCode.Thumbstick2] = {
		vertical = "rbxasset://textures/ui/Controls/DesignSystem/Thumbstick2Vertical.png",
		horizontal = "rbxasset://textures/ui/Controls/DesignSystem/Thumbstick2Horizontal.png",
	},
}

local list = {
	Enum.KeyCode.ButtonA,
	Enum.KeyCode.ButtonX,
	Enum.KeyCode.ButtonY,
	Enum.KeyCode.ButtonL3,
	Enum.KeyCode.ButtonR3,
	Enum.KeyCode.Thumbstick1,
	Enum.KeyCode.Thumbstick2,
	Enum.KeyCode.ButtonStart,

	Enum.KeyCode.Slash,
	Enum.KeyCode.Escape,
	Enum.KeyCode.LeftBracket,
	Enum.KeyCode.PageUp,
	Enum.KeyCode.RightBracket,
	Enum.KeyCode.PageDown,
}

local list2 = {
	FocusNavigationEventNameEnum.HoldToAcceptTrustedFriendRequest,
	FocusNavigationEventNameEnum.HoldToAcceptFriendRequest,
	FocusNavigationEventNameEnum.HoldToAddFriend,
	FocusNavigationEventNameEnum.HoldToJoinEvent,
	FocusNavigationEventNameEnum.HoldToUnfollowEvent,
	FocusNavigationEventNameEnum.HoldToNotifyMe,
	FocusNavigationEventNameEnum.HoldToPlay,
	FocusNavigationEventNameEnum.HoldToJoinFriend,
	FocusNavigationEventNameEnum.Play,
	FocusNavigationEventNameEnum.Search,
	FocusNavigationEventNameEnum.SeeAll,
	FocusNavigationEventNameEnum.DisplayStatsAndInfo,
	FocusNavigationEventNameEnum.AcceptFriendRequest,
	FocusNavigationEventNameEnum.AddFriend,
	FocusNavigationEventNameEnum.IgnoreTrustedFriendRequest,
	FocusNavigationEventNameEnum.IgnoreFriendRequest,
	FocusNavigationEventNameEnum.ViewProfile,
	FocusNavigationEventNameEnum.OpenQuickMenu,
	FocusNavigationEventNameEnum.NavigateBack,
	FocusNavigationEventNameEnum.ScrollUp,
	FocusNavigationEventNameEnum.ScrollDown,
}

table.insert(list2, FocusNavigationEventNameEnum.Confirm)
table.insert(list2, FocusNavigationEventNameEnum.SelectItem)
table.insert(list2, FocusNavigationEventNameEnum.OpenItemDetailsPage)
table.insert(list2, FocusNavigationEventNameEnum.ToggleTryOnManager)

if FFlagEnableSplitPane then
	table.insert(list2, FocusNavigationEventNameEnum.CollapseAvatar)
	table.insert(list2, FocusNavigationEventNameEnum.ExpandAvatar)
end

local set = {
	[Enum.KeyCode.ButtonA] = true,
	[Enum.KeyCode.ButtonB] = true,
	[Enum.KeyCode.ButtonX] = true,
	[Enum.KeyCode.ButtonY] = true,
	[Enum.KeyCode.ButtonL1] = true,
	[Enum.KeyCode.ButtonL2] = true,
	[Enum.KeyCode.ButtonL3] = true,
	[Enum.KeyCode.ButtonR1] = true,
	[Enum.KeyCode.ButtonR2] = true,
	[Enum.KeyCode.ButtonR3] = true,
	[Enum.KeyCode.ButtonSelect] = true,
	[Enum.KeyCode.ButtonStart] = true,
	[Enum.KeyCode.DPadDown] = true,
	[Enum.KeyCode.DPadLeft] = true,
	[Enum.KeyCode.DPadRight] = true,
	[Enum.KeyCode.DPadUp] = true,
	[Enum.KeyCode.Thumbstick1] = true,
	[Enum.KeyCode.Thumbstick2] = true,
}

local set2 = {
	[Enum.KeyCode.ButtonB] = true,
	[Enum.KeyCode.ButtonL1] = true,
	[Enum.KeyCode.ButtonR1] = true,
}

local icons = {
	[Enum.KeyCode.ButtonA] = "rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png",
	[Enum.KeyCode.ButtonB] = "rbxasset://textures/ui/Controls/DesignSystem/ButtonB.png",
	[Enum.KeyCode.ButtonY] = "rbxasset://textures/ui/Controls/DesignSystem/ButtonY.png",
	[Enum.KeyCode.ButtonX] = "rbxasset://textures/ui/Controls/DesignSystem/ButtonX.png",
	[Enum.KeyCode.ButtonL3] = "rbxasset://textures/ui/Controls/DesignSystem/ButtonL3.png",
	[Enum.KeyCode.ButtonR3] = "rbxasset://textures/ui/Controls/DesignSystem/ButtonR3.png",
	[Enum.KeyCode.Thumbstick1] = "rbxasset://textures/ui/Controls/DesignSystem/Thumbstick1Directional.png",
	[Enum.KeyCode.Thumbstick2] = "rbxasset://textures/ui/Controls/DesignSystem/Thumbstick2Directional.png",
	[Enum.KeyCode.ButtonStart] = "rbxasset://textures/ui/Controls/DesignSystem/ButtonStart.png",
}

local byButtonA = {
	[Enum.KeyCode.ButtonA] = UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonA),
}

local dict2 = {
	[Enum.KeyCode.ButtonY] = {
		[FocusNavigationEventNameEnum.Search] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.DisplayStatsAndInfo] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.OpenLayeredClothingSortResetPrompt] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.OpenLayeredMakeupSortResetPrompt] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.SortAndFiltersReset] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.WearAfterPurchase] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.FormPeekViewReset] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.AdjustAccessoryViewReset] =
			if FFlagAXMigrateAdjustAccessoryViewToFocusNavigation then icons[Enum.KeyCode.ButtonY] else nil,

		[FocusNavigationEventNameEnum.ManageOutfitsRename] =
			if FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation then icons[Enum.KeyCode.ButtonY] else nil,

		[FocusNavigationEventNameEnum.OpenItemDetailsPeekView] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.CloseItemDetailsPeekView] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.ToggleTryOn] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.ToggleTryOnManager] = icons[Enum.KeyCode.ButtonY],
		[FocusNavigationEventNameEnum.RemoveClothingTile] = icons[Enum.KeyCode.ButtonY],
	},
	[Enum.KeyCode.ButtonX] = {
		[FocusNavigationEventNameEnum.Play] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.SeeAll] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.AcceptFriendRequest] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.AddFriend] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.OpenBuyCatalogItemPrompt] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.OpenItemDetailsPage] =
			if FFlagAXMigrateEmoteMenuFromRoactGamepad then icons[Enum.KeyCode.ButtonX] else nil,

		[FocusNavigationEventNameEnum.SortAndFiltersApply] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.SaveAsCharacter] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.FormPeekViewApply] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.ManageOutfitsDelete] =
			if FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation then icons[Enum.KeyCode.ButtonX] else nil,

		[FocusNavigationEventNameEnum.OpenItemDetailsPrompt] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.UpdateOutfit] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.IgnoreTrustedFriendRequest] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.IgnoreFriendRequest] = icons[Enum.KeyCode.ButtonX],
		[FocusNavigationEventNameEnum.ViewProfile] = icons[Enum.KeyCode.ButtonX],
	},
	[Enum.KeyCode.ButtonA] = {
		[FocusNavigationEventNameEnum.PlayVideo] =
			if FFlagLuaAppMediaGalleryGamepadSupport then icons[Enum.KeyCode.ButtonA] else nil,

		[FocusNavigationEventNameEnum.PauseVideo] =
			if FFlagLuaAppMediaGalleryGamepadSupport then icons[Enum.KeyCode.ButtonA] else nil,

		[FocusNavigationEventNameEnum.HoldToAcceptTrustedFriendRequest] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToAcceptFriendRequest] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToAddFriend] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToJoinEvent] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToUnfollowEvent] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToNotifyMe] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToPlay] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToJoinFriend] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.SelectItem] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.SlotEmote] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.UnslotEmote] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.EquipSlotsSelectSlot] =
			if FFlagAXMigrateEquipSlotsInputBindingsToRoactGamepad then icons[Enum.KeyCode.ButtonA] else nil,

		[FocusNavigationEventNameEnum.Confirm] = icons[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.SelectOutfit] =
			if FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation then icons[Enum.KeyCode.ButtonA] else nil,

		[FocusNavigationEventNameEnum.UnselectOutfit] =
			if FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation then icons[Enum.KeyCode.ButtonA] else nil,

		[FocusNavigationEventNameEnum.SelectClothingTile] = icons[Enum.KeyCode.ButtonA],
	},
	[Enum.KeyCode.ButtonB] = {
		[FocusNavigationEventNameEnum.CancelAndReset] = icons[Enum.KeyCode.ButtonB],
	},
	[Enum.KeyCode.ButtonR3] = {
		[FocusNavigationEventNameEnum.ExitAvatarFullView] = icons[Enum.KeyCode.ButtonR3],
		[FocusNavigationEventNameEnum.Fullscreen] = icons[Enum.KeyCode.ButtonR3],
		[FocusNavigationEventNameEnum.ExitFullscreen] = icons[Enum.KeyCode.ButtonR3],
		[FocusNavigationEventNameEnum.CollapseAvatar] =
			if FFlagEnableSplitPane then icons[Enum.KeyCode.ButtonR3] else nil,

		[FocusNavigationEventNameEnum.ExpandAvatar] = if FFlagEnableSplitPane then icons[Enum.KeyCode.ButtonR3] else nil,
	},

	[Enum.KeyCode.ButtonL3] = {
		[FocusNavigationEventNameEnum.OpenCatalogContextMenu] = icons[Enum.KeyCode.ButtonL3],
		[FocusNavigationEventNameEnum.OpenItemDetailsPage] = icons[Enum.KeyCode.ButtonL3],
		[FocusNavigationEventNameEnum.ManageOutfitsToggleMultiSelect] =
			if FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation then icons[Enum.KeyCode.ButtonL3] else nil,

		[FocusNavigationEventNameEnum.ManageOutfitsCancelMultiSelect] =
			if FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation then icons[Enum.KeyCode.ButtonL3] else nil,

		[FocusNavigationEventNameEnum.OpenEditorDetailsPage] = icons[Enum.KeyCode.ButtonL3],
		[FocusNavigationEventNameEnum.Mute] = icons[Enum.KeyCode.ButtonL3],
		[FocusNavigationEventNameEnum.Unmute] = icons[Enum.KeyCode.ButtonL3],
	},
	[Enum.KeyCode.ButtonStart] = {
		[FocusNavigationEventNameEnum.OpenQuickMenu] = icons[Enum.KeyCode.ButtonStart],
	},
	[Enum.KeyCode.Thumbstick1] = {
		[FocusNavigationEventNameEnum.PanAvatar] = icons[Enum.KeyCode.Thumbstick1],
		[FocusNavigationEventNameEnum.MoveClothingTile] = icons[Enum.KeyCode.Thumbstick1],
	},
	[Enum.KeyCode.Thumbstick2] = {
		[FocusNavigationEventNameEnum.RotateAndZoomAvatar] = icons[Enum.KeyCode.Thumbstick2],
	},
}

local dict3 = {
	[Enum.KeyCode.ButtonA] = {
		[FocusNavigationEventNameEnum.HoldToAcceptTrustedFriendRequest] = byButtonA[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToAcceptFriendRequest] = byButtonA[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToAddFriend] = byButtonA[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToJoinEvent] = byButtonA[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToUnfollowEvent] = byButtonA[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToNotifyMe] = byButtonA[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToPlay] = byButtonA[Enum.KeyCode.ButtonA],
		[FocusNavigationEventNameEnum.HoldToJoinFriend] = byButtonA[Enum.KeyCode.ButtonA],
	},
}

local dict4 = {
	[FocusNavigationEventNameEnum.Fullscreen] = "Feature.ExperienceDetails.Action.FullScreen",
	[FocusNavigationEventNameEnum.ExitFullscreen] = "Feature.ExperienceDetails.Action.ExitFullScreen",
	[FocusNavigationEventNameEnum.Mute] = "Feature.ExperienceDetails.Action.Mute",
	[FocusNavigationEventNameEnum.Unmute] = "Feature.ExperienceDetails.Action.Unmute",
	[FocusNavigationEventNameEnum.PlayVideo] = FFlagLuaAppMediaGalleryGamepadSupport
		and "Feature.GameDetails.Action.PlayVideo"
		or nil,

	[FocusNavigationEventNameEnum.PauseVideo] = FFlagLuaAppMediaGalleryGamepadSupport
		and "Feature.GameDetails.Action.PauseVideo"
		or nil,

	[FocusNavigationEventNameEnum.Search] = "CommonUI.Features.Label.ControllerBar.Search",
	[FocusNavigationEventNameEnum.SeeAll] = "Feature.Home.ActionSeeAll",
	[FocusNavigationEventNameEnum.Play] = "Common.VisitGame.Label.Play",
	[FocusNavigationEventNameEnum.DisplayStatsAndInfo] = "Feature.GameDetails.Label.LearnMore",
	[FocusNavigationEventNameEnum.HoldToPlay] = "CommonUI.Features.Label.ControllerBar.ToPlaySuffix",
	[FocusNavigationEventNameEnum.HoldToJoinFriend] = "Feature.Profile.Action.JoinGame",

	[FocusNavigationEventNameEnum.IgnoreTrustedFriendRequest] = "Feature.AddFriends.Action.IgnoreTrustedFriendRequest",
	[FocusNavigationEventNameEnum.IgnoreFriendRequest] = "Feature.AddFriends.Action.IgnoreFriendRequest",
	[FocusNavigationEventNameEnum.AcceptFriendRequest] = "CommonUI.Features.Label.AcceptFriend",
	[FocusNavigationEventNameEnum.AddFriend] = "CommonUI.Features.Label.AddFriend",
	[FocusNavigationEventNameEnum.HoldToAddFriend] = "CommonUI.Features.Label.AddFriend",
	[FocusNavigationEventNameEnum.HoldToAcceptFriendRequest] = "CommonUI.Features.Label.AcceptFriend",
	[FocusNavigationEventNameEnum.HoldToAcceptTrustedFriendRequest] = "Feature.Friends.TrustedFriend.AcceptTrustedRequest",
	[FocusNavigationEventNameEnum.HoldToJoinEvent] = "Feature.VirtualEvents.JoinEvent",
	[FocusNavigationEventNameEnum.HoldToUnfollowEvent] = "Feature.VirtualEvents.UnfollowEvent",
	[FocusNavigationEventNameEnum.HoldToNotifyMe] = "Feature.VirtualEvents.NotifyMe",
	[FocusNavigationEventNameEnum.OpenQuickMenu] = "Feature.Catalog.Heading.QuickMenu",
	[FocusNavigationEventNameEnum.ScrollUp] = "Feature.Accessibility.Action.ScrollUp",
	[FocusNavigationEventNameEnum.ScrollDown] = "Feature.Accessibility.Action.ScrollDown",
	[FocusNavigationEventNameEnum.NavigateBack] = "CommonUI.Controls.Action.Back",
	[FocusNavigationEventNameEnum.OpenBuyCatalogItemPrompt] = "Feature.Catalog.Action.Buy",
	[FocusNavigationEventNameEnum.OpenCatalogContextMenu] = "Feature.Catalog.Action.ItemOptions",
	[FocusNavigationEventNameEnum.OpenItemDetailsPage] = "Feature.Catalog.Action.OpenDetails",
	[FocusNavigationEventNameEnum.SelectItem] = "Feature.Avatar.Action.Select",
	[FocusNavigationEventNameEnum.EquipSlotsSelectSlot] = FFlagAXMigrateEquipSlotsInputBindingsToRoactGamepad
		and "Feature.Avatar.Action.SelectSlot"
		or nil,

	[FocusNavigationEventNameEnum.SlotEmote] = "Feature.Avatar.Action.SlotEmote",
	[FocusNavigationEventNameEnum.UnslotEmote] = "Feature.Avatar.Action.UnslotEmote",
	[FocusNavigationEventNameEnum.OpenEditorDetailsPage] = "Feature.Catalog.Action.OpenDetails",
	[FocusNavigationEventNameEnum.PanAvatar] = "Feature.Avatar.Action.Pan",
	[FocusNavigationEventNameEnum.RotateAndZoomAvatar] = "Feature.Avatar.Action.Rotate",
	[FocusNavigationEventNameEnum.ExitAvatarFullView] = "Feature.Avatar.Action.DefaultView",
	[FocusNavigationEventNameEnum.OpenLayeredClothingSortResetPrompt] = "CommonUI.Messages.Action.Reset",
	[FocusNavigationEventNameEnum.OpenLayeredMakeupSortResetPrompt] = "CommonUI.Messages.Action.Reset",
	[FocusNavigationEventNameEnum.SortAndFiltersApply] = "CommonUI.Messages.Action.Apply",
	[FocusNavigationEventNameEnum.SortAndFiltersReset] = "CommonUI.Messages.Action.Reset",
	[FocusNavigationEventNameEnum.SaveAsCharacter] = "Feature.Avatar.Heading.SaveCostume",
	[FocusNavigationEventNameEnum.WearAfterPurchase] = "Feature.Avatar.Heading.WearConfirmation",
	[FocusNavigationEventNameEnum.Confirm] = "CommonUI.Controls.Action.Confirm",
	[FocusNavigationEventNameEnum.FormPeekViewApply] = "CommonUI.Messages.Action.Apply",
	[FocusNavigationEventNameEnum.FormPeekViewReset] = "CommonUI.Messages.Action.Reset",
	[FocusNavigationEventNameEnum.AdjustAccessoryViewReset] = FFlagAXMigrateAdjustAccessoryViewToFocusNavigation
		and "CommonUI.Messages.Action.Reset"
		or nil,

	[FocusNavigationEventNameEnum.ManageOutfitsToggleMultiSelect] = FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation
		and "Feature.Avatar.Action.SelectMultipleItems"
		or nil,

	[FocusNavigationEventNameEnum.ManageOutfitsCancelMultiSelect] = FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation
		and "Feature.Avatar.Action.CancelSelection"
		or nil,

	[FocusNavigationEventNameEnum.ManageOutfitsDelete] = FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation
		and "Feature.Avatar.Action.Delete"
		or nil,

	[FocusNavigationEventNameEnum.ManageOutfitsRename] = FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation
		and "Feature.Avatar.Action.Rename"
		or nil,

	[FocusNavigationEventNameEnum.SelectOutfit] = FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation
		and "Feature.Avatar.Action.Select"
		or nil,

	[FocusNavigationEventNameEnum.UnselectOutfit] = FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation
		and "Feature.Avatar.Action.Unselect"
		or nil,

	[FocusNavigationEventNameEnum.OpenItemDetailsPeekView] = "Feature.Catalog.Action.OpenDetails",
	[FocusNavigationEventNameEnum.CloseItemDetailsPeekView] = "Feature.Catalog.Action.CloseDetails",
	[FocusNavigationEventNameEnum.OpenItemDetailsPrompt] = "Feature.Catalog.Action.Buy",
	[FocusNavigationEventNameEnum.ToggleTryOn] = "Feature.Catalog.Label.TryOns",
	[FocusNavigationEventNameEnum.UpdateOutfit] = "Feature.Avatar.Action.Update",
	[FocusNavigationEventNameEnum.ToggleTryOnManager] = "Feature.Catalog.Label.TryOns",
	[FocusNavigationEventNameEnum.SelectClothingTile] = "Feature.Avatar.Action.Select",
	[FocusNavigationEventNameEnum.MoveClothingTile] = "Feature.Avatar.Title.Move",
	[FocusNavigationEventNameEnum.RemoveClothingTile] = "Feature.Catalog.Action.Remove",
	[FocusNavigationEventNameEnum.CancelAndReset] = "Feature.Catalog.Action.Cancel",
	[FocusNavigationEventNameEnum.ViewProfile] = "Feature.Profile.Action.ViewProfile",
	[FocusNavigationEventNameEnum.CollapseAvatar] = FFlagEnableSplitPane and "Feature.SplitPane.Label.CollapseAvatar"
		or nil,

	[FocusNavigationEventNameEnum.ExpandAvatar] = FFlagEnableSplitPane and "Feature.SplitPane.Label.ExpandAvatar" or nil,
}

local byActiveEvent = {
	[FocusNavigationEventNameEnum.HoldToPlay] = "Common.VisitGame.Label.Play",
	[FocusNavigationEventNameEnum.HoldToJoinFriend] = "Feature.Profile.Action.JoinGame",
}

local dict5 = {
	[FocusNavigationEventNameEnum.HoldToPlay] = "CommonUI.Features.Label.ControllerBar.HoldPrefix",
}

local set3 = {
	[FocusNavigationEventNameEnum.HoldToAcceptTrustedFriendRequest] = true,
	[FocusNavigationEventNameEnum.HoldToAcceptFriendRequest] = true,
	[FocusNavigationEventNameEnum.HoldToAddFriend] = true,
	[FocusNavigationEventNameEnum.HoldToJoinEvent] = true,
	[FocusNavigationEventNameEnum.HoldToUnfollowEvent] = true,
	[FocusNavigationEventNameEnum.HoldToNotifyMe] = true,
	[FocusNavigationEventNameEnum.HoldToPlay] = true,
	[FocusNavigationEventNameEnum.HoldToJoinFriend] = true,
}

local function applyPlatformGamepadIcon(state, key, icons) -- 3 equivalent calls inferred from this helper
	local icon = icons[key]
	if icon then
		state.icon = icon
		state.isPlatformIcon = true
	end
end

local function getLegacyInputBindings(key, p, localizationRoact, platformGamepadImages)
	if p.axes then
		local vertical = p.axes.vertical
		local horizontal = p.axes.horizontal
		local entry = dict[key]

		local list = {}
		if vertical then
			local v = {
				icon = entry.vertical,
				text = localizationRoact:Format(vertical.key),
			}
			table.insert(list, v)
		end
		if horizontal then
			local v = {
				icon = entry.horizontal,
				text = localizationRoact:Format(horizontal.key),
			}
			table.insert(list, v)
		end
		return list
	elseif p.key then
		local state = {
			icon = icons[key],
			text = localizationRoact:Format(p.key),
		}
		if FFlagShortcutBarPlatformGamepadIcons and platformGamepadImages then
			applyPlatformGamepadIcon(state, key, platformGamepadImages) -- inferred equivalent call
		end
		return { state }
	end

	return {}
end

local function selectRoactGamepadBindings(p)
	return if p.GamepadBottomBar then p.GamepadBottomBar.boundInputs else nil
end

local function getPlatformGamepadImages()
	local imagesByKeyCode = {}

	for keyCode in icons do
		if keyCode == Enum.KeyCode.Thumbstick1 or keyCode == Enum.KeyCode.Thumbstick2 then
			continue
		end

		local image = UserInputService:GetImageForKeyCode(keyCode)
		if image ~= "" then
			imagesByKeyCode[keyCode] = image
		end
	end
	return imagesByKeyCode
end

local function usePlatformGamepadImages()
	local state, setState = React.useState(getPlatformGamepadImages)

	local callback = React.useCallback(function()
		setState(getPlatformGamepadImages())
	end, {})

	useExternalEvent(UserInputService.GamepadConnected, callback)
	useExternalEvent(UserInputService.GamepadDisconnected, callback)

	return state
end

local function getGamepadItems(
	activeEventMap,
	heldProgressByEvent,
	localizationRoact,
	dict,
	appPolicy,
	platformGamepadImages
)
	local gamepadItems = {}
	for _, item in list do
		if not set[item] or dict and set2[item] then
			continue
		end

		if dict then
			if set2[item] then
				continue
			end
			local entry = dict[item]
			if entry then
				local legacyInputBindings = getLegacyInputBindings(
					item,
					entry,
					localizationRoact,
					platformGamepadImages
				)
				for _, legacyInputBinding in legacyInputBindings do
					table.insert(gamepadItems, legacyInputBinding)
				end
			end
		end

		local activeEvent = activeEventMap[item]
		if activeEvent then
			local entry = dict2[item]
			local v = if appPolicy then dict3[item] else nil
			local v2 = if appPolicy and entry then entry[activeEvent] else nil

			local v3 = if appPolicy and v then v[activeEvent] else nil

			local icon = if appPolicy then v3 or v2 elseif entry then entry[activeEvent] else nil

			local v4 = if appPolicy then byActiveEvent[activeEvent] else nil

			local entry2 = dict4[activeEvent]

			local v5 = if appPolicy then v4 or entry2 else dict4[activeEvent]
			local text = if v5 then localizationRoact:Format(v5) else nil
			local entry3 = dict5[activeEvent]
			local formatted = if entry3 then localizationRoact:Format(entry3) else nil
			local progress = heldProgressByEvent[activeEvent]
			local hasProgress = set3[activeEvent]
			if icon and text then
				local gamepadItem = {
					icon = icon,
					text = text,
					actionText = if appPolicy then nil else formatted,
					progress = progress,
					hasProgress = hasProgress,
					inputKeyCode = if appPolicy then item else nil,
					eventName = if appPolicy then activeEvent else nil,
				}
				if FFlagShortcutBarPlatformGamepadIcons and platformGamepadImages then
					applyPlatformGamepadIcon(gamepadItem, item, platformGamepadImages) -- inferred equivalent call
				end
				table.insert(gamepadItems, gamepadItem)
			end
		end
	end

	if appPolicy then
		local eventName = activeEventMap[Enum.KeyCode.ButtonB]
		if eventName == FocusNavigationEventNameEnum.NavigateBack then
			local gamepadItem = {
				icon = icons[Enum.KeyCode.ButtonB],
				text = localizationRoact:Format(dict4[eventName]),
				inputKeyCode = Enum.KeyCode.ButtonB,
				eventName = eventName,
			}
			if FFlagShortcutBarPlatformGamepadIcons and platformGamepadImages then
				applyPlatformGamepadIcon(gamepadItem, Enum.KeyCode.ButtonB, platformGamepadImages) -- inferred equivalent call
			end
			table.insert(gamepadItems, gamepadItem)
		end
	end

	return gamepadItems
end

local function getKeyboardItems(activeEventMap, heldProgressByEvent, localizationRoact, appPolicy)
	local keyboardItems = {}
	local icons = {}

	for k, activeEvent in activeEventMap do
		if set[k] then
			continue
		end

		if typeof(icons[activeEvent]) == "table" then
			table.insert(icons[activeEvent], k)
		else
			icons[activeEvent] = { k }
		end
	end

	for _, item in list2 do
		local icon = icons[item]
		if icon then
			local entry = dict4[item]
			local text = if entry then localizationRoact:Format(entry) else nil
			local entry2 = dict5[item]
			local formatted = if entry2 then localizationRoact:Format(entry2) else nil
			local progress = heldProgressByEvent[item]
			local hasProgress = set3[item]
			if text then
				table.insert(keyboardItems, {
					icon = icon,
					text = text,
					actionText = if appPolicy then nil else formatted,
					progress = progress,
					hasProgress = hasProgress,
					inputKeyCode = if appPolicy then icon[1] else nil,
					eventName = if appPolicy then item else nil,
				})
			end
		end
	end

	return keyboardItems
end

local function useShortcutBarFrameProps()
	local designTokens = useDesignTokens()

	local signalState = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)

	return {
		Position = UDim2.new(
			0.5,
			0,
			1,
			if designTokens then -designTokens.Size.Size_200 + signalState.bottom else 0
		),
		AnchorPoint = Vector2.new(0.5, 1),
	}
end

local function useShortcutBarItems()
	local activeEventMap = ReactFocusNavigation.useActiveEventMap()
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local heldProgressByEvent = useHeldProgressByEvent()
	local lastInputMethod = useLastInputMethod()
	local preferredInput = if FFlagLuaAppResponsiveEnginePreferredInput then Responsive.usePreferredInput() else nil
	local isTvRemoteDevice = if defineFastFlag then useIsTvRemoteDevice() else nil

	local isRealGamepadConnected
	if FFlagStickyShortcutBarTvRemoteWithGamepad then
		isRealGamepadConnected = useIsRealGamepadConnected()
	else
		isRealGamepadConnected = false
	end

	local platformGamepadImages = if FFlagShortcutBarPlatformGamepadIcons then usePlatformGamepadImages() else nil

	local result = useSelector(selectRoactGamepadBindings)

	local appPolicy = useAppPolicy(function(p)
		return p.getStickyShortcutBarEnabled()
	end) or FFlagEnableStickyShortcutBarOnAllPlatforms

	if FFlagShortcutBarPlatformGamepadIcons and not appPolicy then
		platformGamepadImages = nil
	end

	local v
	if FFlagLuaAppResponsiveEnginePreferredInput then
		v = preferredInput == Responsive.Input.Directional
	else
		v = lastInputMethod == "Gamepad"
	end

	if v then
		return if isTvRemoteDevice and not isRealGamepadConnected
			then {}
			else getGamepadItems(
				activeEventMap,
				heldProgressByEvent,
				localizationRoact,
				result,
				appPolicy,
				platformGamepadImages
			)
	end
	return getKeyboardItems(activeEventMap, heldProgressByEvent, localizationRoact, appPolicy)
end

function useAppShortcutBarProps()
	local shortcutBarFrameProps = useShortcutBarFrameProps()
	local items = useShortcutBarItems()

	return Cryo.Dictionary.union(shortcutBarFrameProps, { items = items })
end

return useAppShortcutBarProps