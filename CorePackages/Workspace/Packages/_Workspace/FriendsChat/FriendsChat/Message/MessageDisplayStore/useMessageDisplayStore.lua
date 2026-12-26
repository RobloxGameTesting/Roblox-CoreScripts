local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local createMessageDisplayStore = require(script.Parent.createMessageDisplayStore)

local function useMessageDisplayStore(name, p: string?)
	return React.useMemo(function()
		return createMessageDisplayStore(name, p)
	end, { name, p })
end

return useMessageDisplayStore