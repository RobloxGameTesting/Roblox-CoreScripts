local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSlotBasedEditorContext = require(AvatarExperienceSlotBasedEditor.Context.useSlotBasedEditorContext)
local ScreenLayout = require(AvatarExperienceSlotBasedEditor.Enums.ScreenLayout)
local Navigation = require(parent.Navigation)
local AXCommon = require(parent.AXCommon)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local SlotBasedEditorAnalytics = AvatarExperienceAnalytics.Surfaces.SlotBasedEditorAnalytics
local SafeAppStorageService = AXCommon.Lib.SafeAppStorageService
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local useNavigation = Navigation.useNavigation
local selectIsFullView = AXCommon.State.Selectors.selectIsFullView
local Responsive = require(parent.Responsive)
local useIsSpatial = Responsive.useIsSpatial
local AXControlBar = require(parent.AXControlBar)
local MenuItemEnum = AXControlBar.Enums.MenuItemEnum

local defineFastFlag = game:DefineFastFlag("AXSlotBasedEditorCustomizeFtuxUseMemStorage2", false)
local duration = game:DefineFastInt("AXSlotBasedEditorCustomizeFtuxDelay2", 3000) / 1000
local duration2 = game:DefineFastInt("AXSlotBasedEditorAvatarSwitcherFtuxDelay2", 1000) / 1000

local _ = {
	INIT = "",
	AVATAR_FOCUS_ICON = "AVATAR_FOCUS_ICON",
	PROFILE_REDIRECT = "PROFILE_REDIRECT",
	FINISHED = "FINISHED",
}

local function fn(p)
	return p.ScreenSize
end

local function useSlotCustomizeFtux(callback)
	local navigation = useNavigation()
	local avatarRoute = useAvatarRoute()
	local slotBasedEditorContext = useSlotBasedEditorContext()
	local screenLayout = slotBasedEditorContext and slotBasedEditorContext.screenLayout
	local screenSize = useSelector(fn)
	local flag = not useIsSpatial()

	local name = React.useMemo(function()
		return avatarRoute and avatarRoute.opaque and avatarRoute.opaque.name
	end, { avatarRoute })

	local callback2 = React.useCallback(function(p)
		return selectIsFullView(p, name)
	end, { name })

	local result = useSelector(callback2)

	local result2 = React.useMemo(function()
		return callback(result)
	end, { result })

	local callback3 = React.useCallback(function()
		local item = SafeAppStorageService.getItem("AXSlotBasedEditorCustomizeFtux", defineFastFlag)
		return item
	end, {})

	local callback4 = React.useCallback(function(p)
		SafeAppStorageService.setItem("AXSlotBasedEditorCustomizeFtux", p, defineFastFlag)
		SafeAppStorageService.flush()
	end, {})

	React.useEffect(function()
		local result = callback3()

		local thread

		if
			result == ""
			and name == AvatarScreen.AvatarEditor
			and flag
			and result2
			and (screenLayout == ScreenLayout.LandscapeSplit or screenLayout == ScreenLayout.PortraitSlots)
		then
			thread = task.delay(duration, function()
				navigation.navigate(AvatarScreen.SlotsCustomizeFtuxPrompt, {
					screenSize = screenSize,
					onConfirm = function()
						callback4("AVATAR_FOCUS_ICON")
						SlotBasedEditorAnalytics.trackSlotsCustomizeFtuxPrompt()
					end,
				})
			end)
		elseif result == "AVATAR_FOCUS_ICON" and name == AvatarScreen.AvatarSwitcher and flag and result2 then
			thread = task.delay(duration2, function()
				callback4("PROFILE_REDIRECT")
				navigation.navigate(AvatarScreen.SlotsAvatarSwitcherFtuxPrompt, {
					screenSize = screenSize,
					onConfirm = function()
						callback4("FINISHED")
						SlotBasedEditorAnalytics.trackSlotsAvatarSwitcherFtuxPrompt()
					end,
				})
			end)
		end

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { callback3, callback4, name, result2, screenLayout })

	return {
		enabled = callback3() == "AVATAR_FOCUS_ICON" and name == AvatarScreen.AvatarEditor,
		menuItemId = MenuItemEnum.Main.AvatarSwitcher,
	}
end

return useSlotCustomizeFtux