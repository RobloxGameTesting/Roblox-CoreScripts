local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local Http = require(parent.Http)

local function getAccounts(callback)
	local text = ("%s/users/authenticated/app-launch-info"):format(Http.Url.USERS_URL)
	return callback(text, "GET")
end

return getAccounts