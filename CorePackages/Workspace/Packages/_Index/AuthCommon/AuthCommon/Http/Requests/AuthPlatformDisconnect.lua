local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Http = require(parent.Http)
local getSingleSignOnUrls = require(AuthCommon.Utils.getSingleSignOnUrls)
local consoleAuthRequestWrapper = require(parent.Http).Utils.ConsoleAuthRequestWrapper
local Promise = require(parent.Promise)

return function(p)
	local singleSignOnUrls = getSingleSignOnUrls()
	local disconnect = singleSignOnUrls.disconnect
	if disconnect then
		return consoleAuthRequestWrapper(
			p,
			disconnect(),
			"POST",
			{ postBody = "", maxRetryCount = 0 }
		)
	end
	return Promise.reject({})
end