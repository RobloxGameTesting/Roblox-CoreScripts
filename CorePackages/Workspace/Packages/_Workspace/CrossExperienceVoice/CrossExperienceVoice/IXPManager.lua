local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")

local dependencies = require(CrossExperienceVoice.dependencies)

local SharedFlags = dependencies.SharedFlags
local experimentCacheManager = dependencies.ExperimentCacheManager.ExperimentCacheManager

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice

local defineFastString = game:DefineFastString("CrossExpVoiceIXPLayer", "Social.PartyVoice")
local defineFastString2 = game:DefineFastString("DebugCrossExpVoiceIXPLayer", "")

local partyVoiceVolume = game:GetEngineFeature("PartyVoiceVolume")

local IXPManager = {}
IXPManager.__index = IXPManager

local variants = {
	CrossExpVoiceDebugVariant_0 = { partyVoiceExp = false },
	CrossExpVoiceDebugVariant_1 = { partyVoiceExp = true },
}

function IXPManager.new()
	local self = {
		initialized = false,
		variant = {},
	}

	setmetatable(self, IXPManager)
	return self
end

function IXPManager:initialize()
	local layerVariables = experimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables ~= nil then
		self.initialized = true
		self.variant = table.clone(layerVariables)
	end

	if defineFastString2 ~= "None" then
		self.initialized = true
		self.variant = variants[defineFastString2] or self.variant
	end
end

function IXPManager:logLayerExposure()
	experimentCacheManager.default:logLayerExposure(defineFastString)
end

function IXPManager.getHasPartyVoiceVolume()
	return partyVoiceVolume and IXPManager.default.variant.partyVoiceExp
end

IXPManager.default = if GetFFlagEnableCrossExpVoice() then IXPManager.new() else nil

return IXPManager