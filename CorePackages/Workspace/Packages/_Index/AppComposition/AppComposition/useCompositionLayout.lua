local AppComposition = script:FindFirstAncestor("AppComposition")
local parent = AppComposition.Parent
local Display = require(parent.Display)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local FFlagAppCompositionContainerWidth = require(parent.SharedFlags).FFlagAppCompositionContainerWidth

local AppCompositionTypes = require(AppComposition.AppCompositionTypes)
local CompositionConfig = require(AppComposition.CompositionConfig)
local createBreakpointComputed = require(AppComposition.createBreakpointComputed)
local getGlobalViewportBreakpoint = require(AppComposition.getGlobalViewportBreakpoint)

local useTokens = Foundation.Hooks.useTokens

local function useCompositionLayout(callback)
	local tokens = useTokens()

	local v = if FFlagAppCompositionContainerWidth
		then React.useMemo(function()
			if callback then
				return (createBreakpointComputed(function(p)
					return callback(p) / Display.GetDisplayStore(p).getPlatformScale(p)
				end))
			end
			return getGlobalViewportBreakpoint
		end, { callback })
		else nil

	local signalState = SignalsReact.useSignalState(
		if FFlagAppCompositionContainerWidth then v else getGlobalViewportBreakpoint
	)

	return React.useMemo(function()
		return CompositionConfig.getBaseConfig(signalState, tokens)
	end, { signalState, tokens })
end

return useCompositionLayout