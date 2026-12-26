local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)

local getSduiFocusActivationStore = require(script.Parent.getSduiFocusActivationStore)

local function useSduiFocusActivation(name: string?, callback)
	React.useEffect(function()
		if name == nil or callback == nil then
			return
		end
		return getSduiFocusActivationStore().register(name, callback)
	end, { name, callback })
end

return useSduiFocusActivation