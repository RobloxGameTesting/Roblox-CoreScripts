local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent

local GuiService = game:GetService("GuiService")

local React = require(parent.React)

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigableSurfaceIdentifierEnum = require(FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum)

local useFocusNavigableSurfaceRegistryConnection = require(FocusNavigationUtils.useFocusNavigableSurfaceRegistryConnection)
local useAutoFocus = require(FocusNavigationUtils.useAutoFocus)
local useDescendantHasFocus = require(FocusNavigationUtils.useDescendantHasFocus)
local useLastInputMode = require(FocusNavigationUtils.useLastInputMode)

local v = {}

local function useFocusRoot(data)
	local current, setCurrent = React.useState(nil)

	local eventMap = data.eventMap or v
	local eventMap2 = ReactFocusNavigation.useEventMap(eventMap, setCurrent)
	local eventHandlers = data.eventHandlers or v
	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(eventHandlers, eventMap2)

	local v2 = data.isFocusable == nil or data.isFocusable
	local v3 = data.shouldRestoreFocus == nil or data.shouldRestoreFocus
	local mostRecentFocusBehavior = ReactFocusNavigation.useMostRecentFocusBehavior(eventHandlerMap)
	local v4 = if v3 then mostRecentFocusBehavior else eventHandlerMap
	useFocusNavigableSurfaceRegistryConnection(current, data.surfaceIdentifier, v2)

	local descendantHasFocus = useDescendantHasFocus(current)
	local autoFocus = useAutoFocus({ current }, 0.1)
	local isFocus = useLastInputMode() == "Focus"
	local v5 = data.isAutoFocusRoot and v2 and isFocus and current and not descendantHasFocus

	React.useEffect(function()
		local result
		if v5 then
			result = autoFocus()
		end
		return function()
			if result then
				result.cancel()
			end
		end
	end, { v5, autoFocus })

	local ref = React.useRef(current)
	React.useEffect(function()
		if current then
			ref.current = current
		end
	end, { current })

	React.useEffect(function()
		return function()
			if not ref.current then
				return
			end

			local selectedCoreObject = GuiService.SelectedCoreObject
			if not selectedCoreObject then
				return
			end

			if selectedCoreObject:IsDescendantOf(ref.current) or not selectedCoreObject:IsDescendantOf(game) then
				GuiService.SelectedCoreObject = nil
			end
		end
	end, {})

	return v4
end

return useFocusRoot