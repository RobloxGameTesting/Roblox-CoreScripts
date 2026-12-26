local Package = script.Parent.Parent.Parent.Parent
local dependencies = require(Package.dependencies)

local t = dependencies.t
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local withLocalization = dependencies.withLocalization

local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local withStyle = UIBlox.Style.withStyle
local TextKeys = require(Package.Common.TextKeys)
local Dash = dependencies.Dash
local Foundation = dependencies.Foundation
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local FFlagFontFaceSocialFriends = dependencies.FFlagFontFaceSocialFriends

local ContactsImporterOverlay = Roact.PureComponent:extend("ContactsImporterOverlay")

ContactsImporterOverlay.validateProps = t.strictInterface({
	screenSize = t.Vector2,
	onCloseClicked = Dash.isCallable,
	onConnectContacts = Dash.isCallable,
	onLearnMoreClick = Dash.isCallable,
	onAddFriendsActivated = Dash.isCallable,
	isFromAddFriendsPage = t.boolean,
	isFromSignup = t.optional(t.boolean),
})

function ContactsImporterOverlay:render()
	return withLocalization({
		connectWithFriends = TextKeys.CONTACTS_LIST_TITLE,
		connectWithFriendsBody = TextKeys.CONNECT_CONTACTS_BODY,
		connectWithFriendsCaption = TextKeys.CONNECT_CONTACTS_CAPTION,
		getStarted = TextKeys.GET_STARTED,
		closeModal = TextKeys.CLOSE_MODAL,
		goToAddFriends = TextKeys.NOT_NOW,
		learnMore = TextKeys.LEARN_MORE,
	})(function(data)
		return withStyle(function(props)
			local theme = props.Theme
			local font = props.Font
			local props2 = self.props

			local buttons = {}
			if props2.isFromAddFriendsPage or props2.isFromSignup then
				table.insert(buttons, {
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = props2.onCloseClicked,
						text = data.goToAddFriends,
					},
				})
			else
				table.insert(buttons, {
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = props2.onAddFriendsActivated,
						text = data.goToAddFriends,
					},
				})
			end

			table.insert(buttons, {
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = props2.onConnectContacts,
					text = data.getStarted,
				},
			})

			return Roact.createElement(PartialPageModal, {
				title = data.connectWithFriends,
				screenSize = props2.screenSize,
				onCloseClicked = props2.onCloseClicked,
				buttonStackProps = {
					buttons = buttons,
					buttonHeight = 48,
					marginBetween = 6,
					forcedFillDirection = Enum.FillDirection.Vertical,
				},
			}, {
				ViewContainer = Roact.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
					BackgroundTransparency = 1,
				}, {
					UIListLayout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 12),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
					}),
					UIPadding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 24),
						PaddingBottom = UDim.new(0, 36),
					}),
					IconContainer = Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.fromOffset(120, 132),
					}, {
						Icon = Roact.createElement(ImageSetLabel, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							ImageTransparency = theme.IconEmphasis.Transparency,
							Image = Images["icons/graphic/connectcontacts_xlarge"],
							Size = UDim2.fromOffset(IconSize.XLarge, IconSize.XLarge),
							Position = UDim2.fromScale(0.5, 0.5),
							LayoutOrder = 1,
						}),
					}),
					Header = Roact.createElement(StyledTextLabel, {
						text = data.connectWithFriendsBody,
						fontStyle = font.Body,
						colorStyle = theme.TextEmphasis,
						size = UDim2.fromScale(1, 0),
						automaticSize = Enum.AutomaticSize.Y,
						textTruncate = Enum.TextTruncate.AtEnd,
						textXAlignment = Enum.TextXAlignment.Center,
						textYAlignment = Enum.TextYAlignment.Top,
						layoutOrder = 2,
					}),
					Description = Roact.createElement(StyledTextLabel, {
						text = data.connectWithFriendsCaption,
						fontStyle = font.CaptionBody,
						colorStyle = theme.TextDefault,
						size = UDim2.fromScale(1, 0),
						automaticSize = Enum.AutomaticSize.Y,
						textTruncate = Enum.TextTruncate.AtEnd,
						textXAlignment = Enum.TextXAlignment.Center,
						textYAlignment = Enum.TextYAlignment.Top,
						layoutOrder = 3,
					}),

					LearnMore = Roact.createElement("TextButton", {
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Font = if FFlagFontFaceSocialFriends then nil else props.Font.CaptionBody.Font,
						FontFace = if FFlagFontFaceSocialFriends
							then normalizeFontFace(props.Tokens.Typography.BodySmall.Font)
							else nil,

						Size = UDim2.fromScale(1, 0),
						Text = data.learnMore,
						TextColor3 = theme.TextEmphasis.Color,
						TextSize = font.CaptionBody.RelativeSize * font.BaseSize,
						TextTransparency = theme.TextEmphasis.Transparency,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Top,
						LayoutOrder = 4,

						[Roact.Event.Activated] = props2.onLearnMoreClick,
					}),
				}),
			})
		end)
	end)
end

return ContactsImporterOverlay