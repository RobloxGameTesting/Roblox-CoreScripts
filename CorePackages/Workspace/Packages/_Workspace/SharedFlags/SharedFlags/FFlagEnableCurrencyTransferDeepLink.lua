local GetFFlagEnableCurrencyTransferFlow = require(script.Parent.GetFFlagEnableCurrencyTransferFlow)

local defineFastFlag = game:DefineFastFlag("EnableCurrencyTransferDeepLink", false)

return defineFastFlag and GetFFlagEnableCurrencyTransferFlow()