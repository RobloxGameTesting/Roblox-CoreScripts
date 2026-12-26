local DeepLinkSource = require(script.Enums.DeepLinkSource)
local SettingsRoute = require(script.Enums.SettingsRoute)
local LinkingProtocolTypes = require(script.LinkingProtocolTypes)

return {
	LinkingProtocol = require(script.LinkingProtocol),
	AdConsentAttributionAdapter = require(script.AdConsentAttributionAdapter),
	readCachedAdConsentRegion = require(script.readCachedAdConsentRegion),
	Enums = require(script.Enums),
	["jest.config"] = script["jest.config"],
}