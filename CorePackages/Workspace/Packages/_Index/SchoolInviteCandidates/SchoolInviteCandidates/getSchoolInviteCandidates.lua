local parent = script.Parent
local parent2 = parent.Parent

local HttpClient = require(parent2.HttpClient)
local UrlBase = require(parent2.UrlBuilder).UrlBase

local Types = require(parent.Types)

local url = `{UrlBase.APIS}/school-verification-api/v1/school-verification/invite-candidates`

local function getSchoolInviteCandidates(network)
	local fetched = HttpClient.fetch({
		method = "GET",
		url = url,
		analyticsKey = "school-verification.get-invite-candidates",
		network = network,
		decode = function(p)
			if type(p) ~= "table" then
				error("invite-candidates response is not an object")
			end
			local result = {}
			for _, v in p.data do
				table.insert(result, { userId = tostring(v.userId), invited = v.invited })
			end
			return result
		end,
	})

	return HttpClient.asPromise(fetched)
end

return getSchoolInviteCandidates