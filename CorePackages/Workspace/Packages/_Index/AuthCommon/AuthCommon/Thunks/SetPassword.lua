local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local function getChangePasswordUrl(): string -- 1 equivalent call inferred from this helper
	return string.format("%sv2/user/passwords/change", Url.AUTH_URL)
end

return function(callback, newPassword)
	local postBody = HttpService:JSONEncode({ currentPassword = nil, newPassword = newPassword })
	return callback(getChangePasswordUrl(), "POST", { postBody = postBody }):andThen(function(p) -- inferred equivalent call
		return Promise.resolve(p)
	end, function(err)
		return Promise.reject(err)
	end)
end