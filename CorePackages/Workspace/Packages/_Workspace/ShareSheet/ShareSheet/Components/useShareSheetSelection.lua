local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local function useShareSheetSelection()
	local selectedConversationIds, setSelectedConversationIds = React.useState({})
	local onConversationActivated = React.useCallback(function(key: string)
		setSelectedConversationIds(
			function(p)
				local clone = table.clone(p)
				if clone[key] then
					clone[key] = nil
				else
					clone[key] = true
				end
				return clone
			end
		)
	end, {})
	local onSendActivated = React.useCallback(function()
		setSelectedConversationIds({})
	end, {})

	return {
		onConversationActivated = onConversationActivated,
		onSendActivated = onSendActivated,
		selectedConversationIds = selectedConversationIds,
	}
end

return useShareSheetSelection