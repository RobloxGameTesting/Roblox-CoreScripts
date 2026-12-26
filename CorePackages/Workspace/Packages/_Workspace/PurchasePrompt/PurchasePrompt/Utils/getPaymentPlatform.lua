local Package = script.Parent.Parent

local getPaymentFromPlatform = require(Package.Utils.getPaymentFromPlatform)
local getPaymentFromPlatformLegacy = require(Package.Utils.getPaymentFromPlatformLegacy)
local getHasAmazonUserAgent = require(Package.Utils.getHasAmazonUserAgent)
local getHasQuestUserAgent = require(Package.Utils.getHasQuestUserAgent)
local GetFFlagEnableLuobuInGameUpsell = require(Package.Flags.GetFFlagEnableLuobuInGameUpsell)

return function(p)
	local hasAmazonUserAgent = getHasAmazonUserAgent()
	local fFlagEnableLuobuInGameUpsell = GetFFlagEnableLuobuInGameUpsell()
	local hasQuestUserAgent = getHasQuestUserAgent()
	return getPaymentFromPlatform(p, fFlagEnableLuobuInGameUpsell, hasAmazonUserAgent, hasQuestUserAgent)
end