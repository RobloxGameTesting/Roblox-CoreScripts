local ContentProvider = game:GetService("ContentProvider")

local AcpProtocol = require(script.Parent.Parent.Acp.AcpProtocol)

local url = game:DefineFastString("MyStatsExperienceStatsBaseUrl", "")

local function buildRobloxlabsAcpUrl(sitetestNumber: number): string -- 1 equivalent call inferred from this helper
	return `https://apis.sitetest{sitetestNumber}.robloxlabs.com{AcpProtocol.ACP_PATH}`
end

local function parseSitetestRobloxlabsNumber(text: string): number? -- 2 equivalent calls inferred from this helper
	local result = string.match(text, "sitetest(%d+)%.robloxlabs%.com")
	if result == nil then
		return nil
	end
	return tonumber(result)
end

local function resolveCreatorAgentAcp()
	if typeof(url) == "string" and url ~= "" then
		return {
			url = url,
			gateway = "robloxlabs-v1",
			sitetestNumber = parseSitetestRobloxlabsNumber(url), -- inferred equivalent call
		}
	end

	local success, result = pcall(function()
		return ContentProvider.BaseUrl
	end)
	if success and typeof(result) == "string" then
		local sitetestNumber = parseSitetestRobloxlabsNumber(result) -- inferred equivalent call
		if sitetestNumber ~= nil then
			return {
				url = buildRobloxlabsAcpUrl(sitetestNumber), -- inferred equivalent call
				gateway = "robloxlabs-v1",
				sitetestNumber = sitetestNumber,
			}
		end
	end

	return {
		url = AcpProtocol.acpUrl(),
		gateway = "robloxlabs-v1",
		sitetestNumber = nil,
	}
end

local function resolveCreatorAgentAcpUrl()
	return resolveCreatorAgentAcp().url
end

return {
	resolveCreatorAgentAcp = resolveCreatorAgentAcp,
	resolveCreatorAgentAcpUrl = resolveCreatorAgentAcpUrl,
	parseSitetestRobloxlabsNumber = parseSitetestRobloxlabsNumber,
	buildRobloxlabsAcpUrl = buildRobloxlabsAcpUrl,
}