local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local LeaderboardStoreContext = require(parent.Common.LeaderboardStoreContext)

local function useLeaderboardStore()
	local leaderboardStore = React.useContext(LeaderboardStoreContext)
	return leaderboardStore
end

return useLeaderboardStore