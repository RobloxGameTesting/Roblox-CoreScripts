local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent

local GuiService = game:GetService("GuiService")

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local useFocusRoot = require(script.Parent.useFocusRoot)
local BaseFocusRoot = require(FocusNavigationUtils.BaseFocusRoot)
local FFlagFocusRootUseHooks = require(script.Parent.FFlagFocusRootUseHooks)

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigableSurfaceIdentifierEnum = require(FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum)

local useFocusNavigableSurfaceRegistryConnection = require(FocusNavigationUtils.useFocusNavigableSurfaceRegistryConnection)
local useAutoFocus = require(FocusNavigationUtils.useAutoFocus)
local useDescendantHasFocus = require(FocusNavigationUtils.useDescendantHasFocus)
local useLastInputMode = require(FocusNavigationUtils.useLastInputMode)

local v = {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	SelectionGroup = true,
}

local v2 = {}

local stops = {
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
}

local function useWrappedFrameProps(isIsolated: boolean?, frameProps, ref) -- 1 equivalent call inferred from this helper
	return React.useMemo(
		function()
			local v3 = frameProps or v2

			if isIsolated then
				v3 = Cryo.Dictionary.join(stops, v3)
			end
			return Cryo.Dictionary.join(v, v3, { ref = ref })
		end,
		{
			isIsolated,
			frameProps,
			ref,
		}
	)
end

local function FocusRoot(props)
	if FFlagFocusRootUseHooks then
		local ref = useFocusRoot(props)

		return React.createElement(BaseFocusRoot, {
			ref = ref,
			isIsolated = props.isIsolated,
			frameProps = props.frameProps,
		}, props.children)
	end
	local current
	if props.frameProps and props.frameProps.ref then
		current = props.frameProps.ref.current
	end

	local current2, setCurrent = React.useState(current)

	local eventMap = props.eventMap or v2
	local eventMap2 = ReactFocusNavigation.useEventMap(eventMap, setCurrent)
	local eventHandlers = props.eventHandlers or v2
	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(eventHandlers, eventMap2)

	local v = props.isFocusable == nil or props.isFocusable
	local v3 = props.shouldRestoreFocus == nil or props.shouldRestoreFocus
	local mostRecentFocusBehavior = ReactFocusNavigation.useMostRecentFocusBehavior(eventHandlerMap)

	useFocusNavigableSurfaceRegistryConnection(current2, props.surfaceIdentifier, v)

	local descendantHasFocus = useDescendantHasFocus(current2)
	local autoFocus = useAutoFocus({ current2 }, 0.1)
	local isFocus = useLastInputMode() == "Focus"
	local v4 = props.isAutoFocusRoot and v and isFocus and current2 and not descendantHasFocus

	React.useEffect(function()
		local result
		if v4 then
			result = autoFocus()
		end
		return function()
			if result then
				result.cancel()
			end
		end
	end, { v4, autoFocus })

	local ref = React.useRef(current2)
	React.useEffect(function()
		if current2 then
			ref.current = current2
		end
	end, { current2 })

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

	local wrappedFrameProps = useWrappedFrameProps( -- inferred equivalent call
		props.isIsolated,
		props.frameProps,
		if v3 then mostRecentFocusBehavior else eventHandlerMap
	)
	return React.createElement("Frame", wrappedFrameProps, props.children)
end

return FocusRoot