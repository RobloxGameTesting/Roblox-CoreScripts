local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpService = game:GetService("HttpService")

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local url = UrlBase.APIS .. "/sharelinks/v1/get-or-create-link"

local function decodeShareLink(p)
	if type(p) == "table" and type(p.shortUrl) == "string" then
		return p.shortUrl
	end
	return nil
end

local function createExperienceShareLink(universeId: number, retry: boolean?)
	local fetched = fetch({
		method = "POST",
		url = url,
		body = {
			linkType = "ExperienceDetails",

			data = HttpService:JSONEncode({ universeId = tostring(universeId) }),
		},
		analyticsKey = "build-experience.create-private-share-link",
		decode = decodeShareLink,
		retry = retry,
	})
	return asPromise(fetched)
end

return createExperienceShareLink