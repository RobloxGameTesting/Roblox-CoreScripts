local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local getSduiApiStore = require(SduiSharedUtilities.getSduiApiStore)

local function useInputData(input: string, p: string?)
	local callback = React.useCallback(function(p2)
		local sduiApiStore = getSduiApiStore()
		sduiApiStore.getData(input).status(p2)

		local getInputData = sduiApiStore.getInputData
		if not getInputData then
			return nil
		end

		if p then
			local inputData = getInputData(input, p, p2)
			if inputData ~= nil then
				return inputData
			end
		end

		return getInputData(input, nil, p2)
	end, { input, p })

	return SignalsReact.useSignalState(callback)
end

return useInputData