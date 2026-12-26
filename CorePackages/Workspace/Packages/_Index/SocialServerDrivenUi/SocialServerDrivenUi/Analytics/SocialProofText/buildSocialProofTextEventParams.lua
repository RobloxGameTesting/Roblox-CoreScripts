local function toUserId(user): string? -- 1 equivalent call inferred from this helper
	local number = tonumber(if typeof(user) == "table" then user.userId or user.user_id else user)
	return if number then string.format("%d", number) else nil
end

local function buildSocialProofTextEventParams(data)
	if data.universeId == nil then
		return nil
	end

	local userIds = {}
	if typeof(data.users) == "table" then
		for _, user in data.users do
			local userId = toUserId(user) -- inferred equivalent call
			if userId then
				table.insert(userIds, userId)
			end
		end
	end

	local avatarMax = tonumber(data.avatarMax) or 2
	local list = { table.unpack(userIds, 1, math.min(avatarMax, #userIds)) }
	local totalConnections = tonumber(data.totalConnections) or #userIds

	return {
		universeId = tostring(data.universeId),
		placeId = if data.placeId ~= nil then tostring(data.placeId) else "",
		totalConnections = totalConnections,
		shownUserIds = table.concat(list, ","),
		shownUserCount = #list,
		namedUserId = userIds[1] or "",
		page = data.page or "",
	}
end

return buildSocialProofTextEventParams