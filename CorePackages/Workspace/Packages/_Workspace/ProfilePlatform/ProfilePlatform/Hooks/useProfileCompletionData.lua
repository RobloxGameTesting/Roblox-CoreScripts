local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local Enums = require(ProfilePlatform.Common.Enums)

local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local createProfileCompletionPromptsConfig = ProfilePlatformCommon.Utils.createProfileCompletionPromptsConfig

local ServerTriggeredModals = require(parent.ServerTriggeredModals)

local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local fetchPrompts = ServerTriggeredModals.fetchPrompts

local function useProfileCompletionData()
	local profileCompletionPromptsConfig = React.useMemo(function()
		return createProfileCompletionPromptsConfig()
	end, {})

	React.useEffect(function()
		fetchPrompts(profileCompletionPromptsConfig, true)
	end, { profileCompletionPromptsConfig })

	local callback = React.useCallback(function()
		fetchPrompts(createProfileCompletionPromptsConfig(), true)
	end, {})

	local callback2 = React.useCallback(function(p)
		local data = getSduiApiStore().getData(Enums.Components.ProfileCompletion).data(p)
		if not data then
			return nil
		end

		local config
		local maxDataUpdatedTimestamp = 0
		for _, v in data do
			if v and v.config then
				local dataUpdatedTimestamp = v.dataUpdatedTimestamp or 0
				if not config or dataUpdatedTimestamp > maxDataUpdatedTimestamp then
					config = v.config
					maxDataUpdatedTimestamp = dataUpdatedTimestamp
				end
			end
		end
		return config
	end, {})

	local signalState = SignalsReact.useSignalState(callback2)

	return signalState, callback
end

return useProfileCompletionData