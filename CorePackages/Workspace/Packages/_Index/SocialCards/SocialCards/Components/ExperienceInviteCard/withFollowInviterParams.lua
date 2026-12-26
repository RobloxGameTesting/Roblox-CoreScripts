local InviteTypes = require(script.Parent.InviteTypes)

local function withFollowInviterParams(p, p2: string, p3: string?)
	if p3 == nil or p2 == p3 then
		return p
	end
	return {
		placeId = p.placeId,
		launchData = p.launchData,
		followUserId = p2,
		referredByPlayerId = p2,
	}
end

return withFollowInviterParams