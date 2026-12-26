local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)

local function createHistoryReplayReporter(data)
	local getHistoricalCount = data and data.getHistoricalCount
	local clock = data and data.clock or os.clock
	local fn = data and data.report or ExpChatShared.Analytics.reportHistoryReplayed
	local result = clock()
	local sum = 0

	return function(p: number)
		sum += p
		fn(
			sum,
			if getHistoricalCount then getHistoricalCount() else 0,
			math.round((clock() - result) * 1000)
		)
	end
end

return createHistoryReplayReporter