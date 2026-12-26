local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local RoduxNetworking = require(parent.RoduxNetworking)
local httpRequest = LuaSocialLibrariesDeps.httpRequest
local RODUX_KEY = require(EditProfile.Common.Constants).RODUX_KEY

local maxRetryCount = game:DefineFastInt("EditProfileMaxHttpRetries", 5)

local networkImpl = httpRequest.config({
	requestFunction = function(p, p2, p3)
		return httpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
	maxRetryCount = maxRetryCount,
})

local config = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = networkImpl,
})

return config