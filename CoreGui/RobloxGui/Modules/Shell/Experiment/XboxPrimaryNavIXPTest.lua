local CorePackages = game:GetService("CorePackages")
local AppUserLayers = require(CorePackages.Workspace.Packages.ExperimentLayers).AppUserLayers
local makeExperiment = require(script.Parent.makeExperiment)
local defineFastFlag = game:DefineFastFlag("XboxPrimaryNavABIXPEnabled", false)
local defineFastFlag2 = game:DefineFastFlag("XboxPrimaryNavABIXPEnrolledForAll", false)

local defineFastString = game:DefineFastString("XboxPrimaryNavABIXPVariable", "tenFootPrimaryNavEnabled")

local v = {}

local function setExperimentState(experimentState)
	v = experimentState
end

local function isEnrolledForAll() -- 2 equivalent calls inferred from this helper
	return defineFastFlag2
end

local function isEnabled() -- 1 equivalent call inferred from this helper
	return isEnrolledForAll() or defineFastFlag -- inferred equivalent call
end

local function isUserEnrolled()
	if isEnrolledForAll() then -- inferred equivalent call
		return true
	elseif not isEnabled() then -- inferred equivalent call
		return false
	end

	local v2 = v[AppUserLayers.XboxClassicUILayer] or {}
	return v2[defineFastString] or false
end

local experiment = makeExperiment(
	"OnUserLayerLoadingStatusChanged",
	"GetUserLayerLoadingStatus",
	"GetUserLayerVariables",
	"LogUserLayerExposure",
	"GetUserStatusForLayer"
)

return {
	isEnabled = isEnabled,
	isEnrolledForAll = isEnrolledForAll,
	isUserEnrolled = isUserEnrolled,
	layer = AppUserLayers.XboxClassicUILayer,
	experiment = experiment,
	setExperimentState = setExperimentState,
}