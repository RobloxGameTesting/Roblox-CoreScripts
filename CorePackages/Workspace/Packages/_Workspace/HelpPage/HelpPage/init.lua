local HelpReactView = require(script.HelpReactView)
local Constants = require(script.Constants)

return {
	HelpReactView = HelpReactView,
	Constants = Constants,
	Flags = {
		FFlagRefactorHelpPage = require(script.Flags.FFlagRefactorHelpPage),
		FFlagHelpPageMountVR = require(script.Flags.FFlagHelpPageMountVR),
		FFlagHelpPageIXPExposure = require(script.Flags.FFlagHelpPageIXPExposure),
		FFlagHelpPageCCL = require(script.Flags.FFlagHelpPageCCL),
		FFlagHelpPageGamepadScroll = require(script.Flags.FFlagHelpPageGamepadScroll),
		FStringHelpPageIXPLayer = require(script.Flags.FStringHelpPageIXPLayer),
	},
	["jest.config"] = script["jest.config"],
}