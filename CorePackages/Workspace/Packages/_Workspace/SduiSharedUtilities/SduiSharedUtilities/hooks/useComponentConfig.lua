local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiApiStore = require(SduiSharedUtilities.getSduiApiStore)

local FFlagSduiSignalStateNoStaleRead = require(parent.SharedFlags).FFlagSduiSignalStateNoStaleRead

local function useComponentConfig(p: string, p2: string?)
	local callback = React.useCallback(function(p3)
		local text = if p2 then `{p}_{p2}` else nil

		return getSduiApiStore().getRootConfig(p, p3, text)
	end, { p, p2 })

	if FFlagSduiSignalStateNoStaleRead then
		return SduiCoreSystem.useCurrentSignalState(callback)
	end
	return SignalsReact.useSignalState(callback)
end

return useComponentConfig