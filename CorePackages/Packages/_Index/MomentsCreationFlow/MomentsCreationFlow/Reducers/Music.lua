local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local Cryo = require(parent.Cryo)
local MomentsCommon = require(parent.MomentsCommon)
local Rodux = require(parent.Rodux)

local CreationFlowMusicInfoRetrieved = require(MomentsCreationFlow.Actions.CreationFlowMusicInfoRetrieved)

local v = {}

return Rodux.createReducer(v, {
	[CreationFlowMusicInfoRetrieved.name] = function(p, p2)
		return Cryo.Dictionary.union(p, p2.musicInfos)
	end,
})