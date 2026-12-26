local PioneerUtils = script:FindFirstAncestor("PioneerUtils")
local parent = PioneerUtils.Parent

local GetFStringPioneerLaunchPlaceId = require(parent.SharedFlags).GetFStringPioneerLaunchPlaceId

local pioneerDataModelApi = game:GetEngineFeature("PioneerDataModelApi")

local PioneerInfo = {}

function PioneerInfo.isPioneerApp(): boolean
	if not pioneerDataModelApi then
		return false
	end

	return game:IsPioneerApp() == true
end

function PioneerInfo.getPioneerSource()
	if not pioneerDataModelApi then
		return nil
	end

	return game:GetPioneerSource()
end

function PioneerInfo.isDaveyBazooka()
	local success, result = pcall(function()
		return PioneerInfo.getPioneerSource() == Enum.PioneerSource.DaveyBazooka
	end)
	return success and result
end

function PioneerInfo.getPioneerRootPlaceId()
	local fStringPioneerLaunchPlaceId = GetFStringPioneerLaunchPlaceId()
	if fStringPioneerLaunchPlaceId then
		return fStringPioneerLaunchPlaceId
	end

	if not pioneerDataModelApi then
		return nil
	end

	local pioneerRootPlaceId = game:GetPioneerRootPlaceId()
	if type(pioneerRootPlaceId) ~= "number" or pioneerRootPlaceId <= 0 then
		return nil
	end

	return pioneerRootPlaceId
end

return PioneerInfo