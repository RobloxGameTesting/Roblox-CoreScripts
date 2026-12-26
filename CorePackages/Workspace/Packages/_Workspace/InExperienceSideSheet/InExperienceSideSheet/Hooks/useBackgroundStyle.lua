local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetSideSheetConfigStore = require(InExperienceSideSheet.Stores.GetSideSheetConfigStore)

local useTokens = Foundation.Hooks.useTokens

local function getBackgroundTransparency(p)
	return GetSideSheetConfigStore(p).getBackgroundTransparency(p)
end

local function useBackgroundStyle()
	local tokens = useTokens()
	local signalBinding = SignalsReact.useSignalBinding(getBackgroundTransparency)

	local result = React.useMemo(function()
		return signalBinding:map(function(transparency)
			return {
				Color3 = tokens.Color.OverMedia.OverMedia_0.Color3,
				Transparency = transparency,
			}
		end)
	end, { tokens.Color.OverMedia.OverMedia_0.Color3 })

	return result
end

return useBackgroundStyle