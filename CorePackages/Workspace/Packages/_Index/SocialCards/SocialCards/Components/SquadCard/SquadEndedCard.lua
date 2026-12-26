local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local SharedFlags = require(parent.SharedFlags)
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation

local leaveSquad = require(parent.SquadsCore.Thunks).leaveSquad
local SquadButtonClickIntentionEnum = require(parent.Squads.Enums).SquadButtonClickIntentionEnum
local SquadButtonSourceEnum = require(parent.Squads.Enums).SquadButtonSourceEnum

local EventNames = require(parent.SquadsCore.EventNames)
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType

local useTokens = Foundation.Hooks.useTokens

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled
local useCanAccessParty = require(parent.Squads.useCanAccessParty)

local function SquadEndedCard(props)
	local dispatch = useDispatch()
	local localization = useLocalization({
		partyEnded = "Feature.Squads.Label.PartyEndedText",
		tapToStartNewParty = "Feature.Squads.Action.TapToStartNewParty",
	})
	local navigation = useNavigation()
	local tokens = useTokens()

	local squadId = useCurrentSquadId()
	local currentSquadParentChannelId = useCurrentSquadParentChannelId()

	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local parentChannelHasGroupUp = squadExternalContract.useParentChannelHasGroupUp(props.conversationId)

	local canAccessParty = useCanAccessParty()
	local parentChannelHasSquadAccess = squadExternalContract.useParentChannelHasSquadAccess(props.conversationId)

	local v = canAccessParty and parentChannelHasSquadAccess

	local v2 = not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or squadExternalContract.useIsChatEnabled()

	local result = React.useMemo(function()
		return currentSquadParentChannelId == props.conversationId
	end, { currentSquadParentChannelId, props.conversationId })

	local userIntention = React.useMemo(function()
		if result then
			return SquadButtonClickIntentionEnum.View
		elseif parentChannelHasGroupUp then
			return SquadButtonClickIntentionEnum.Join
		end
		return SquadButtonClickIntentionEnum.Create
	end, { result, parentChannelHasGroupUp })

	local callback = React.useCallback(
		function()
			squadExternalContract.fireSquadAnalytics(EventNames.EnterSquadButtonPressed, {
				conversationId = props.conversationId,
				squadButtonSource = SquadButtonSourceEnum.PartyEndedCard,
				squadId = squadId,
				squadLocation = props.squadLocation,
				userIntention = userIntention,
			})
		end,
		{
			userIntention,
			squadId,
			props.conversationId,
			props.squadLocation,
			squadExternalContract.fireSquadAnalytics,
		}
	)

	return React.createElement(Foundation.View, {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		backgroundStyle = tokens.Color.Shift.Shift_200,
		cornerRadius = UDim.new(0, tokens.Radius.Large),
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, tokens.Gap.XSmall),
			SortOrder = Enum.SortOrder.LayoutOrder,
		},
		selection = { Selectable = true },
		onActivated = if v
			then function()
				callback()

				if squadId and props.conversationId ~= currentSquadParentChannelId then
					dispatch(
						leaveSquad(
							SquadPromptType.JoinAnotherSquad,
							squadExternalContract.setSquadPrompt,
							function()
								navigation.navigate("SquadLobby", { conversationId = props.conversationId })
							end,
							squadExternalContract.squadLocation,
							not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or v2
						)
					)
				else
					navigation.navigate("SquadLobby", { conversationId = props.conversationId })
				end
			end
			else nil,

		padding = {
			bottom = UDim.new(0, tokens.Padding.Medium),
			left = UDim.new(0, tokens.Padding.Large),
			right = UDim.new(0, tokens.Padding.Large),
			top = UDim.new(0, tokens.Padding.Medium),
		},
	}, {
		Title = React.createElement(Foundation.Text, {
			AutomaticSize = Enum.AutomaticSize.XY,
			backgroundStyle = tokens.Color.None,
			fontStyle = tokens.Typography.TitleMedium,
			LayoutOrder = 1,
			Text = localization.partyEnded,
			textStyle = tokens.Color.Content.Emphasis,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
		Status = if v
			then React.createElement(Foundation.Text, {
				AutomaticSize = Enum.AutomaticSize.XY,
				backgroundStyle = tokens.Color.None,
				fontStyle = tokens.Typography.LabelSmall,
				LayoutOrder = 2,
				Text = localization.tapToStartNewParty,
				textStyle = tokens.Color.Content.Muted,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			else nil,
	})
end

return SquadEndedCard