local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local audioFocusManagement = game:GetEngineFeature("AudioFocusManagement")

local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)

local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local Service = if Enabled() then require(Chrome.Service) else nil
local Constants = require(Chrome.Integrations.Party.Constants)
local useIsVoiceFocused = CrossExperienceVoice.Hooks.useIsVoiceFocused
local useIsVoiceConnected = CrossExperienceVoice.Hooks.useIsVoiceConnected

local function PartyMicBinder()
	local isVoiceFocused = useIsVoiceFocused()
	local isVoiceConnected = useIsVoiceConnected()
	local result = React.useMemo(function()
		if Service then
			return Service:integrations()[Constants.TOGGLE_MIC_INTEGRATION_ID]
		end
		return nil
	end, {})

	React.useEffect(function()
		if result then
			if isVoiceConnected and (isVoiceFocused or not audioFocusManagement) then
				result.availability:available()
			else
				result.availability:unavailable()
			end
		end
	end, { isVoiceConnected, isVoiceFocused, result })

	return nil
end

return PartyMicBinder