local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local Enums = require(EditProfile.Common.Enums)
local HttpService = game:GetService("HttpService")
local Url = Http.Url

local config = HttpRequest.config({
	requestFunction = function(p: string, p2, p3)
		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
})

local function validateUserDisplayName(p: string, userId: string)
	local text = string.format("%s/users/%s/display-names/validate", Url.USERS_URL, p)
	local text2 = string.format("%s?displayName=%s", text, HttpService:UrlEncode(userId))

	return config(text2, Enums.RequestMethods.GET)
		:andThen(function(p)
			return p.responseBody or {}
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

return validateUserDisplayName