local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local httpRequest = LuaSocialLibrariesDeps.httpRequest
local maxRetryCount = game:DefineFastInt("UserSearchHttpRetryCount", 3)

local defineFastFlag = game:DefineFastFlag("MigrateUserSearchHttpRequestToRequestInternal", false)

local config = httpRequest.config({
	requestFunction = function(p, p2, p3)
		if defineFastFlag then
			return httpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end
		return httpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
	maxRetryCount = maxRetryCount,
})

return config