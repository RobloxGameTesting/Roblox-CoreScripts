local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

return game:DefineFastFlag("LuaAppVideoAutoplayElectOnNewCandidate", false)
	and require(parent.SharedFlags).FFlagLuaAppVideoAutoplayFeedElection