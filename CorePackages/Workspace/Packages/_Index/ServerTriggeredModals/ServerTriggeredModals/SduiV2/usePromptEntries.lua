local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local PromptStyle = require(script.Parent.PromptStyle)
local PromptEntry = require(script.Parent.Types.PromptEntry)
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore

local function usePromptEntries(p: string, p2)
	local signalState = SignalsReact.useSignalState(getSduiApiStore().getData(p).data)

	return React.useMemo(function()
		local result = {}
		if not signalState then
			return result
		end

		for _, state in signalState do
			local category = state.category

			if p2 == nil or category == p2 then
				table.insert(result, {
					identifier = state.identifier,
					robloxComponentType = state.robloxComponentType,
					title = state.title,
					promptStyle = category,
					config = state.config,
				})
			end
		end

		return result
	end, { signalState, p2 })
end

return usePromptEntries