local AuthCommon = script:FindFirstAncestor("AuthCommon")
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local parent = AuthCommon.Parent
local GetUserAppLaunchInfo = require(AuthCommon.Http.Requests.GetUserAppLaunchInfo)
local Promise = require(parent.Promise)
local AppStorageService = game:GetService("AppStorageService")

local function FetchAndStoreUserAppLaunchInfo(p)
	local _, v = Promise.new(function(resolve)
		GetUserAppLaunchInfo(p):andThen(function(p)
			if p and p.responseBody then
				local name = p.responseBody.name
				local id = tostring(p.responseBody.id)
				AppStorageUtilities.setIncompleteSignupUserId(id)
				AppStorageUtilities.setIncompleteSignupUsername(name)
				AppStorageService:Flush()
			end
			resolve(true)
		end):catch(function(_)
			resolve(false)
		end)
	end):await()
	return v
end

return FetchAndStoreUserAppLaunchInfo