local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local getBreakpointFromRowWidth = require(AvatarExperienceCatalog.Utils.getBreakpointFromRowWidth)
local getUIScaleFromTokens = require(AvatarExperienceCatalog.Utils.getUIScaleFromTokens)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local WidgetListBreakPointEnum = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListBreakPointEnum)
local GetAXMarketplaceWidgetStore = require(AvatarExperienceCatalog.Stores.GetAXMarketplaceWidgetStore)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSduiFeedPublishesBreakpoint = AvatarExperienceFlags.FFlagAXSduiFeedPublishesBreakpoint
local FFlagAXMarketplaceBreakpointMismatchCounter = AvatarExperienceFlags.FFlagAXMarketplaceBreakpointMismatchCounter

local function useCatalogFeedBreakpoint(p: number?, data)
	local tokens = useTokens()
	local uiScale = getUIScaleFromTokens(tokens)

	local duration = if p ~= nil then p else 0.2

	local horizontalInset = if data and data.horizontalInset then data.horizontalInset else 0
	local publishToStore = data ~= nil and data.publishToStore == true
	local measurementSource = if data and data.measurementSource then data.measurementSource else ""

	local result = GetAXMarketplaceWidgetStore(false)

	local signalState = useSignalState(result.getScreenSize)

	local state, setState = React.useState(nil)

	local ref = React.useRef(nil)
	local ref2 = if FFlagAXMarketplaceBreakpointMismatchCounter then React.useRef(false) else nil

	React.useEffect(function()
		return function()
			if ref.current then
				task.cancel(ref.current)
				ref.current = nil
			end
		end
	end, {})

	local callback = React.useCallback(
		function(guiObject)
			local v = guiObject.AbsoluteSize.X
			if FFlagAXSduiFeedPublishesBreakpoint and horizontalInset > 0 then
				v = math.max(v - horizontalInset, 0)
			end
			local breakpoint = getBreakpointFromRowWidth(v, uiScale)
			if ref.current then
				task.cancel(ref.current)
			end
			ref.current = task.delay(duration, function()
				ref.current = nil

				if
					FFlagAXMarketplaceBreakpointMismatchCounter
					and ref2
					and measurementSource ~= ""
					and not ref2.current
				then
					ref2.current = true
					result.reportMeasuredBreakpoint(breakpoint, measurementSource)
				end
				if FFlagAXSduiFeedPublishesBreakpoint and publishToStore then
					result.setScreenSize(breakpoint)
				end
				setState(breakpoint)
			end)
		end,
		if FFlagAXSduiFeedPublishesBreakpoint or FFlagAXMarketplaceBreakpointMismatchCounter then {
			uiScale,
			duration,
			horizontalInset,
			publishToStore,
			measurementSource,
			result,
		} else { uiScale, duration }
	)

	local state2 = if state ~= nil then state else signalState
	return state2, callback
end

return useCatalogFeedBreakpoint