local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local ExpChatShared = require(parent.ExpChatShared)
local Promise = require(parent.Promise)
local fetchOlderMessages = require(parent.AppChat.fetchOlderMessages)
local FIntAppChatGetAllMessagesDepth = require(parent.AppChat.FIntAppChatGetAllMessagesDepth)

local result = ExpChatShared.Logger:new(script.Name)

local function useFetchAllOlderMessages(p: string, flag: boolean): boolean
	local state, setState = React.useState(nil)

	React.useEffect(function()
		if not flag then
			return
		end
		local flag2 = false
		local function fetchFrom(n: number) -- 1 equivalent call inferred from this helper
			if flag2 or n >= FIntAppChatGetAllMessagesDepth then
				return Promise.resolve()
			end
			return fetchOlderMessages(p):andThen(function(p)
				if p.response == nil then
					return nil
				end
				return fetchFrom(n + 1)
			end)
		end

		fetchFrom(0):catch(function(err) -- inferred equivalent call
			if not flag2 then
				result:warning(`Failed to fetch older messages for {p}: {tostring(err)}`)
			end
		end)
			:finally(function()
				if not flag2 then
					setState(p)
				end
			end)
		return function()
			flag2 = true
		end
	end, { p, flag })

	return not flag or state == p
end

return useFetchAllOlderMessages