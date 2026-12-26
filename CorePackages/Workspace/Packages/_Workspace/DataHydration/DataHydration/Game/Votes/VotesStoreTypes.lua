local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local t = require(parent.t)
local Signals = require(parent.Signals)

local interface = t.interface({
	id = t.number,
	upVotes = t.number,
	downVotes = t.number,
})

local votesResponseValidator = t.interface({ data = t.array(interface) })

local userVoteResponseValidator = t.interface({
	userVote = t.optional(t.boolean),
	canVote = t.boolean,
	reasonForNotVoteable = t.optional(t.string),
})
return {
	votesResponseValidator = votesResponseValidator,
	userVoteResponseValidator = userVoteResponseValidator,
	ReasonNotVoteable = {
		PlayGame = "PlayGame",
		FloodCheckThresholdMet = "FloodCheckThresholdMet",
		AssetNotVoteable = "AssetNotVoteable",
	},
	PLAY_GAME_ERROR_CODE = 6,
}