local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local ExpChatShared = require(parent.ExpChatShared)
local fetchMessagePage = require(parent.AppChat.fetchMessagePage)
local fetchOlderMessages = require(parent.AppChat.fetchOlderMessages)
local GetConversationMessageListStore = require(parent.AppChat.GetConversationMessageListStore)

local FFlagFriendsChatPaginateOlderMessages = require(FriendsChat.Flags.FFlagFriendsChatPaginateOlderMessages)

local result = ExpChatShared.Logger:new(script.Name)

local function hasStartedPagination(p: string) -- 1 equivalent call inferred from this helper
	local metadata = GetConversationMessageListStore(false).getMetadata(p, false)
	return metadata ~= nil and (metadata.isLoading or metadata.nextPageCursor ~= nil or metadata.fetchedOldest)
end

local function useFetchNewestMessagePage(p: string, flag: boolean, flag2: boolean): boolean
	local state, setState = React.useState(nil)

	React.useEffect(function()
		if not flag then
			return
		end
		local flag3 = false

		local v
		if FFlagFriendsChatPaginateOlderMessages and not hasStartedPagination(p) then -- inferred equivalent call
			v = fetchOlderMessages(p)
		else
			v = fetchMessagePage(p, nil)
		end

		v:catch(function(err)
			if not flag3 then
				result:warning(`Failed to fetch conversation messages for {p}: {tostring(err)}`)
			end
		end)
			:finally(function()
				if not flag3 and flag2 then
					setState(p)
				end
			end)
		return function()
			flag3 = true
		end
	end, { p, flag, flag2 })

	return not flag or not flag2 or state == p
end

return useFetchNewestMessagePage