local parent = script:FindFirstAncestor("DataHydration").Parent

local UrlBase = require(parent.UrlBuilder).UrlBase

local resolveAcpUrl = require(script.Parent.resolveAcpUrl)

local function resolveCasApiUrl(p: string)
	local sitetestNumber = resolveAcpUrl.resolveCreatorAgentAcp().sitetestNumber
	if sitetestNumber ~= nil then
		return `https://apis.sitetest{sitetestNumber}.robloxlabs.com{p}`
	end
	return UrlBase.APIS .. p
end

return resolveCasApiUrl