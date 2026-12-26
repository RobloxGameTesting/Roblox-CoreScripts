local CorePackages = game:GetService("CorePackages")

local MockId = require(script.Parent.Parent.MockId)
local PlayabilityStatusEnum = require(CorePackages.Workspace.Packages.DiscoveryTypes).PlayabilityStatusEnum

local ExperienceInfo = {}

function ExperienceInfo.mock()
	local v = {}

	v.universeId = MockId()
	v.name = ""
	v.rootPlaceId = MockId()
	v.isPlayable = true
	v.playabilityStatus = PlayabilityStatusEnum.Playable

	return v
end

function ExperienceInfo.fromGetPlayabilityStatus(data)
	local v = {}

	v.universeId = tostring(data.universeId)
	v.isPlayable = data.isPlayable
	v.playabilityStatus = data.playabilityStatus

	return v
end

function ExperienceInfo.fromGetExperienceInfo(data)
	return {
		universeId = tostring(data.id),
		rootPlaceId = tostring(data.rootPlaceId),
		name = data.name,
	}
end

return ExperienceInfo