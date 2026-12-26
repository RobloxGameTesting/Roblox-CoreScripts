local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local Responsive = require(parent.Responsive)

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local dependencies = require(Squads.dependencies)

local Foundation = dependencies.Foundation
local React = dependencies.React
local NetworkingSquads = dependencies.NetworkingSquads
local networkStatus = dependencies.RoduxNetworking.Enum.NetworkStatus
local useEffectOnce = dependencies.Hooks.useEffectOnce
local useDispatch = dependencies.Hooks.useDispatch
local useSelector = dependencies.Hooks.useSelector

local useTokens = Foundation.Hooks.useTokens
local useCurrentSquadSelector = dependencies.Hooks.useCurrentSquadSelector
local useLocalization = dependencies.Hooks.useLocalization

local reinviteToSquad = require(parent.SquadsCore.Thunks).reinviteToSquad
local EventNames = require(parent.SquadsCore.EventNames)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId

local AvatarGroup = Foundation.AvatarGroup
local AvatarGroupType = Foundation.Enums.AvatarGroupType
local InputSize = Foundation.Enums.InputSize

local NoResponseInviteAgainOrAddOthersEnum = require(Squads.Enums.NoResponseInviteAgainOrAddOthersEnum)
local SquadInvitePageNavSourceEnum = require(Squads.Enums.SquadInvitePageNavSourceEnum)

local function SquadLobbyUpsellCard(props)
	local dispatch = useDispatch()
	local tokens = useTokens()
	local col = Responsive.useBreakpointXOrSmaller(Responsive.Keys.XSmall)
	local breakpointYOrSmaller = Responsive.useBreakpointYOrSmaller(Responsive.Keys.XSmall)
	local localUserId = useLocalUserId()

	local localization = useLocalization({
		addOthers = "Feature.Squads.Action.AddOthers",
		upsellText = "Feature.Squads.Description.upsellInviteText",
		inviteText = "Feature.Squads.Action.Invite",
		inviteAgain = "Feature.Squads.Action.InviteAgain",
	})

	local currentSquadSelector = useCurrentSquadSelector()
	local parentChannelId = if currentSquadSelector and currentSquadSelector.parentChannelId
		then currentSquadSelector.parentChannelId
		else nil

	local squadId = useCurrentSquadId()

	local callback = React.useCallback(function(p)
		return NetworkingSquads.ReinviteToSquad.getStatus(p, { squadId = squadId })
	end, { squadId })
	local fetching = useSelector(callback)

	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local getConversationFromId = squadExternalContract.useGetConversationFromId(parentChannelId or "")

	local upsellLabel = React.useMemo(function()
		return React.createElement(Foundation.Text, {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			fontStyle = tokens.Typography.BodyLarge,
			LayoutOrder = 1,
			Text = localization.upsellText,
			textStyle = tokens.Color.Content.Default,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = true,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-upsell-card--label" or nil,
		})
	end, { tokens, localization.upsellText })

	local upsellFacepile = React.useMemo(function()
		local avatars = {}
		if getConversationFromId and getConversationFromId.participants then
			for _, participant in ipairs(getConversationFromId.participants) do
				if participant ~= localUserId then
					table.insert(avatars, participant)
				end
			end
		end

		if breakpointYOrSmaller or col then
			return nil
		end
		return (React.createElement(AvatarGroup, {
			avatars = avatars,
			size = InputSize.Medium,
			type = AvatarGroupType.Stacked,
			max = 4,
			imageBackgroundStyle = {
				Color3 = tokens.Color.OverMedia.OverMedia_300.Color3,
				Transparency = tokens.Color.OverMedia.OverMedia_300.Transparency,
			},
			imageBorderStyle = {
				Color = tokens.Color.Surface.Surface_0.Color3,
				Transparency = tokens.Color.Surface.Surface_0.Transparency,
			},
			layoutOrder = 0,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-upsell-card--facepile" or nil,
		}))
	end, { getConversationFromId and getConversationFromId.participants, localUserId, breakpointYOrSmaller, col })

	useEffectOnce(function()
		squadExternalContract.fireSquadAnalytics(EventNames.NoResponseInviteAgainOrAddOthers, {
			actionType = NoResponseInviteAgainOrAddOthersEnum.Impression,
			button = NoResponseInviteAgainOrAddOthersEnum.InviteAgain,
			conversationId = parentChannelId,
		})
		squadExternalContract.fireSquadAnalytics(EventNames.NoResponseInviteAgainOrAddOthers, {
			actionType = NoResponseInviteAgainOrAddOthersEnum.Impression,
			button = NoResponseInviteAgainOrAddOthersEnum.AddOthers,
			conversationId = parentChannelId,
		})
	end, parentChannelId)

	local onActivated = React.useCallback(function()
		dispatch(reinviteToSquad(squadId, squadExternalContract.setSquadPrompt))

		squadExternalContract.fireSquadAnalytics(EventNames.NoResponseInviteAgainOrAddOthers, {
			actionType = NoResponseInviteAgainOrAddOthersEnum.Click,
			button = NoResponseInviteAgainOrAddOthersEnum.InviteAgain,
			conversationId = parentChannelId,
		})
	end, { squadExternalContract.fireSquadAnalytics, parentChannelId })

	local onActivated2 = React.useCallback(
		function()
			squadExternalContract.fireSquadAnalytics(EventNames.NoResponseInviteAgainOrAddOthers, {
				actionType = NoResponseInviteAgainOrAddOthersEnum.Click,
				button = NoResponseInviteAgainOrAddOthersEnum.AddOthers,
				conversationId = parentChannelId,
			})
			squadExternalContract.fireSquadAnalytics(EventNames.SquadInvitePageNavSource, {
				inviteNavSource = SquadInvitePageNavSourceEnum.SquadLobbyUpsellCardClicked,
				parentChannelId = parentChannelId,
			})
			props.navigateToSquadInviteFriends()
		end,
		{
			parentChannelId,
			squadExternalContract.fireSquadAnalytics,
			props.navigateToSquadInviteFriends,
		}
	)

	local inviteAgainButton = React.useMemo(function()
		return React.createElement(Foundation.Button, {
			fillBehavior = Foundation.Enums.FillBehavior.Fill,
			isDisabled = fetching == networkStatus.Fetching,
			LayoutOrder = 1,
			onActivated = onActivated,
			text = localization.inviteAgain,
			size = Foundation.Enums.InputSize.Medium,
			variant = Foundation.Enums.ButtonVariant.Standard,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-upsell-card--invite-again-button"
				or nil,
		})
	end, {
		onActivated,
		localization.inviteAgain,
		fetching,
	})

	local addOthersButton = React.useMemo(function()
		return React.createElement(Foundation.Button, {
			fillBehavior = Foundation.Enums.FillBehavior.Fill,
			LayoutOrder = 2,
			onActivated = onActivated2,
			text = localization.addOthers,
			size = Foundation.Enums.ButtonSize.Medium,
			variant = Foundation.Enums.ButtonVariant.Standard,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-upsell-card--add-others-button" or nil,
		})
	end, { onActivated2, localization.addOthers })

	return React.createElement("Frame", {
		Size = props.size,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, {
		React.createElement(Foundation.View, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -2 * tokens.Stroke.Standard, 1, -2 * tokens.Stroke.Standard),
			cornerRadius = UDim.new(0, tokens.Radius.Medium),
			padding = tokens.Padding.XXLarge,
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(
					0,
					if breakpointYOrSmaller or col then tokens.Padding.Medium else tokens.Padding.XXLarge
				),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			},
			stroke = {
				Color = tokens.Color.Stroke.Default.Color3,
				Transparency = tokens.Color.Stroke.Default.Transparency,
				Thickness = tokens.Stroke.Standard,
			},
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-upsell-card" or nil,
		}, {
			UpsellInformation = React.createElement(
				Foundation.View,
				{ LayoutOrder = 1, tag = "size-full-0 gap-medium align-x-center auto-y col" },
				{
					UpsellFacepile = upsellFacepile,
					UpsellLabel = upsellLabel,
				}
			),
			Buttons = React.createElement(Foundation.View, {
				LayoutOrder = 2,
				tag = {
					["size-full-0 gap-small align-x-center flex-fill align-y-center auto-y"] = true,
					col = col,
					row = not col,
				},
			}, {
				InviteAgainButton = inviteAgainButton,
				AddOthersButton = addOthersButton,
			}),
		}),
	})
end

return SquadLobbyUpsellCard