local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)

local FeedTypes = require(script.Parent.FeedTypes)
local useImmersiveChrome = require(script.Parent.useImmersiveChrome)
local navBarChromeAdapter = require(Moments.Utils.navBarChromeAdapter)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)
local usePreferredInput = require(Moments.Hooks.usePreferredInput)
local VerticalPager = require(Moments.Components.VerticalPager)

local MediaPreloadProvider = MomentsCommon.Media.MediaPreloadProvider
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local FormFactor = MomentsCommon.Enums.FormFactor
local usePreferences = Foundation.Hooks.usePreferences

local function ImmersiveChromeController(data)
	local pager = data.pager
	local mediaControllerProvider = MediaPreloadProvider.useMediaControllerProvider()
	local preferredInput = usePreferredInput()
	local formFactor = useFormFactor()
	local reducedMotion = usePreferences().reducedMotion

	local isMobilePortrait = preferredInput == Enum.PreferredInput.Touch and formFactor == FormFactor.MobilePortrait

	local getActiveIsPlaying = React.useMemo(function()
		return function(p)
			if mediaControllerProvider == nil then
				return true
			end
			local currentItem = pager.getCurrentItem(p)
			if currentItem == nil or currentItem.kind ~= "moment" then
				return true
			end
			local momentId = currentItem.moment.momentId
			local controller = mediaControllerProvider.getControllerMap(p)[momentId]
			if controller == nil then
				return true
			end
			return controller.getState(p).isPlaying
		end
	end, { pager, mediaControllerProvider })

	local getIsScrolling = React.useMemo(function()
		return function(p): boolean
			local current = data.controllerRef.current
			if current == nil then
				return false
			end
			return current.getScrollState(p) ~= "Idle"
		end
	end, { data.controllerRef })

	local hideAppNavBarAfterSwipes = data.hideAppNavBarAfterSwipes
	local result
	local navBarChrome
	if FFlagMomentsHideNavBarOnScroll then
		result = React.useMemo(function()
			return function(p)
				local current = data.controllerRef.current
				local getDragTravel = if current ~= nil then current.getDragTravel else nil
				if getDragTravel == nil then
					return Vector2.zero
				end
				return getDragTravel(p)
			end
		end, { data.controllerRef })

		navBarChrome = React.useMemo(function()
			return if hideAppNavBarAfterSwipes ~= nil then navBarChromeAdapter() else nil
		end, { hideAppNavBarAfterSwipes ~= nil })
	end

	useImmersiveChrome({
		pager = pager,
		active = data.active,
		getActiveIsPlaying = getActiveIsPlaying,
		getIsScrolling = getIsScrolling,
		inputAllowed = isMobilePortrait,
		reducedMotion = reducedMotion,
		coveringOverlay = data.coveringOverlay,
		navBarChrome = navBarChrome,
		getDragTravel = if navBarChrome ~= nil then result else nil,
		hideAfterAdvances = if navBarChrome == nil or hideAppNavBarAfterSwipes == nil then nil
			elseif hideAppNavBarAfterSwipes > 0 then hideAppNavBarAfterSwipes
			else math.huge,
	})

	return nil
end

return ImmersiveChromeController