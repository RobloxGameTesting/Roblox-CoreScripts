local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local httpRequest = LuaSocialLibrariesDeps.httpRequest
local maxRetryCount = game:DefineFastInt("TrustedContactsHttpRetryCount", 3)

local config = httpRequest.config({
	requestFunction = function(p, p2, p3)
		return httpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
	maxRetryCount = maxRetryCount,
})

return config