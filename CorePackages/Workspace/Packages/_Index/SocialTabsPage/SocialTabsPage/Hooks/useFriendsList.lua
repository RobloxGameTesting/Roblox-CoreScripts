local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local NetworkingFriends = require(SocialTabsPage.Networking.NetworkingFriends)
local FindFriendsFromUserId = NetworkingFriends.FindFriendsFromUserId

local usePageSize = require(SocialTabsPage.Hooks.usePageSize)

local function mapPageItemsToFriends(pageItems)
	local mapped = Dash.map(pageItems, function(pageItem)
		return {
			id = tostring(pageItem.id),
			hasVerifiedBadge = pageItem.hasVerifiedBadge or false,
		}
	end)

	local result = {}
	for _, v in mapped do
		local id = tonumber(v.id)
		if id ~= nil and id > 0 then
			table.insert(result, v)
		end
	end
	return result
end

local function useFriendsList(p)
	local dispatch = useDispatch()
	local limit = usePageSize()
	local skip = p.skip == true or not p.targetUserId or p.targetUserId == ""

	local friends, setFriends = React.useState({})
	local loading, setLoading = React.useState(not skip)
	local err, setError = React.useState(nil)
	local state, setState = React.useState(nil)
	local ref = React.useRef(0)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(true)

	React.useEffect(function()
		return function()
			ref3.current = false
		end
	end, {})

	local callback = React.useCallback(function(p: string, kind: string?, current: number)
		local flag = not kind or kind == ""

		if flag then
			setLoading(true)
		end
		ref2.current = true
		setError(nil)

		dispatch(FindFriendsFromUserId.API(p, {
			limit = limit,
			cursor = if kind and kind ~= "" then kind else nil,
		}))
			:andThen(function(p)
				if ref.current ~= current or not ref3.current then
					ref2.current = false
					return
				end
				local responseBody = if p then p.responseBody else nil
				local pageItems = if responseBody then responseBody.PageItems else nil

				local nextCursor
				if responseBody and responseBody.NextCursor and responseBody.NextCursor ~= "" then
					nextCursor = responseBody.NextCursor
				end

				setState(nextCursor)

				if pageItems then
					local mappedPageItems = mapPageItemsToFriends(pageItems)
					if flag then
						setFriends(mappedPageItems)
					else
						setFriends(function(p)
							local clone = table.clone(p)
							for _, mappedPageItem in mappedPageItems do
								table.insert(clone, mappedPageItem)
							end
							return clone
						end)
					end
				elseif flag then
					setFriends({})
				end

				if flag then
					setLoading(false)
				end
				ref2.current = false
			end)
			:catch(function(err)
				if ref.current ~= current or not ref3.current then
					ref2.current = false
					return
				end
				setError(err)
				if flag then
					setLoading(false)
				end
				ref2.current = false
			end)
	end, { dispatch, limit })

	React.useEffect(function()
		if skip then
			return nil
		end

		ref.current += 1
		local current = ref.current
		setState(nil)
		setFriends({})
		callback(p.targetUserId, nil, current)

		return nil
	end, { skip, p.targetUserId, callback })

	local fetchMore = React.useCallback(function()
		if ref2.current or not state then
			return
		end
		callback(p.targetUserId, state, ref.current)
	end, { state, callback, p.targetUserId })

	local refresh = React.useCallback(function()
		ref.current += 1
		local current = ref.current
		setState(nil)
		setFriends({})
		callback(p.targetUserId, nil, current)
	end, { callback, p.targetUserId })

	return {
		friends = friends,
		loading = loading,
		hasMore = state ~= nil,

		fetchMore = fetchMore,
		refresh = refresh,
		error = err,
	}
end

return useFriendsList