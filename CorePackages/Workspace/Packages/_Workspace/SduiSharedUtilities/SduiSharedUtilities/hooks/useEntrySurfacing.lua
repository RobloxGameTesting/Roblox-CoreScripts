local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local getSduiApiStore = require(SduiSharedUtilities.getSduiApiStore)

local function useEntrySurfacing(p: string, p2: string?, key: string)
	local callback = React.useCallback(function(p3)
		local text = if p2 then `{p}_{p2}` else nil
		local entrySurfacing = getSduiApiStore().getEntrySurfacing(p, text, p3)
		return entrySurfacing and entrySurfacing[key]
	end, { p, p2, key })

	return SignalsReact.useSignalState(callback)
end

return useEntrySurfacing