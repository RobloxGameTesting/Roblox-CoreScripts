local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)

local selectColorAdjustmentButtonColor = AvatarExperienceCommon.State.Selectors.selectColorAdjustmentButtonColor
local selectHasDynamicHead = AvatarExperienceCommon.State.Selectors.selectHasDynamicHead
local SlotBasedEditorAnalytics = AvatarExperienceAnalytics.Surfaces.SlotBasedEditorAnalytics

local useTokens = Foundation.Hooks.useTokens
local useNavigation = Navigation.useNavigation
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute

local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local MenuItemEnum = require(AvatarExperienceControlBar.Enums.MenuItemEnum)
local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)

local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMigrateBuilderIcons = AvatarExperienceFlags.FFlagAXMigrateBuilderIcons
local FFlagAXHideHeadAdjustmentForDefaultHead = AvatarExperienceFlags.FFlagAXHideHeadAdjustmentForDefaultHead

local function useAdvancedCustomizationControlBarProps(props)
	local tokens = useTokens()
	local navigation = useNavigation()
	local avatarRoute = useAvatarRoute()

	local result = useSelector(selectColorAdjustmentButtonColor)

	local size_600 = tokens.Size.Size_600

	local name = props.avatarRoute and props.avatarRoute.opaque and props.avatarRoute.opaque.name

	local onActivated = React.useCallback(function()
		navigation.navigate(AvatarScreen.AccessoryAdjustment)
		if avatarRoute and avatarRoute.opaque then
			SlotBasedEditorAnalytics.trackAdvancedCustomizationControlBarClickFromSurface(
				MenuItemEnum.AvatarRefinement.AdjustAccessory,
				avatarRoute.opaque.name
			)
		end
	end, { navigation, avatarRoute })

	local onActivated2 = React.useCallback(function()
		navigation.navigate(AvatarScreen.BodyShape)
		if avatarRoute and avatarRoute.opaque then
			SlotBasedEditorAnalytics.trackAdvancedCustomizationControlBarClickFromSurface(
				MenuItemEnum.AvatarRefinement.BodyScale,
				avatarRoute.opaque.name
			)
		end
	end, { navigation, avatarRoute })

	local onActivated3 = React.useCallback(function()
		navigation.navigate(AvatarScreen.HeadRefinement)
		if avatarRoute and avatarRoute.opaque then
			SlotBasedEditorAnalytics.trackAdvancedCustomizationControlBarClickFromSurface(
				MenuItemEnum.AvatarRefinement.CustomizeHead,
				avatarRoute.opaque.name
			)
		end
	end, { navigation, avatarRoute })

	local onActivated4 = React.useCallback(function()
		if avatarRoute and avatarRoute.current and avatarRoute.current.name == AvatarScreen.LayeredMakeupSort then
			navigation.pop()
		end
		navigation.navigate(AvatarScreen.LayeredClothingSort)

		if avatarRoute and avatarRoute.opaque then
			SlotBasedEditorAnalytics.trackAdvancedCustomizationControlBarClickFromSurface(
				MenuItemEnum.AvatarRefinement.ClothingLayers,
				avatarRoute.opaque.name
			)
		end
	end, { navigation, avatarRoute })

	local onActivated5 = React.useCallback(function()
		if avatarRoute and avatarRoute.current and avatarRoute.current.name == AvatarScreen.LayeredClothingSort then
			navigation.pop()
		end
		navigation.navigate(AvatarScreen.LayeredMakeupSort)

		if avatarRoute and avatarRoute.opaque then
			SlotBasedEditorAnalytics.trackAdvancedCustomizationControlBarClickFromSurface(
				MenuItemEnum.AvatarRefinement.MakeupLayers,
				avatarRoute.opaque.name
			)
		end
	end, { navigation, avatarRoute })

	local onActivated6 = React.useCallback(function()
		navigation.navigate(AvatarScreen.ColorAdjustment)
		if avatarRoute and avatarRoute.opaque then
			SlotBasedEditorAnalytics.trackAdvancedCustomizationControlBarClickFromSurface(
				MenuItemEnum.AvatarRefinement.ColorAdjustment,
				avatarRoute.opaque.name
			)
		end
	end, { navigation, avatarRoute })

	local v = if FFlagAXHideHeadAdjustmentForDefaultHead then useSelector(selectHasDynamicHead) else nil

	local config = React.useMemo(
		function()
			return {
				{
					type = "icon",
					id = MenuItemEnum.AvatarRefinement.AdjustAccessory,
					icon = if FFlagAXMigrateBuilderIcons then IconName.HatFedora else "icons/menu/clothing/hats_off",
					activeIcon =
						if FFlagAXMigrateBuilderIcons then IconName.HatFedora else "icons/menu/clothing/hats_on",

					activeIconVariant = if FFlagAXMigrateBuilderIcons then IconVariant.Filled else nil,
					onActivated = onActivated,
					isActive = name == AvatarScreen.AccessoryAdjustment,
					iconSize = size_600,
				},
				{
					type = "icon",
					id = MenuItemEnum.AvatarRefinement.BodyScale,
					icon = if FFlagAXMigrateBuilderIcons
						then IconName.PersonStandingDualArrowsVertical
						else "icons/menu/clothing/build_off",

					activeIcon = if FFlagAXMigrateBuilderIcons
						then IconName.PersonStandingDualArrowsVertical
						else "icons/menu/clothing/build_on",

					activeIconVariant = if FFlagAXMigrateBuilderIcons then IconVariant.Filled else nil,
					onActivated = onActivated2,
					isActive = name == AvatarScreen.BodyShape,
					iconSize = size_600,
				},
				{
					type = "icon",
					id = MenuItemEnum.AvatarRefinement.CustomizeHead,
					icon =
						if FFlagAXMigrateBuilderIcons then IconName.HeadBlank else "icons/menu/clothing/classicHead_off",

					activeIcon =
						if FFlagAXMigrateBuilderIcons then IconName.HeadBlank else "icons/menu/clothing/classicHead_on",

					activeIconVariant = if FFlagAXMigrateBuilderIcons then IconVariant.Filled else nil,
					onActivated = onActivated3,
					isActive = name == AvatarScreen.HeadRefinement,
					iconSize = size_600,
					visible = if FFlagAXHideHeadAdjustmentForDefaultHead then v else nil,
				},
				{
					type = "icon",
					id = MenuItemEnum.AvatarRefinement.ClothingLayers,
					icon = if FFlagAXMigrateBuilderIcons
						then IconName.ClothesHanger
						else "icons/menu/clothing/clothing_off",

					activeIcon =
						if FFlagAXMigrateBuilderIcons then IconName.ClothesHanger else "icons/menu/clothing/clothing_on",

					activeIconVariant = if FFlagAXMigrateBuilderIcons then IconVariant.Filled else nil,
					onActivated = onActivated4,
					isActive = name == AvatarScreen.LayeredClothingSort,
					iconSize = size_600,
				},
				{
					type = "icon",
					id = MenuItemEnum.AvatarRefinement.MakeupLayers,
					icon = if FFlagAXMigrateBuilderIcons
						then IconName.LipsLipstickMakeupBrush
						else "icons/menu/clothing/eyelash_on",

					activeIcon = if FFlagAXMigrateBuilderIcons
						then IconName.LipsLipstickMakeupBrush
						else "icons/menu/clothing/eyelash_off",

					activeIconVariant = if FFlagAXMigrateBuilderIcons then IconVariant.Filled else nil,
					onActivated = onActivated5,
					isActive = name == AvatarScreen.LayeredMakeupSort,
					iconSize = size_600,
				},
				if result then {
					type = "color",
					id = MenuItemEnum.AvatarRefinement.ColorAdjustment,
					colorSize = size_600,
					colors = { result },
					onActivated = onActivated6,
					isActive = name == AvatarScreen.ColorAdjustment,
					Selectable = true,
				} else nil,
			}
		end,
		{
			name,
			onActivated,
			onActivated2,
			onActivated3,
			onActivated4,
			onActivated5,
			onActivated6,
			result,
			if FFlagAXHideHeadAdjustmentForDefaultHead then v else nil,
		}
	)

	return { config = config }
end

return useAdvancedCustomizationControlBarProps