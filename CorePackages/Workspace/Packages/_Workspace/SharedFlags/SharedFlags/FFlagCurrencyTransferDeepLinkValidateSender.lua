local FFlagEnableCurrencyTransferDeepLink = require(script.Parent.FFlagEnableCurrencyTransferDeepLink)

local defineFastFlag = game:DefineFastFlag("CurrencyTransferDeepLinkValidateSender", false)

return defineFastFlag and FFlagEnableCurrencyTransferDeepLink