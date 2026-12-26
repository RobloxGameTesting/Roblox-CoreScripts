local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Url = require(parent.Http).Url

return function(callback)
	local APIS_URL = Url.APIS_URL
	local text = `{APIS_URL}user-settings-api/v1/user-settings/settings-and-options`

	return callback(text, "GET")
end