local TrustedFriendCandidates = script:FindFirstAncestor("TrustedFriendCandidates")
local parent = TrustedFriendCandidates.Parent

local ProfileInsightsStore = require(parent.DataHydration.ProfileInsights).ProfileInsightsStore

local function readCandidateProfileInsight(p: string)
	return ProfileInsightsStore.get().GetProfileInsight(p, { rankingStrategy = "tf_candidates" })
end

return readCandidateProfileInsight