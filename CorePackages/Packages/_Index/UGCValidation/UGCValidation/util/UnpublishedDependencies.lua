local Package = script.Parent.Parent

local APIUtil = require(Package.util.APIUtil)
local Types = require(Package.util.Types)
local getFFlagUGCValidateDescendantIdsPublished = require(Package.flags.getFFlagUGCValidateDescendantIdsPublished)

local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local text = `https://apis.{APIUtil.getBaseDomain()}assets/rcc/v1/assets/`

local UnpublishedDependencies = {}

function UnpublishedDependencies.getLatestVersionNumber(value: string)
	local revisionId = HttpService:JSONDecode(HttpRbxApiService:GetAsyncFullUrl(text .. value)).revisionId
	return assert(tonumber(revisionId), `Unexpected revisionId {revisionId}`)
end

function UnpublishedDependencies.getVersion(p: string, p2: number?)
	local v = p2 or UnpublishedDependencies.getLatestVersionNumber(p)
	return HttpService:JSONDecode(HttpRbxApiService:GetAsyncFullUrl(`{text}{p}/versions/{v}`))
end

function UnpublishedDependencies.shouldReturnOnLoadFailure(data)
	return getFFlagUGCValidateDescendantIdsPublished()
		and data.universeId == nil
		and data.token == nil
		and not data.allowEditableInstances
end

return UnpublishedDependencies