local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local parent = NotificationsCommon.Parent
local components = NotificationsCommon.components
local context = NotificationsCommon.context
local dependencies = require(NotificationsCommon.dependencies)
local NotificationStyledText = require(components.NotificationStyledText)
local NotificationThumbnail = require(components.NotificationThumbnail)
local kind = require(NotificationsCommon.type)
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local Foundation = require(parent.Foundation)
local useStyle = UIBlox.Core.Style.useStyle
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local constants = require(NotificationsCommon.constants)
local useNotificationCardState = require(context.useNotificationCardState)
local useNotificationCardData = require(context.useNotificationCardData)
local NotificationActionsFrame = require(components.NotificationActionsFrame)

local IconButton = UIBlox.App.Button.IconButton
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local iconscommonoverflow = Images["icons/common/overflow"]

local DefaultContentPadding = constants.DefaultContentPadding
local DefaultTextContentPadding = constants.DefaultTextContentPadding
local MetaActionsWidth = constants.MetaActionsWidth
local TimestampWidth = constants.TimestampWidth
local TimestampHeight = constants.TimestampHeight

local function NotificationContentFrame()
	local style = useStyle()
	local tokens = useTokens()
	local fontSize = tokens.Typography.CaptionLarge.FontSize
	local bodySmallFontSize = tokens.Typography.BodySmall.FontSize
	local notificationCardData = useNotificationCardData()
	local cardSize = notificationCardData.cardSize
	local readOnly = notificationCardData.readOnly
	local thumbnail = cardSize and cardSize.thumbnail or constants.CardSizeDefault.thumbnail
	local openMetaActions = notificationCardData.openMetaActions
	local notificationPayload = notificationCardData.notificationPayload
	local handleActions = notificationCardData.handleActions

	local notificationCardState = useNotificationCardState("textBody")
	local v = notificationCardState and notificationCardState[1]

	local props = v and v.title and {
		Text = v.title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextSize = fontSize,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		FontFace = normalizeFontFace(tokens.Typography.CaptionLarge.Font),
		TextColor3 = style.Theme.TextEmphasis.Color,
	}

	local props2 = v and v.label and {
		Text = v.label,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextSize = bodySmallFontSize,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
		FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
		TextColor3 = style.Theme.TextEmphasis.Color,
	}

	local xOffset = if readOnly then -DefaultTextContentPadding else -(MetaActionsWidth + DefaultTextContentPadding)

	local props3 = notificationPayload and notificationPayload.timestamp and {
		Text = { text = notificationPayload.timestamp },
		Size = UDim2.new(0, TimestampWidth + DefaultTextContentPadding, 0, TimestampHeight),
		TextSize = fontSize,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, xOffset, 0, 0),
		LayoutOrder = 2,
		FontFace = normalizeFontFace(tokens.Typography.CaptionLarge.Font),
		TextColor3 = style.Theme.TextEmphasis.Color,
		TextTransparency = 0,
	}

	return React.createElement("TextButton", {
		Selectable = false,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		[React.Event.Activated] = function()
			if handleActions and v and notificationPayload then
				handleActions(v, notificationPayload)
			end
		end,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, DefaultContentPadding),
		}),
		NotificationThumbnailFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(0, thumbnail, 0, thumbnail),
		}, {
			NotificationThumbnail = React.createElement(NotificationThumbnail),
		}),
		ContentFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, -(thumbnail + DefaultContentPadding), 0, 0),
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, DefaultTextContentPadding),
			}),
			NotificationsBody = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, constants.MetaActionsHeight),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
				BackgroundTransparency = 1,
			}, {
				NotificationsText = React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(
						1,
						if readOnly then -(TimestampWidth + DefaultTextContentPadding) else -(MetaActionsWidth + TimestampWidth + DefaultTextContentPadding * 2),
						0,
						0
					),
					AutomaticSize = Enum.AutomaticSize.Y,
				}, {
					UIPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, DefaultTextContentPadding),
					}),
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						Padding = UDim.new(0, DefaultTextContentPadding),
					}),
					Title = if props then React.createElement(NotificationStyledText, props) else nil,
					Subtitle = if props2 then React.createElement(NotificationStyledText, props2) else nil,
				}),

				Timestamp = if props3 then React.createElement(NotificationStyledText, props3) else nil,

				MetaActionsButton = if openMetaActions and not readOnly
					then React.createElement(IconButton, {
						anchorPoint = Vector2.new(1, 0),
						position = UDim2.new(1, 0, 0, 0),
						size = UDim2.fromOffset(0, 0),
						iconSize = IconSize.Medium,
						icon = iconscommonoverflow,
						layoutOrder = 3,
						onActivated = function()
							openMetaActions(notificationPayload)
						end,
					})
					else nil,
			}),

			NotificationActionsFrame = if not readOnly then React.createElement(NotificationActionsFrame) else nil,
		}),
	})
end

return NotificationContentFrame