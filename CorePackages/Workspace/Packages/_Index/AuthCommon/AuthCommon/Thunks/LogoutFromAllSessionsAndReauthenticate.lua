local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Promise = require(parent.Promise)

local LogoutFromAllSessionsAndReauthenticateRequest = require(AuthCommon.Http.Requests.LogoutFromAllSessionsAndReauthenticateRequest)

return function(p)
	return LogoutFromAllSessionsAndReauthenticateRequest(p):andThen(function(p)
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