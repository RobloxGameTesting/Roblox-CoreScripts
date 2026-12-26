local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local MomentsCommon = require(parent.MomentsCommon)
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(musicEdit)
	return { musicEdit = musicEdit }
end)