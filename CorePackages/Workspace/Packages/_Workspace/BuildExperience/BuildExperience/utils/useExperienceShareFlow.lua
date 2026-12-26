local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Logger = require(parent.Loggers).Logger

local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local GameConfigurationLabels = require(BuildExperience.utils.GameConfigurationLabels)
local sharePublishedExperience = require(BuildExperience.utils.sharePublishedExperience)
local useSharePublishedExperience = sharePublishedExperience.useSharePublishedExperience
local sharePrivateExperience = require(BuildExperience.utils.sharePrivateExperience)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperiencePrivateInvites = require(BuildExperience.Flags.FFlagBuildExperiencePrivateInvites)
local PrivacyType = UniverseConfiguration.PrivacyType

local signal = Signals.createSignal(nil)

local function useExperienceShareFlow(universeId: number?, p: number?)
	local sharePublishedExperience = useSharePublishedExperience(universeId)
	local result = React.useMemo(function()
		if universeId == nil then
			return signal
		end

		local universeConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore()
		return universeConfigurationStore.getAndFetchSummary(universeId).data
	end, { universeId })
	local signalState = SignalsReact.useSignalState(result)

	local activeDialog, setActiveDialog = React.useState("none")

	local hasShareError, setHasShareError = React.useState(false)

	local onCancelDialog = React.useCallback(function()
		setHasShareError(false)
		setActiveDialog("none")
	end, {})

	local callback = React.useCallback(function()
		if p ~= nil then
			sharePublishedExperience(p)
		end
	end, { p, sharePublishedExperience })

	local audience = React.useMemo(function()
		return GameConfigurationLabels.getAudience(signalState)
	end, { signalState })

	local onShare = React.useCallback(function()
		if audience == PrivacyType.Private then
			if FFlagBuildExperiencePrivateInvites then
				setActiveDialog("playtesters")

				if universeId ~= nil then
					sendBuildExperienceEvent("PLAYTEST_SHARE_DIALOG_IMPRESSION", { universeId = universeId })
				end
			end
		elseif audience == PrivacyType.FriendsOnly then
			setActiveDialog("friends")
		elseif audience == PrivacyType.Public then
			callback()
		end
	end, { audience, callback, universeId })

	local onConfirmFriends = React.useCallback(function()
		setActiveDialog("none")
		callback()
	end, { callback })

	local onConfirmPlaytesters = React.useCallback(function()
		if universeId == nil then
			return
		end
		sendBuildExperienceEvent("PLAYTEST_SHARE_CLICK", { universeId = universeId }, { source = "playtesters_dialog" })

		setHasShareError(false)
		sharePrivateExperience(universeId)
			:andThen(function()
				setActiveDialog("none")
			end)
			:catch(function(err)
				Logger:warning("useExperienceShareFlow: private share failed for universe {}: {}", universeId, err)
				setHasShareError(true)
			end)
	end, { universeId })

	return {
		onShare = onShare,
		audience = audience,
		activeDialog = activeDialog,
		hasShareError = hasShareError,
		onCancelDialog = onCancelDialog,
		onConfirmFriends = onConfirmFriends,
		onConfirmPlaytesters = onConfirmPlaytesters,
	}
end

return useExperienceShareFlow