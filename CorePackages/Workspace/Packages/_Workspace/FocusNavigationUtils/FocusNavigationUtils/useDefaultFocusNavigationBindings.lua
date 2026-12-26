local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)
local useNavigation = require(parent.Navigation).useNavigation
local FFlagFixDoubleBackNav = require(parent.SharedFlags).FFlagFixDoubleBackNav
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local Navigation = require(parent.Navigation)
local canGoBack = Navigation.canGoBack
local FocusNavigationEventNameEnum = require(FocusNavigationUtils.FocusNavigationEventNameEnum)
local useFocusRegistryEntry = require(FocusNavigationUtils.FocusNavigableSurfaceRegistry).useFocusRegistryEntry
local FocusNavigableSurfaceIdentifierEnum = require(FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum)
local useDescendantHasFocus = require(FocusNavigationUtils.useDescendantHasFocus)
local useRegistryEntry = require(FocusNavigationUtils.FocusNavigableSurfaceRegistry).useRegistryEntry
local FocusNavigationDefaultEventMap = require(FocusNavigationUtils.FocusNavigationDefaultEventMap)

local function getScrollableAncestor(scrollingFrame) -- 1 equivalent call inferred from this helper
	if scrollingFrame == nil then
		return nil
	elseif scrollingFrame:IsA("ScrollingFrame") then
		return scrollingFrame
	end
	return scrollingFrame:FindFirstAncestorWhichIsA("ScrollingFrame")
end

local function scrollTo(scrollableAncestor, y: number) -- 2 equivalent calls inferred from this helper
	if scrollableAncestor ~= nil then
		local dy = scrollableAncestor.AbsoluteCanvasSize.Y - scrollableAncestor.AbsoluteWindowSize.Y

		if y > 0 and scrollableAncestor.CanvasPosition.Y >= dy - 350 then
			scrollableAncestor.CanvasPosition = Vector2.new(0, dy)
		elseif y < 0 and scrollableAncestor.CanvasPosition.Y <= 350 then
			scrollableAncestor.CanvasPosition = Vector2.new(0, 0)
		else
			scrollableAncestor.CanvasPosition += Vector2.new(0, y)
		end
	end
end

function useDefaultFocusNavigationBindings(p)
	local navigation = useNavigation()
	local textBox = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.SearchBar)
	local focusRegistryEntry = useFocusRegistryEntry(FocusNavigableSurfaceIdentifierEnum.SearchBar)
	local focusRegistryEntry2 = useFocusRegistryEntry(FocusNavigableSurfaceIdentifierEnum.NavBar)
	local registryEntry = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.NavBar)
	local descendantHasFocus = useDescendantHasFocus(registryEntry)
	local result = useSelector(function(p)
		return p.TabBarVisible
	end)
	local focusedGuiObject = ReactFocusNavigation.useFocusedGuiObject()
	local scrollableAncestor = getScrollableAncestor(focusedGuiObject) -- inferred equivalent call

	local flag = scrollableAncestor ~= nil

	local eventMap = ReactFocusNavigation.useEventMap(FocusNavigationDefaultEventMap, p)

	local dict = React.useMemo(
		function()
			local dict = {}
			if not descendantHasFocus then
				dict[FocusNavigationEventNameEnum.NavigateBack] = {
					handler = InputHandlers.onRelease(function(p)
						if canGoBack(navigation) then
							navigation.goBack(false)
						elseif result then
							focusRegistryEntry2()
						else
							return
						end
						if FFlagFixDoubleBackNav then
							p.cancelled = true
						end
					end),
				}
			end

			if focusRegistryEntry and textBox ~= nil then
				dict[FocusNavigationEventNameEnum.Search] = {
					handler = InputHandlers.onRelease(function(_)
						focusRegistryEntry()

						if textBox ~= nil then
							local textBox2
							if textBox:IsA("TextBox") then
								textBox2 = textBox
							else
								textBox2 = textBox:FindFirstChildWhichIsA("TextBox", true)
							end
							if textBox2 then
								textBox2:CaptureFocus()
							end
						end
					end),
				}
			end

			if flag then
				dict[FocusNavigationEventNameEnum.ScrollDown] = {
					handler = InputHandlers.onRelease(function(_)
						scrollTo(scrollableAncestor, 300) -- inferred equivalent call
					end),
				}
				dict[FocusNavigationEventNameEnum.ScrollUp] = {
					handler = InputHandlers.onRelease(function(_)
						scrollTo(scrollableAncestor, -300) -- inferred equivalent call
					end),
				}
			end
			return dict
		end,
		{
			navigation,
			textBox,
			focusRegistryEntry,
			focusRegistryEntry2,
			descendantHasFocus,
			result,
			flag,
		}
	)

	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(dict, eventMap)
	return eventHandlerMap
end
return useDefaultFocusNavigationBindings