local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local Rodux = require(parent.Rodux)

local roduxFriendsTypes = require(FriendsRodux.roduxFriendsTypes)

local v = {
	count = nil,
	requestsById = nil,
	lastCursor = nil,
}

local function parkTrailingScores(p, list)
	local idSet = {}
	for _, item in ipairs(list) do
		idSet[tostring(item.id)] = true
	end

	local list2 = {}
	local requestsById = if p and p.requestsById then p.requestsById else {}
	for userId, score in pairs(requestsById) do
		if not idSet[userId] then
			table.insert(list2, { userId = userId, score = score })
		end
	end
	table.sort(list2, function(a, b)
		return a.score < b.score
	end)

	local result = {}
	for i, item in ipairs(list2) do
		result[item.userId] = #list + i
	end

	return result, #list2
end

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(p, p2)
			local v = 0
			local v2 = p
			if p2.queryArgs and p2.queryArgs.cursor == nil then
				local requestsById, v3 = parkTrailingScores(p, p2.responseBody.data)
				v2 = { requestsById = requestsById }
				v = v3
			end

			local count = v2.count or 0
			local requestsById = if v2.requestsById then v2.requestsById else {}

			local data = p2.responseBody.data
			local nextPageCursor = p2.responseBody.nextPageCursor

			if nextPageCursor == v2.lastCursor and nextPageCursor ~= nil then
				return v2
			end

			for i, v3 in ipairs(data) do
				local request = count + i
				if not requestsById[tostring(v3.id)] then
					requestsById[tostring(v3.id)] = request
				end
			end

			local count2 = count + #data
			count2 += v

			return {
				count = count2,
				lastCursor = nextPageCursor,
				requestsById = requestsById,
			}
		end,
	})
end