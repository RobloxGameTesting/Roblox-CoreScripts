local GetFFlagEnableCurrencyTransferFlow = require(script.Parent.GetFFlagEnableCurrencyTransferFlow)

local defineFastFlag = game:DefineFastFlag("ProfilePlatformEnableCurrencyTransferV1", false)

return defineFastFlag and GetFFlagEnableCurrencyTransferFlow()