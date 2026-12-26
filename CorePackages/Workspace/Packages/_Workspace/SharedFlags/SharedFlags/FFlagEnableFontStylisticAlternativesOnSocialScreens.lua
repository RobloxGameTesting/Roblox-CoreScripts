local GetFFlagLuaAppEnableOpenTypeSupport = require(script.Parent.GetFFlagLuaAppEnableOpenTypeSupport)

local defineFastFlag = game:DefineFastFlag("FFlagEnableFontStylisticAlternativesOnSocialScreens", false)

return defineFastFlag and GetFFlagLuaAppEnableOpenTypeSupport()