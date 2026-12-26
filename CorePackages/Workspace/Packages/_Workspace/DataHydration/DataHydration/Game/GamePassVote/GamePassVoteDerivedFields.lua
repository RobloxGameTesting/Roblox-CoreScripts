local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local GamePassVoteStoreTypes = require(script.Parent.GamePassVoteStoreTypes)
local VotesUtils = require(DataHydration.Game.Votes.VotesUtils)

local function calculateDerivedField(kind: string, data, _)
	if data == nil then
		return nil
	end

	if kind == "total_up_votes" then
		return data.totalUpVotes
	elseif kind == "total_down_votes" then
		return data.totalDownVotes
	elseif kind == "user_vote" then
		return data.userVote
	elseif kind == "rating_text" then
		return VotesUtils.getRatingDisplayText({
			upVotes = data.totalUpVotes,
			downVotes = data.totalDownVotes,
			rating = VotesUtils.calculateRating(data.totalUpVotes, data.totalDownVotes),
		})
	end
	return nil
end

return { calculateDerivedField = calculateDerivedField }