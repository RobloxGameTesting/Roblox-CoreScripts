local AppChat = script:FindFirstAncestor("AppChat")

local FIntAppChatScrollToLatestThresholdPercent = require(AppChat.Flags.FIntAppChatScrollToLatestThresholdPercent)

local function isScrolledAwayFromLatest(p: number, p2: number, p3: number?): boolean
	if p2 <= 0 then
		return false
	end
	local clamped = math.max(0, p3 or FIntAppChatScrollToLatestThresholdPercent)
	return p > p2 * clamped / 100
end

return isScrolledAwayFromLatest