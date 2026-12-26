local Achievements = script:FindFirstAncestor("Achievements")
local parent = Achievements.Parent

local Promise = require(parent.Promise)
local Dash = require(parent.Dash)
local MakeOmniRecommendationsRequest = require(parent.GraphQlShared).MakeOmniRecommendationsRequest

return function(p, _: number?)
	local omniRecommendationsRequest = MakeOmniRecommendationsRequest(p, "Home", "0", nil, nil, nil, {
		tostring(100000003),
	})
	return omniRecommendationsRequest:andThen(function(p)
		if p.responseBody == nil then
			return Promise.reject("Response has no body.")
		end

		local sorts = p.responseBody.sorts
		if not sorts then
			return Promise.reject("Response has no sorts.")
		end

		local v = {}
		for _, sort in pairs(sorts) do
			if sort.topicId == 100000003 then
				local recommendationList = sort.recommendationList
				if not recommendationList then
					return Promise.reject("No recommendation list found in sorts.")
				end

				v = recommendationList
				break
			end
		end

		local count = #v

		if not Dash.find(v, function(p)
			return p.contentId == game.GameId
		end) then
			count += 1
		end

		return Promise.resolve(count)
	end)
end