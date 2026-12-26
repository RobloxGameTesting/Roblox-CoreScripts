local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local getSduiApiStore = require(SduiSharedUtilities.getSduiApiStore)

local function useDataUpdatedTimestamp(p: string, p2: string?)
	local callback = React.useCallback(function(p3)
		local text = if p2 then `{p}_{p2}` else nil
		return getSduiApiStore().getDataUpdatedTimestamp(p, p3, text)
	end, { p, p2 })

	return SignalsReact.useSignalState(callback)
end

return useDataUpdatedTimestamp