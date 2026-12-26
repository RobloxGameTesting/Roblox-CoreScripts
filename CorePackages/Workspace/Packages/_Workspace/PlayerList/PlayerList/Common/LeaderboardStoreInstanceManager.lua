local parent = script.Parent
local parent2 = parent.Parent.Parent
local Signals = require(parent2.Signals)
local LeaderboardStore = require(parent2.LeaderboardStore)
local leaderboardStore = LeaderboardStore.createLeaderboardStore()

local signal, fn = Signals.createSignal(nil)

local LeaderboardStoreInstanceManager = {}

function LeaderboardStoreInstanceManager.createLeaderboardStoreInstance()
	fn(leaderboardStore())
end
LeaderboardStoreInstanceManager.getLeaderboardStoreInstance = signal
function LeaderboardStoreInstanceManager.cleanUpInstance()
	local result = signal(false)
	if result ~= nil then
		result.cleanUp()
		fn(nil)
	end
end

return LeaderboardStoreInstanceManager