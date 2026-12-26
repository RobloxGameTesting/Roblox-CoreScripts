game:DefineFastFlag("InternationalNamesEnabledForAll", false)

local defineFastString = game:DefineFastString("InternationalNamesIXPLayer", "Social.InternationalDisplayName")

local defineFastString2 = game:DefineFastString("InternationalNamesIXPExperimentDefinition", "enableInternationalNames")

local IXPService = game:GetService("IXPService")

local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local RoactAppExperiment = require(parent.RoactAppExperiment)
local useUserExperiment = RoactAppExperiment.useUserExperiment

local function internationalNamesEnabledForAll() -- 1 equivalent call inferred from this helper
	return game:GetFastFlag("InternationalNamesEnabledForAll")
end

local function isExperimentEnabled(options)
	options = options or {}
	local option = options[defineFastString] or {}

	return option[defineFastString2] == true or internationalNamesEnabledForAll() -- inferred equivalent call
end

local InternationalNamesIXP = {}
InternationalNamesIXP.FFlagIsExperimentEnabled = isExperimentEnabled
function InternationalNamesIXP.useIsExperimentEnabled(p)
	p = p or { isExposureEnabled = false }
	return useUserExperiment({ defineFastString }, isExperimentEnabled, p.isExposureEnabled)
end
function InternationalNamesIXP.logExposure()
	IXPService:LogUserLayerExposure(defineFastString)
end

return InternationalNamesIXP