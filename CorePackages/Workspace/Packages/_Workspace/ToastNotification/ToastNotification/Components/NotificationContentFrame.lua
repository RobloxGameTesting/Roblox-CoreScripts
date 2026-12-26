local parent = script.Parent
local parent2 = parent.Parent
local context = parent2.context
local dependencies = require(parent2.dependencies)
local NotificationStyledText = require(parent.NotificationStyledText)
local NotificationThumbnail = require(parent.NotificationThumbnail)
local ToastHoldButton = require(parent.ToastHoldButton)
local kind = require(parent2.type)
local UIBlox = dependencies.UIBlox
local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Interactable = UIBlox.Core.Control.Interactable
local constants = require(parent2.constants)
local useNotificationCardState = require(context.useNotificationCardState)
local useNotificationCardData = require(context.useNotificationCardData)

local parent3 = parent2.Parent
local React = require(parent3.React)
local Foundation = require(parent3.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local FFlagLuaAppAddTestIdsForArrow = require(parent3.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local DefaultContentPadding = constants.DefaultContentPadding
local DefaultTextContentPadding = constants.DefaultTextContentPadding
local vector2 = Vector2.new(36, 36)

local utils = parent2.utils
local toastNotificationHelper = require(utils.toastNotificationHelper)
local isUserThumbnail = toastNotificationHelper.isUserThumbnail

local function NotificationContentFrame(props)
	local style = useStyle()
	local tokens = useTokens()
	local fontSize = tokens.Typography.CaptionLarge.FontSize
	local bodySmallFontSize = tokens.Typography.BodySmall.FontSize
	local cardSize = useNotificationCardData().cardSize

	local v

	if isUserThumbnail then
		local notificationCardState = useNotificationCardState("thumbnail")

		v = React.useMemo(function()
			local found = false
			if notificationCardState then
				for _, state in notificationCardState do
					if not isUserThumbnail(state) then
						found = true
						break
					end
				end
			end

			if not found then
				return style.Tokens.Size.Size_1000
			end

			return cardSize and cardSize.thumbnail or constants.CardSizeDefault.thumbnail
		end, { notificationCardState, style.Tokens.Size.Size_1000, cardSize })
	else
		v = cardSize and cardSize.thumbnail or constants.CardSizeDefault.thumbnail
	end

	local size_700 = style.Tokens.Size.Size_700
	local notificationCardState = useNotificationCardState("textBody")

	local v2 = notificationCardState and notificationCardState[1]

	local title = v2 and v2.title
	if title then
		title = {
			Text = v2.title,
			MaxSize = Vector2.new(math.huge, fontSize * 2),
			Size = UDim2.new(1, 0, 0, 0),
			TextSize = fontSize,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1,
			FontFace = normalizeFontFace(tokens.Typography.CaptionLarge.Font),
			TextColor3 = style.Theme.TextEmphasis.Color,
			testTag = FFlagLuaAppAddTestIdsForArrow and "data-testid=--toast-notification-title" or nil,
		}
	end
	local label = v2 and v2.label
	if label then
		label = {
			Text = v2.label,
			MaxSize = Vector2.new(math.huge, bodySmallFontSize * 2),
			Size = UDim2.new(1, 0, 0, 0),
			TextSize = bodySmallFontSize,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
			FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
			testTag = FFlagLuaAppAddTestIdsForArrow and "data-testid=--toast-notification-subtitle" or nil,
		}
	end
	local notificationCardData = useNotificationCardData()
	cardSize = notificationCardData.cardSize
	local handleActions = notificationCardData.handleActions
	local notificationCardState2 = useNotificationCardState("singleMetaAction")
	local v3 = notificationCardState2 and notificationCardState2[1]

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, DefaultContentPadding),
		}),
		ThumbnailTextContainer = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = if v3 then UDim2.new(1, -(DefaultContentPadding + vector2.X), 0, 0) else UDim2.new(1, 0, 0, 0),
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
				Size = UDim2.new(0, v, 0, v),
			}, {
				NotificationThumbnail = React.createElement(NotificationThumbnail),
			}),
			ToastTextFrame = React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = if props.showHoldButton
					then UDim2.new(1, -(v + DefaultContentPadding * 2 + size_700), 0, 0)
					else UDim2.new(1, -(v + DefaultContentPadding), 0, 0),
			}, {
				UIPadding = React.createElement("UIPadding", { PaddingTop = UDim.new(0, 2) }),
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = UDim.new(0, DefaultTextContentPadding),
				}),
				ToastTitle = title and React.createElement(NotificationStyledText, title),
				ToastSubtitle = label and React.createElement(NotificationStyledText, label),
			}),
			ToastHoldButton = React.createElement(ToastHoldButton, {
				iconSize = size_700,
				visible = props.showHoldButton,
				layoutOrder = 3,
				iconTransparency = if props.shouldAutoFocus then 0.5 else 0,
				progress = props.holdProgress,
			}),
		}),
		SingleMetaAction = if v3
			then React.createElement(Interactable, {
				AutoButtonColor = false,
				BackgroundColor3 = style.Theme.UIMuted.Color,
				BackgroundTransparency = 0.9,
				LayoutOrder = 2,
				onStateChanged = function() end,
				[React.Event.Activated] = function()
					if handleActions then
						handleActions(v3)
					end
				end,
				Size = UDim2.fromOffset(vector2.X, vector2.Y),
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				Icon = React.createElement(ImageSetLabel, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = kind.MetaActionIcons[v3.actionIcon],
					ImageColor3 = style.Theme.IconEmphasis.Color,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(28, 28),
				}),
			})
			else nil,
	})
end

return NotificationContentFrame