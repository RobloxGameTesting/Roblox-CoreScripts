local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local dependencies = require(Squads.dependencies)
local SquadButtonSourceEnum = require(Squads.Enums.SquadButtonSourceEnum)
local SquadButtonClickIntentionEnum = require(Squads.Enums.SquadButtonClickIntentionEnum)

local SharedFlags = require(parent.SharedFlags)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local Cryo = dependencies.Cryo
local createConversation = require(parent.SquadsCore.Thunks).createConversation
local leaveSquad = require(parent.SquadsCore.Thunks).leaveSquad
local React = dependencies.React

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId
local useCurrentSquadSelector = dependencies.Hooks.useCurrentSquadSelector
local useDispatch = dependencies.Hooks.useDispatch
local useLocalization = dependencies.Hooks.useLocalization
local useStore = dependencies.Hooks.useStore

local SquadInviteFriends = require(script.Parent.SquadInviteFriends)

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled

local EventNames = require(parent.SquadsCore.EventNames)

local function QuickStartSquadInviteFriendsContainer(props)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local dispatch = useDispatch()
	local store = useStore()

	local currentSquadSelector = useCurrentSquadSelector()
	local currentSquadParentChannelId = useCurrentSquadParentChannelId()
	local getConversationFromId = squadExternalContract.useGetConversationFromId(currentSquadParentChannelId)

	local v = not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or squadExternalContract.useIsChatEnabled()

	local localUserId = useLocalUserId()

	local localization = useLocalization({ startPartyText = "Feature.Squads.Action.Start" })

	local ref = React.useRef(false)

	local callback = React.useCallback(function(p)
		ref.current = true
		props.navigateIntoSquadLobby(p)
	end, { props.navigateIntoSquadLobby })

	local callback2 = React.useCallback(function(userIds)
		local conversationType = #userIds == 1 and "one_to_one" or "group"

		squadExternalContract.fireSquadAnalytics(EventNames.EnterSquadButtonPressed, {
			partyAttemptId = props.partyAttemptId,
			squadButtonSource = SquadButtonSourceEnum.PartyQuickStartButton,
			squadLocation = squadExternalContract.squadLocation,
			userIntention = SquadButtonClickIntentionEnum.Create,
		})

		dispatch(createConversation({
			conversationType = conversationType,
			userIds = userIds,
			source = "conversationCreatedFromPartyQuickStart",
			onSuccessCallback = function(p)
				callback(p)
			end,
			squadContext = squadExternalContract,
		}))
	end, {
		dispatch,
		props.partyAttemptId,
		props.navigateIntoSquadLobby,
		squadExternalContract.createConversation,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.squadLocation,
		squadExternalContract.fireSquadAnalytics,
		store,
	})

	local onMultiInvite = React.useCallback(function(p)
		local keys = Cryo.Dictionary.keys(p)

		if currentSquadSelector and getConversationFromId.type == "one_to_one" and #keys == 1 then
			local key = keys[1]
			local participants = getConversationFromId.participants

			for _, participant in ipairs(participants) do
				if participant == key then
					callback(currentSquadParentChannelId)
					return
				end
			end
		end

		if currentSquadSelector then
			dispatch(
				leaveSquad(
					SquadPromptType.JoinAnotherSquad,
					squadExternalContract.setSquadPrompt,
					function()
						callback2(keys)
					end,
					squadExternalContract.squadLocation,
					not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or v
				)
			)
		else
			callback2(keys)
		end
	end, {
		currentSquadSelector,
		dispatch,
		callback2,
		getConversationFromId,
		currentSquadParentChannelId,
		props.navigateIntoSquadLobby,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.squadLocation,
		if FFlagPartyDevAPIToRespectThirdPartySettingsEnabled then v else nil,
	})

	return React.createElement(SquadInviteFriends, {
		onMultiInvite = onMultiInvite,
		buttonText = localization.startPartyText,
		participants = if localUserId and localUserId ~= "" then { localUserId } else nil,
		partyStartedRef = ref,
		analyticsInfo = React.useMemo(function()
			return {
				partyAttemptId = props.partyAttemptId,
				selectionPageType = "QuickStartInvite",
			}
		end, { props.partyAttemptId }),
		onSelectedFriendsChanged = props.onSelectedFriendsChanged,
		shouldHideFooterButton = props.shouldHideFooterButton,
	})
end

return QuickStartSquadInviteFriendsContainer