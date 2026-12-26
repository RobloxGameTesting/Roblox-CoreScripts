local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)

local HttpService = game:GetService("HttpService")
local Url = Http.Url
local Enums = require(EditProfile.Common.Enums)

local config = HttpRequest.config({
	requestFunction = function(p: string, p2, p3)
		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
})

local function updateUserDisplayName(p: string, newDisplayName: string)
	local text = string.format("%s/users/%s/display-names", Url.USERS_URL, p)

	return config(text, Enums.RequestMethods.PATCH, {
		postBody = HttpService:JSONEncode({ newDisplayName = newDisplayName }),
	}):andThen(function(p)
		return p.responseBody and p.responseBody.displayName or newDisplayName
	end)
		:catch(function(err)
			if err then
				local state = {
					statusCode = err.StatusCode,
					errors = {},
				}
				if err.Body then
					local success, result = pcall(function()
						return HttpService:JSONDecode(err.Body)
					end)
					if success and result and result.errors then
						state.errors = result.errors
					end
				end
				return Promise.reject(state)
			end
			return Promise.reject(err)
		end)
end

return updateUserDisplayName