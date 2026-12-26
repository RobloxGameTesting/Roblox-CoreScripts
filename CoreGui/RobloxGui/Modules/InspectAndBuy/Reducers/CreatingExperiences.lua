local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)
local parent = script.Parent.Parent
local SetExperienceInfo = require(parent.Actions.SetExperienceInfo)

return Rodux.createReducer({}, {
	[SetExperienceInfo.name] = function(byUniverseId, p)
		local experienceInfo = p.experienceInfo
		local universeId = experienceInfo.universeId
		assert(universeId ~= nil, "Expected a universe id when setting an experiences's information.")

		local v = byUniverseId[universeId] or {}
		local joined = Cryo.Dictionary.join(v, experienceInfo)
		return Cryo.Dictionary.join(byUniverseId, { [universeId] = joined })
	end,
})