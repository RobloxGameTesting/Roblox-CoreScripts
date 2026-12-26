local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Promise = require(parent.Promise)
local LogoutAllLoggedInUsersRequest = require(AuthCommon.Http.Requests.LogoutAllLoggedInUsersRequest)
local GetLoggedInUsersMetadataRequest = require(AuthCommon.Http.Requests.GetLoggedInUsersMetadataRequest)
local FFlagEnableLuaAccountSwitch = require(parent.SharedFlags).FFlagEnableLuaAccountSwitch
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local recordSignOut = require(AuthCommon.Utils.recordSignOut)

local function recordSignOutOnLogoutAll(a, b)
	local success, result = GetLoggedInUsersMetadataRequest(a, b):await()
	if success and result and result.responseBody and result.responseBody.logged_in_users_metadata then
		for _, value in ipairs(result.responseBody.logged_in_users_metadata) do
			pcall(function()
				recordSignOut(value, true)
			end)
		end
	end
end

return function(p, _: boolean)
	if not FFlagEnableLuaAccountSwitch then
		return Promise.resolve()
	end

	local accountBlob = AppStorageUtilities.getAccountBlob()

	pcall(recordSignOutOnLogoutAll, p, accountBlob)

	AppStorageUtilities.setAccountBlob("")
	AppStorageUtilities.flush()
	return LogoutAllLoggedInUsersRequest(p, accountBlob):andThen(function(p)
		return Promise.resolve(p.responseBody)
	end):catch(function(err)
		if err.data then
			return Promise.reject(err.data.errorCode)
		end
		if not err.StatusCode then
			return Promise.reject()
		end
		return Promise.reject({ err.StatusCode })
	end)
end