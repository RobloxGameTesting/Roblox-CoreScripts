local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local UserLib = require(parent.UserLib)
local Navigation = require(parent.Navigation)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local Localization = require(parent.Localization)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local Foundation = require(parent.Foundation)

local selectColorAdjustmentButtonColor = AvatarExperienceCommon.State.Selectors.selectColorAdjustmentButtonColor
local selectHasDynamicHead = AvatarExperienceCommon.State.Selectors.selectHasDynamicHead
local SlotBasedEditorAnalytics = AvatarExperienceAnalytics.Surfaces.SlotBasedEditorAnalytics

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useNavigation = Navigation.useNavigation
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local useSemanticTokens = require(AvatarExperienceControlBar.Hooks.useSemanticTokens)
local useLocalization = Localization.Hooks.useLocalization

local useUndoRedoBarViewModel = require(script.Parent.UndoRedoBar.useUndoRedoBarViewModel)

local IconName = Foundation.Enums.IconName
local PopoverAlign = Foundation.Enums.PopoverAlign

local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local Constants = UserLib.Utils.Constants

local MenuItemEnum = require(AvatarExperienceControlBar.Enums.MenuItemEnum)
local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXAvatarSharingEntryPoint = AvatarExperienceFlags.FFlagAXAvatarSharingEntryPoint
local FFlagAXMigrateBuilderIcons = AvatarExperienceFlags.FFlagAXMigrateBuilderIcons
local FFlagAXResetAvatarButton = require(parent.AvatarExperienceFlags).FFlagAXResetAvatarButton

local FFlagAXHideHeadAdjustmentForDefaultHead = require(parent.AvatarExperienceFlags).FFlagAXHideHeadAdjustmentForDefaultHead
local FFlagAXFavoritesManagerNavEntry = require(parent.AvatarExperienceFlags).FFlagAXFavoritesManagerNavEntry
local FFlagAXUseProfileIconEntryPoint = AvatarExperienceFlags.FFlagAXUseProfileIconEntryPoint
local FFlagMeProfileEntryTooltipEnabled = AvatarExperienceFlags.FFlagMeProfileEntryTooltipEnabled
local FFlagMeProfileEntryTooltipVerticalCenter = AvatarExperienceFlags.FFlagMeProfileEntryTooltipVerticalCenter
local useMeProfileEntryTooltip = require(AvatarExperienceControlBar.Hooks.useMeProfileEntryTooltip)
local FFlagControlBarUseProfileFrameThumbnail = AvatarExperienceFlags.FFlagControlBarUseProfileFrameThumbnail
local FFlagAXPPEReturnToEntrySurface = require(parent.SharedFlags).FFlagAXPPEReturnToEntrySurface
local FFlagEditProfileImageV2Enabled = require(parent.SharedFlags).FFlagEditProfileImageV2Enabled

local AvatarHeadShot = Constants.RbxthumbTypes.AvatarHeadShot

local set = {
	[AvatarScreen.Catalog] = true,
	[AvatarScreen.AvatarEditor] = true,
	[AvatarScreen.MySharedAvatars] = true,
	[AvatarScreen.CatalogSearch] = true,
	[AvatarScreen.CatalogSearchLanding] = true,
	[AvatarScreen.SearchLandingFocusedWidgetPage] = true,
}

local function selectUserId(p)
	return p.LocalUserId
end

local function useCustomizeControlBarProps(data)
	local semanticTokens = useSemanticTokens()
	local navigation = useNavigation()
	local avatarRoute
	if FFlagAXUseProfileIconEntryPoint or FFlagAXPPEReturnToEntrySurface then
		avatarRoute = useAvatarRoute()
	end
	local isProfile = FFlagAXUseProfileIconEntryPoint
		and avatarRoute ~= nil
		and avatarRoute.opaque.name == AvatarScreen.Profile

	local result = useSelector(selectColorAdjustmentButtonColor)
	local result2 = useSelector(selectUserId)
	local meProfileEntryTooltip
	if FFlagMeProfileEntryTooltipEnabled then
		meProfileEntryTooltip = useMeProfileEntryTooltip(
			avatarRoute ~= nil
				and avatarRoute.isVisible
				and not avatarRoute.isOverlayVisible
				and avatarRoute.current.key == navigation.state.key
				and set[avatarRoute.current.name] == true,
			if avatarRoute then avatarRoute.current.key else nil
		)
	end
	local localization = useLocalization({
		profileTooltip = FFlagMeProfileEntryTooltipEnabled and "Feature.Avatar.profile.tooltip" or nil,
		adjustAccessory = "Feature.Avatar.Label.Title.AccessoryAdjustment",
		bodyShape = "Feature.Avatar.Label.Title.BodyShape",
		clothingLayering = "Feature.Avatar.Label.Title.ClothingLayering",
		makeupLayering = "Feature.Avatar.Label.Title.MakeupLayering",
		headAdjustment = "Feature.Avatar.Label.Title.HeadAdjustment",
		profilePhoto = "Feature.Avatar.Label.Title.ProfilePhoto",
		skinColor = "Feature.Avatar.ColorAdjustmentPage.Title",
		shareAvatar = FFlagAXAvatarSharingEntryPoint and "Feature.Avatar.Action.ShareAvatar" or nil,
		myPublishedAvatars = FFlagAXAvatarSharingEntryPoint and "Feature.Avatar.Action.MyPublishedAvatars" or nil,
	})

	local onActivated = React.useCallback(function()
		navigation.navigate(AvatarScreen.AccessoryAdjustment)
		SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.AvatarRefinement.AdjustAccessory)
	end, { navigation })

	local onActivated2 = React.useCallback(function()
		navigation.navigate(AvatarScreen.BodyShape)
		SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.AvatarRefinement.BodyScale)
	end, { navigation })

	local onActivated3 = React.useCallback(function()
		navigation.navigate(AvatarScreen.HeadRefinement)
		SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.AvatarRefinement.CustomizeHead)
	end, { navigation })

	local onActivated4 = React.useCallback(function()
		navigation.navigate(AvatarScreen.LayeredClothingSort)
		SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.AvatarRefinement.ClothingLayers)
	end, { navigation })

	local onActivated5 = React.useCallback(function()
		navigation.navigate(AvatarScreen.LayeredMakeupSort)
		SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.AvatarRefinement.MakeupLayers)
	end, { navigation })

	local onActivated6 = React.useCallback(function()
		navigation.navigate(AvatarScreen.ColorAdjustment)
		SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.AvatarRefinement.ColorAdjustment)
	end, { navigation })

	local onActivated7, onActivated8
	if FFlagAXAvatarSharingEntryPoint then
		onActivated7 = React.useCallback(function()
			local prevNavPage = if navigation.state and navigation.state.key then navigation.state.key else nil
			navigation.navigate(AvatarScreen.LookComposerPage, { prevNavPage = prevNavPage })
			SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.SharedCommunityAvatars.ShareAvatar)
		end, { navigation })

		onActivated8 = React.useCallback(function()
			navigation.navigate(AvatarScreen.MySharedAvatars)
			SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.SharedCommunityAvatars.MyPublishedAvatars)
		end, { navigation })
	end

	local onActivated9 = React.useCallback(function()
		local prevNavPage = if navigation.state and navigation.state.key then navigation.state.key else nil
		if FFlagEditProfileImageV2Enabled then
			local screenName = if avatarRoute then avatarRoute.opaque.name else prevNavPage
			if FFlagAXUseProfileIconEntryPoint and set[screenName] then
				navigation.navigate(AvatarScreen.Profile, {
					entryOrigin = {
						screenName = screenName,
						screenParams = if avatarRoute then avatarRoute.opaque.params else nil,
					},
				})
				if FFlagMeProfileEntryTooltipEnabled and meProfileEntryTooltip then
					meProfileEntryTooltip.dismiss()
				end
			elseif FFlagAXPPEReturnToEntrySurface then
				navigation.navigate(AvatarScreen.EditProfileImage, {
					entryOrigin = if avatarRoute
						then {
							screenName = avatarRoute.opaque.name,
							screenParams = avatarRoute.opaque.params,
						}
						else nil,
				})
			else
				navigation.navigate(AvatarScreen.EditProfileImage, { prevNavPage = prevNavPage })
			end
		else
			local screenName = if avatarRoute then avatarRoute.opaque.name else prevNavPage
			local v
			if FFlagAXUseProfileIconEntryPoint and set[screenName] then
				v = AvatarScreen.Profile
			else
				v = AvatarScreen.ProfilePictureEditorEmotes
			end

			local v2
			if v == AvatarScreen.Profile then
				v2 = {
					entryOrigin = {
						screenName = screenName,
						screenParams = if avatarRoute then avatarRoute.opaque.params else nil,
					},
				}
			elseif FFlagAXPPEReturnToEntrySurface then
				v2 = {
					entryOrigin = if avatarRoute
						then {
							screenName = avatarRoute.opaque.name,
							screenParams = avatarRoute.opaque.params,
						}
						else nil,
				}
			else
				v2 = { prevNavPage = prevNavPage }
			end

			navigation.navigate(v, v2)
			if FFlagMeProfileEntryTooltipEnabled and meProfileEntryTooltip and v == AvatarScreen.Profile then
				meProfileEntryTooltip.dismiss()
			end
		end
		SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.More.ProfilePhoto)
	end, {
		navigation,
		if FFlagAXUseProfileIconEntryPoint or FFlagAXPPEReturnToEntrySurface then avatarRoute else nil,
		if FFlagMeProfileEntryTooltipEnabled and meProfileEntryTooltip then meProfileEntryTooltip.dismiss else nil,
	})

	local onActivated10
	if FFlagAXFavoritesManagerNavEntry then
		onActivated10 = React.useCallback(function()
			navigation.navigate(AvatarScreen.FavoritesSaved)
			SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.Main.Favorites)
		end, { navigation })
	end

	local v = if FFlagAXHideHeadAdjustmentForDefaultHead then useSelector(selectHasDynamicHead) else nil

	local undoRedoBarViewModel = if FFlagAXResetAvatarButton then useUndoRedoBarViewModel() else nil

	local config = React.useMemo(
		function()
			local avatarSwitcher = MenuItemEnum.Main.AvatarSwitcher
			local thumbnailUrl
			if data.thumbnailUrl then
				thumbnailUrl = data.thumbnailUrl
			else
				thumbnailUrl = getRbxthumbWithTypeSizeAndOptions(
					result2,
					AvatarHeadShot,
					150,
					true,
					true,
					FFlagControlBarUseProfileFrameThumbnail
				)
			end

			local toolTipConfig

			if FFlagMeProfileEntryTooltipEnabled and meProfileEntryTooltip then
				toolTipConfig = {
					align = if FFlagMeProfileEntryTooltipVerticalCenter then PopoverAlign.Center else nil,
					bodyText = localization.profileTooltip,
					open = meProfileEntryTooltip.showTooltip,
					compact = true,
					onShown = meProfileEntryTooltip.onShown,
					onDismiss = meProfileEntryTooltip.dismiss,
				}
			else
				toolTipConfig = nil
			end

			local v2 = {
				type = "image",
				id = avatarSwitcher,
				thumbnailUrl = thumbnailUrl,
				onActivated = onActivated9,
				visible = if FFlagAXUseProfileIconEntryPoint then not isProfile else nil,
				hideIndicator = true,
				toolTipConfig = toolTipConfig,
				enableFocusAnimation = if data.focusAnimation
					then data.focusAnimation.enabled and data.focusAnimation.menuItemId == MenuItemEnum.Main.AvatarSwitcher
					else nil,
			}

			local v3 = {
				type = "icon",
				id = MenuItemEnum.Main.AvatarRefinement,
				icon = if FFlagAXMigrateBuilderIcons then IconName.PersonStandingGear else "icons/menu/customize",
				onActivated = function()
					SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.Main.AvatarRefinement)
				end,
				children = {
					{
						type = "icon",
						id = MenuItemEnum.AvatarRefinement.AdjustAccessory,
						text = localization.adjustAccessory,
						icon = if FFlagAXMigrateBuilderIcons then IconName.HatFedora else "icons/menu/clothing/hats_off",

						iconSize = semanticTokens.defaultLegacyIconSize,
						onActivated = onActivated,
					},
					{
						type = "icon",
						id = MenuItemEnum.AvatarRefinement.BodyScale,
						text = localization.bodyShape,
						icon = if FFlagAXMigrateBuilderIcons
							then IconName.PersonStandingDualArrowsVertical
							else "icons/menu/clothing/build_off",

						iconSize = semanticTokens.defaultLegacyIconSize,
						onActivated = onActivated2,
					},
					{
						type = "icon",
						id = MenuItemEnum.AvatarRefinement.CustomizeHead,
						text = localization.headAdjustment,
						icon = if FFlagAXMigrateBuilderIcons
							then IconName.HeadBlank
							else "icons/menu/clothing/classicHead_off",

						iconSize = semanticTokens.defaultLegacyIconSize,
						onActivated = onActivated3,
						visible = if FFlagAXHideHeadAdjustmentForDefaultHead then v else nil,
					},
					{
						type = "icon",
						id = MenuItemEnum.AvatarRefinement.ClothingLayers,
						text = localization.clothingLayering,
						icon = if FFlagAXMigrateBuilderIcons
							then IconName.ClothesHanger
							else "icons/menu/clothing/clothing_off",

						iconSize = semanticTokens.defaultLegacyIconSize,
						onActivated = onActivated4,
					},
					{
						type = "icon",
						id = MenuItemEnum.AvatarRefinement.MakeupLayers,
						text = localization.makeupLayering,
						icon = if FFlagAXMigrateBuilderIcons
							then IconName.LipsLipstickMakeupBrush
							else "icons/menu/clothing/eyelash_off",

						iconSize = semanticTokens.defaultLegacyIconSize,
						onActivated = onActivated5,
					},
					if result then {
						type = "color",
						id = MenuItemEnum.AvatarRefinement.ColorAdjustment,
						text = localization.skinColor,
						colors = { result },
						colorSize = semanticTokens.defaultLegacyIconSize,
						onActivated = onActivated6,
					} else nil,
				},
			}
			local v4

			if FFlagAXAvatarSharingEntryPoint then
				v4 = {
					type = "icon",
					id = MenuItemEnum.Main.SharedCommunityAvatars,
					icon = if FFlagAXMigrateBuilderIcons then IconName.CirclePlus else "icons/actions/edit/add",
					onActivated = function()
						SlotBasedEditorAnalytics.trackControlBarClick(MenuItemEnum.Main.SharedCommunityAvatars)
					end,
					children = {
						{
							type = "icon",
							id = MenuItemEnum.SharedCommunityAvatars.ShareAvatar,
							text = localization.shareAvatar,
							icon = if FFlagAXMigrateBuilderIcons then IconName.PlusLarge else "icons/common/plus_heavy",

							iconSize = semanticTokens.defaultLegacyIconSize,
							onActivated = onActivated7,
						},
						{
							type = "icon",
							id = MenuItemEnum.SharedCommunityAvatars.MyPublishedAvatars,
							text = localization.myPublishedAvatars,
							icon = if FFlagAXMigrateBuilderIcons
								then IconName.Person
								else "icons/actions/friend_sort/my_profile",

							iconSize = semanticTokens.defaultLegacyIconSize,
							onActivated = onActivated8,
						},
					},
				}
			else
				v4 = nil
			end

			local result3 = {
				v2,
				v3,
				v4,
			}

			if FFlagAXFavoritesManagerNavEntry then
				table.insert(result3, {
					type = "icon",
					id = MenuItemEnum.Main.Favorites,
					icon = IconName.Star,
					onActivated = onActivated10,
					isActive = false,
				})
			end

			if FFlagAXResetAvatarButton and data.showUndoRedo then
				table.insert(result3, { type = "divider", id = MenuItemEnum.UndoRedoDivider })

				for _, item in undoRedoBarViewModel.items do
					table.insert(result3, item)
				end
			end
			return result3
		end,
		{
			result2,
			onActivated,
			onActivated2,
			onActivated3,
			onActivated4,
			onActivated9,
			onActivated6,
			result,
			data.thumbnailUrl,
			data.focusAnimation,
			if FFlagAXResetAvatarButton then data.showUndoRedo else nil,
			if FFlagAXResetAvatarButton then undoRedoBarViewModel else nil,
			if FFlagAXHideHeadAdjustmentForDefaultHead then v else nil,
			if FFlagAXUseProfileIconEntryPoint then isProfile else nil,
			if FFlagMeProfileEntryTooltipEnabled and meProfileEntryTooltip
				then meProfileEntryTooltip.showTooltip
				else nil,
			if FFlagMeProfileEntryTooltipEnabled and avatarRoute then avatarRoute.opaque.name else nil,
			if FFlagMeProfileEntryTooltipEnabled then localization.profileTooltip else nil,
		}
	)

	return { config = config }
end

return useCustomizeControlBarProps