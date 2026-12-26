local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local PostUsernameSuggestions = require(AuthSignup.Requests.PostUsernameSuggestions)

local Promise = require(parent.Promise)

local StatusCodes = require(parent.Http).StatusCodes

local function suggestUsernames(p, p2, p3, _)
	return PostUsernameSuggestions(p, p2, p3):andThen(function(p)
		if p == nil or p.responseBody == nil then
			return Promise.reject()
		end
		local didGenerateNewUsername = p.responseBody.didGenerateNewUsername
		local suggestedUsernames = p.responseBody.suggestedUsernames
		return Promise.resolve({
			shouldUpdateState = true,
			didGenerate = didGenerateNewUsername,
			suggestions = suggestedUsernames,
		})
	end, function(err)
		local statusCode = err.StatusCode

		return Promise.resolve({
			shouldUpdateState = statusCode ~= StatusCodes.TOO_MANY_REQUESTS,
			didGenerate = false,
			suggestions = {},
		})
	end)
end

return { suggestUsernames = suggestUsernames }