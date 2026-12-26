local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent
local Url = require(parent.Http).Url

return function(callback)
	local text = string.format("%sv1/account-creation/metadata", Url.AUTH_URL)
	return callback(text, "GET", { maxRetryCount = 0 })
end