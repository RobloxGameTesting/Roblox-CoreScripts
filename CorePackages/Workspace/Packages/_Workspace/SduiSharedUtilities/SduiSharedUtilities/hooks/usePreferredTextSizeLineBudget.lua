local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local TextSize = require(parent.TextSize)
local getPreferredTextSizeLineBudget = require(SduiSharedUtilities.getPreferredTextSizeLineBudget)

local function usePreferredTextSizeLineBudget(p: number?)
	local callback = React.useCallback(function(p2)
		local textSizeOffset = TextSize.getTextSizeStore(p2).getTextSizeOffset(p2)
		return getPreferredTextSizeLineBudget(textSizeOffset, p)
	end, { p })

	return SignalsReact.useSignalState(callback)
end

return usePreferredTextSizeLineBudget