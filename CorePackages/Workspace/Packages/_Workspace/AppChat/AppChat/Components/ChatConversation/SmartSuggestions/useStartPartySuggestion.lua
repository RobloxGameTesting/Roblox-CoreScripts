local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local EventNames = require(parent.SquadsCore.EventNames)
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId
local SquadButtonClickIntentionEnum = require(parent.Squads.Enums).SquadButtonClickIntentionEnum
local SquadButtonSourceEnum = require(parent.Squads.Enums).SquadButtonSourceEnum

local EnumScreens = require(AppChat.EnumScreens)

local function useStartPartySuggestion(p: string, flag: boolean)
	local navigation = useNavigation()
	local currentSquadId = useCurrentSquadId()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local fireSquadAnalytics = squadExternalContract.fireSquadAnalytics
	local parentChannelHasGroupUp = squadExternalContract.useParentChannelHasGroupUp(p)
	local squadLocation = squadExternalContract.squadLocation
	local canStartParty = flag and currentSquadId == nil

	local startParty = React.useCallback(
		function(conversationId: string)
			if not canStartParty then
				return
			end

			fireSquadAnalytics(EventNames.EnterSquadButtonPressed, {
				conversationId = conversationId,
				squadButtonSource = SquadButtonSourceEnum.ChatConversationSmartSuggestion,
				squadLocation = squadLocation,
				userIntention = if parentChannelHasGroupUp
					then SquadButtonClickIntentionEnum.Join
					else SquadButtonClickIntentionEnum.Create,
			})
			navigation.navigate(EnumScreens.SquadLobby, { conversationId = conversationId })
		end,
		{
			canStartParty,
			fireSquadAnalytics,
			parentChannelHasGroupUp,
			navigation,
			squadLocation,
		}
	)

	return {
		canStartParty = canStartParty,
		startParty = startParty,
	}
end

return useStartPartySuggestion