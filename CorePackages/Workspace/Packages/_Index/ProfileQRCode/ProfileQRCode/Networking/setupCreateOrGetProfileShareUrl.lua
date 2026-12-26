local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local Http = require(parent.Http)

local function buildUrl(callback, _)
	return callback(Http.Url.APIS_URL .. "sharelinks")
		:path("v1")
		:path("get-or-create-link")
		:body({ linkType = "Profile" })
end
local function setupRequest(p)
	return p.POST(script.Name, buildUrl)
end

return {
	profileLinkType = "Profile",
	buildUrl = buildUrl,
	setupRequest = setupRequest,
}