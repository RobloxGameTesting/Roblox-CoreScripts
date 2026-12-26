local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Url = require(parent.Http).Url

local function blockUser(callback, userId: string)
	local text = `{Url.APIS_URL}user-blocking-api/v1/users/{userId}/block-user`
	return callback(text, "POST")
end

local function unblockUser(callback, userId: string)
	local text = `{Url.APIS_URL}user-blocking-api/v1/users/{userId}/unblock-user`
	return callback(text, "POST")
end

local function isBlockedUser(callback, userId: string)
	local text = `{Url.APIS_URL}user-blocking-api/v1/users/{userId}/is-blocked`
	return callback(text, "GET")
end

return {
	blockUser = blockUser,
	unblockUser = unblockUser,
	isBlockedUser = isBlockedUser,
}