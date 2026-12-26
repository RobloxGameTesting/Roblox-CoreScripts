local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local ConversationChannels = require(AppChat.Models.ConversationChannels)

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local List = require(parent.Cryo).List
local NetworkingFriends = require(AppChat.Http.NetworkingFriends)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local LuauPolyfill = require(parent.LuauPolyfill)
local clearTimeout = LuauPolyfill.clearTimeout
local setTimeout = LuauPolyfill.setTimeout

local isUserInConversation = require(script.Parent.isUserInConversation)
local Logger = require(script.Parent.Parent.Logger)

local function useDebouncedUserSearch(p)
	local dispatch = useDispatch()
	local localUserId = useLocalUserId()
	local ref = React.useRef(setTimeout(function() end, 250))
	local ref2 = React.useRef("")
	local state, setState = React.useState({})

	local callback = React.useCallback(function(query)
		dispatch(NetworkingFriends.SearchFriendsByQuery.API(localUserId, {
			query = query,
			limit = 20,
		}))
			:andThen(function(p2)
				local mapped = List.map(p2.responseBody.PageItems, function(pageItem)
					return tostring(pageItem.id)
				end)
				local v = p or { participants = {} }
				setState(Cryo.List.filter(mapped, function(p)
					return not isUserInConversation(p, v)
				end))
			end)
			:catch(function(err)
				Logger:error("Error searching friends:", err)
				setState({})
			end)
	end, { dispatch, localUserId, p })

	local callback2 = React.useCallback(function(current: string)
		clearTimeout(ref.current)
		ref2.current = current
		ref.current = setTimeout(function()
			if current ~= "" then
				callback(current)
			else
				setState({})
			end
		end, 250)
	end, { callback })

	React.useEffect(function()
		return function()
			clearTimeout(ref.current)
		end
	end, {})

	return state, callback2, ref2.current
end

return useDebouncedUserSearch