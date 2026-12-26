local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local getPrivatePlaytestersStore = require(parent.DataHydration.PrivatePlaytesters).getPrivatePlaytestersStore
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local useBuildPageImpression = require(BuildExperience.Telemetry.useBuildPageImpression)
local FFlagBuildExperiencePageImpressions = require(BuildExperience.Flags.FFlagBuildExperiencePageImpressions)
local PrivateInvitesManagementView = require(script.Parent.PrivateInvitesManagementView)

local function usePrivateInvitesManagementViewModel(data)
	local privatePlaytestersStore = getPrivatePlaytestersStore(false)
	local fetchInvitedPlayers = React.useMemo(function()
		return privatePlaytestersStore.getAndFetchInvitedPlayers(data.universeId)
	end, { privatePlaytestersStore, data.universeId })
	local userIds = SignalsReact.useSignalState(fetchInvitedPlayers.players)
	local count = #userIds
	local MAX_INVITES = privatePlaytestersStore.MAX_INVITES
	local localization = useLocalization({
		count = {
			LocalizationStrings.PRIVATE_INVITES_COUNT,
			COUNT = count,
			MAX_INVITES = MAX_INVITES,
		},
		inviteButton = LocalizationStrings.PRIVATE_INVITES_INVITE_BUTTON,
		subtitle = {
			LocalizationStrings.PRIVATE_INVITES_SUBTITLE,
			MAX_INVITES = MAX_INVITES,
		},
		title = LocalizationStrings.PRIVATE_INVITES_TITLE,
	})
	local inviteButton = localization.inviteButton
	local localizationCount = localization.count
	local subtitle = localization.subtitle
	local title = localization.title
	local universeId = data.universeId

	local ref = React.useRef(false)
	React.useEffect(function()
		if ref.current then
			return
		end
		ref.current = true
		sendBuildExperienceEvent("PLAYTEST_MANAGEMENT_IMPRESSION", { universeId = universeId })
	end, { universeId })
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("invite-management", { universeId = universeId })
	end

	local removingUserIds, setRemovingUserIds = React.useState({})

	local onRemove = React.useCallback(function(key: number)
		setRemovingUserIds(function(p)
			local clone = table.clone(p)
			clone[key] = true
			return clone
		end)

		privatePlaytestersStore.removeInvite(universeId, key)
			:andThen(function()
				sendBuildExperienceEvent("PLAYTESTER_REMOVED", { universeId = universeId })
			end)
			:finally(function()
				setRemovingUserIds(function(p)
					local clone = table.clone(p)
					clone[key] = nil
					return clone
				end)
			end)
	end, { privatePlaytestersStore, universeId })

	local onOpenInvitePicker = React.useCallback(function()
		sendBuildExperienceEvent("ADD_TO_PLAYTEST_CLICK", { universeId = universeId }, { source = "management_page" })
		data.onOpenInvitePicker()
	end, { universeId, data.onOpenInvitePicker })

	return {
		title = title,
		countText = localizationCount,
		subtitle = subtitle,
		inviteButtonText = inviteButton,
		userIds = userIds,
		removingUserIds = removingUserIds,
		onRemove = onRemove,
		isInviteDisabled = MAX_INVITES <= count,
		onOpenInvitePicker = onOpenInvitePicker,
		layoutOrder = data.layoutOrder,
		testId = data.testId,
	}
end

return usePrivateInvitesManagementViewModel