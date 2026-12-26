local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)

local text = Http.Url.APIS_URL .. "content-captures-api/v2/moments/"

local function deleteMoment(kind: string?, network)
	if kind == nil or kind == "" then
		return Promise.reject("feedItemId is required to delete a Moment")
	end
	local text2 = "by-feed-item/" .. kind

	return HttpClient.asPromise(HttpClient.fetch({
		method = "DELETE",
		url = text .. text2,
		analyticsKey = "moments.delete-moment",
		network = network,
		decode = function(_)
			return { ok = true }
		end,
	}))
end

return deleteMoment