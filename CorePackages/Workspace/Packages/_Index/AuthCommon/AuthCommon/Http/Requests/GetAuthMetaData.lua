local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Url = require(parent.Http).Url

return function(callback)
	local text = string.format("%sv2/metadata", Url.AUTH_URL)
	return callback(text, "GET")
end