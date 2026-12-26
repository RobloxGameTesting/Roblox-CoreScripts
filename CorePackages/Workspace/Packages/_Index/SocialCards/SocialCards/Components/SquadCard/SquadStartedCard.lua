local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local Foundation = require(parent.Foundation)
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb
local ImagePile = require(parent.AppBlox).ImagePile
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useTokens = Foundation.Hooks.useTokens

local SquadJoinButton = require(parent.Squads.SquadJoinButton)
local SquadComponentAccessWrapper = require(parent.Squads.SquadComponentAccessWrapper)
local SquadButtonSourceEnum = require(parent.Squads.Enums).SquadButtonSourceEnum

local function SquadStartedCard(props)
	local navigation = useNavigation()
	local tokens = useTokens()
	local localization = useLocalization({
		manyPeopleActive = { "Feature.Squads.Description.ManyPeopleActive", userCount = #props.participantUserIds },
		onePersonActive = "Feature.Squads.Description.OnePersonActive",
		partyStarted = "Feature.Squads.Label.PartyStartedText",
	})

	local callback = React.useCallback(function(list)
		local images = {}
		for _, item in ipairs(list) do
			table.insert(images, {
				Image = getStandardSizeAvatarHeadShotRbxthumb(tostring(item)),
				BackgroundColor3 = tokens.Color.Surface.Surface_200.Color3:lerp(
					tokens.Color.ActionStandard.Background.Color3,
					1 - tokens.Color.ActionStandard.Background.Transparency
				),
			})
		end

		return React.createElement(ImagePile, {
			images = images,
			imageBorderColor = if tokens.Config.Theme.IsUIBlox == "true"
				then tokens.Color.Shift.Shift_200.Color3
				else tokens.Color.Surface.Surface_200.Color3,
		})
	end, {})

	return React.createElement(
		Foundation.View,
		{
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, tokens.Gap.Small),
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			padding = {
				bottom = UDim.new(0, tokens.Padding.Medium),
				left = UDim.new(0, tokens.Padding.Large),
				right = UDim.new(0, tokens.Padding.Large),
				top = UDim.new(0, tokens.Padding.Medium),
			},
			selection = { Selectable = true },
			tag = "bg-shift-200 radius-large",
		},
		{
			InfoContainer = React.createElement(Foundation.View, {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				layout = {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, tokens.Gap.Large),
					VerticalAlignment = Enum.VerticalAlignment.Center,
				},
				LayoutOrder = 1,
			}, {
				Thumbnail = if #props.participantUserIds > 0
					then React.createElement(Foundation.View, {
						Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
						LayoutOrder = 1,
					}, { callback(props.participantUserIds) })
					else nil,

				TextContainer = React.createElement(Foundation.View, {
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = if #props.participantUserIds > 0
						then UDim2.new(1, -tokens.Size.Size_1000 - tokens.Padding.Large, 0, 0)
						else UDim2.fromScale(1, 0),
					layout = {
						FillDirection = Enum.FillDirection.Vertical,
						Padding = UDim.new(0, tokens.Gap.XSmall),
						SortOrder = Enum.SortOrder.LayoutOrder,
					},
					LayoutOrder = 2,
				}, {
					Title = React.createElement(Foundation.Text, {
						AutomaticSize = Enum.AutomaticSize.XY,
						backgroundStyle = tokens.Color.None,
						fontStyle = tokens.Typography.TitleMedium,
						LayoutOrder = 1,
						Text = localization.partyStarted,
						textStyle = tokens.Color.Content.Emphasis,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}),
					Status = React.createElement(Foundation.Text, {
						AutomaticSize = Enum.AutomaticSize.XY,
						backgroundStyle = tokens.Color.None,
						fontStyle = tokens.Typography.LabelSmall,
						LayoutOrder = 2,
						Text = if #props.participantUserIds == 1
							then localization.onePersonActive
							else localization.manyPeopleActive,
						textStyle = tokens.Color.Content.Muted,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}),
				}),
			}),
			ActionButton = React.createElement(
				SquadComponentAccessWrapper,
				{ parentChannelId = props.conversationId },
				{
					React.createElement(SquadJoinButton, {
						conversationId = props.conversationId,
						isFullWidth = true,
						isInCard = true,
						layoutOrder = 3,
						onActivated = function()
							navigation.navigate("SquadLobby", { conversationId = props.conversationId })
						end,
						shouldAnimate = false,
						squadButtonSource = SquadButtonSourceEnum.PartyStartedCard,
						squadLocation = props.squadLocation,
					}),
				}
			),
		}
	)
end

return SquadStartedCard