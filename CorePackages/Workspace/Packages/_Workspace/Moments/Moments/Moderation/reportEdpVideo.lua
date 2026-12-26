local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local url = Http.Url.APIS_URL .. "post-moderation-api/v1/moderate/report-video"

local function reportEdpVideo(p, network)
	return HttpClient.asPromise(HttpClient.fetch({
		method = "POST",
		url = url,
		body = {
			feedItemId = p.data.targetIdStr,
			category = p.data.category,
			comment = p.data.comment,
		},
		analyticsKey = "moments.report-video",
		network = network,
		decode = function(p)
			return {
				ok = true,
				reportCode = if type(p) == "table" then p.reportCode else nil,
			}
		end,
	}))
end

return reportEdpVideo