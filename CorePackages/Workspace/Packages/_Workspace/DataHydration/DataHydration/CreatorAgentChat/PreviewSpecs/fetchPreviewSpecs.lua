local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local resolveAcpUrl = require(script.Parent.Parent.Env.resolveAcpUrl)
local decodePreviewSpecs = require(script.Parent.decodePreviewSpecs)
local PreviewSpecsTypes = require(script.Parent.PreviewSpecsTypes)

local function getDefaultBaseUrl() -- 1 equivalent call inferred from this helper
	local sitetestNumber = resolveAcpUrl.resolveCreatorAgentAcp().sitetestNumber
	if sitetestNumber ~= nil then
		return `https://apis.sitetest{sitetestNumber}.robloxlabs.com`
	end
	return UrlBase.APIS
end

local function fetchPreviewSpecs(options)
	local options2 = options or {}
	local fetched = HttpClient.fetch({
		network = options2.network,
		method = "GET",
		url = (options2.baseUrl or getDefaultBaseUrl()) .. "/build-internal-dashboard-api/v1/preview-specs", -- inferred equivalent call
		analyticsKey = "build-preview-specs.get",
		retry = false,

		decode = decodePreviewSpecs,
	})
	return HttpClient.asPromise(fetched)
end

return fetchPreviewSpecs