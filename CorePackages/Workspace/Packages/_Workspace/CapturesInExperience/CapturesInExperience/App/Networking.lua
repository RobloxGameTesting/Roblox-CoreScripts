local Package = script.Parent.Parent
local parent = Package.Parent

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local Lumberyak = require(parent.Lumberyak)
local ContentSharingNetworking = require(parent.ContentSharingNetworking)
local ShareLinksNetworking = require(parent.ShareLinksNetworking)
local ShareLinksRodux = require(parent.ShareLinksRodux)
local FFlagCreateMomentsToast = require(Package.Flags.FFlagCreateMomentsToast)
local FFlagMomentsCaptureEndIxpEnabled = require(Package.Flags.FFlagMomentsCaptureEndIxpEnabled)

local httpRequest = LuaSocialLibrariesDeps.httpRequest
local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking

local Constants = require(Package.Constants)

local logger = Lumberyak.Logger.new(nil, Constants.LoggerKey)

local networkImpl = httpRequest.config({
	requestFunction = function(p, p2, p3)
		logger:debug(`Request: [ requestMethod = {p2}, url = {p} ]`)
		return httpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,

	maxRetryCount = game:DefineFastInt("CapturesMaxHttpRequestRetries", 2),
	maxWaitTime = game:DefineFastInt("CapturesMaxHttpRequestWaitTime", 8),
})

local roduxNetworking = RoduxNetworking.config({
	keyPath = "NetworkStatus",
	networkImpl = networkImpl,
})

return {
	RoduxNetworking = roduxNetworking,
	ContentSharingNetworking = if FFlagCreateMomentsToast or FFlagMomentsCaptureEndIxpEnabled
		then ContentSharingNetworking.config({ roduxNetworking = roduxNetworking })
		else nil,

	ShareLinksNetworking = ShareLinksNetworking.config({ roduxNetworking = roduxNetworking }),
	ShareLinksRodux = ShareLinksRodux.config({ keyPath = "ShareLinks" }),
}