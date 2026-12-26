local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local RoactUtils = require(parent.RoactUtils)
local tutils = require(parent.tutils)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local Messages = require(ExpChat.installReducer.Messages)

local function useExpChatMessagesReducerSlice()
	local result = useSelector(function(p)
		return p.Messages
	end, tutils.shallowEqual)
	return result
end

return useExpChatMessagesReducerSlice