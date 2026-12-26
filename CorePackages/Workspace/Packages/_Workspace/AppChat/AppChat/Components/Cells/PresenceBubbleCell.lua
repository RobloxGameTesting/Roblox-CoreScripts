local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local BaseCell = require(script.Parent.BaseCell)

local ConversationFacePile = require(AppChat.Components.Cells.ConversationFacePile)
local AvatarCircle = require(script.Parent.AvatarCircle)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagAppChatFixPlusBadgeAlignment = require(AppChat.Flags.FFlagAppChatFixPlusBadgeAlignment)
local FFlagAppChatTimestampInSubtitle = require(AppChat.Flags.FFlagAppChatTimestampInSubtitle)

local v = {
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0,
	onPressedBackgroundColor3 = Color3.new(0, 0.2, 0.3),
	onPressedBackgroundTransparency = 1,
	testId = nil,

	avatarCircleCellWidth = 60,
	avatarCircleSize = 36,
	avatarCircleBackgroundColor3 = Color3.new(0.4, 0.4, 0.4),
	avatarCircleDividerColor3 = Color3.new(0.2, 0.2, 0.2),
	avatarCircleDividerTransparency = 0,
	avatarCirclePresenceImage = nil,

	subTitleText = nil,
	subTitleTextFont = Enum.Font.Gotham,
	subTitleTextTransparency = 0,
	subTitleTextColor3 = Color3.new(0.1, 0.1, 0.1),
	subTitleTextSize = 15,

	subTitlePadding = 2,
	subTitleIconColor3 = Color3.new(0.1, 0.1, 0.1),
	subTitleIconTransparency = 0,

	titleText = "titleText",
	titleFont = Enum.Font.Gotham,
	titleTextTransparency = 0,
	titleTextColor3 = Color3.new(0, 0, 0),
	titleTextSize = 20,

	secondaryTitleText = nil,
	secondaryTitleFont = Enum.Font.Gotham,
	secondaryTitleTextTransparency = 0,
	secondaryTitleTextColor3 = Color3.new(0.2, 0.2, 0.2),
	secondaryTitleTextSize = 16,

	showDivider = true,
	dividerTransparency = 0,
	dividerColor3 = Color3.fromRGB(227, 227, 227),

	thumbnails = {},
	conversationId = nil,
	childWidth = 0,
	onActivated = nil,
	onCircleActivated = nil,

	Size = UDim2.new(1, 0, 1, 0),
	isLoading = false,

	hideLeftAvatarPadding = false,
	paddingLeft = 0,
	paddingRight = 0,
}

local function PresenceBubbleCell(p)
	local joined = Cryo.Dictionary.join(v, p)
	local textSizeOffset = useTextSizeOffset()
	local sum = joined.subTitleTextSize + textSizeOffset
	local yOffset = joined.titleTextSize + textSizeOffset
	local yOffset2 = joined.subTitleTextSize + textSizeOffset

	local setState
	local setState2
	local maxSize
	local text
	if FFlagAppChatTimestampInSubtitle then
		local state
		state, setState = React.useBinding(math.huge)
		local state2
		state2, setState2 = React.useBinding(0)
		maxSize = React.joinBindings({ state, state2 }):map(function(list)
			return Vector2.new(math.max(0, list[1] - list[2]), math.huge)
		end)
		text = React.useMemo(function()
			if not joined.subTitleTimestamp then
				return nil
			end
			local subTitleText = joined.subTitleText
			if subTitleText and subTitleText ~= "" then
				return joined.subTitleTimestamp:map(function(value: string): string
					if value == "" then
						return ""
					end
					return " · " .. value
				end)
			end
			return joined.subTitleTimestamp
		end, { joined.subTitleTimestamp, joined.subTitleText })
	end

	local hasConversationId = joined.conversationId ~= nil
	local v2 = {
		layout = React.createElement("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	local xOffset = -(joined.paddingLeft + joined.paddingRight + joined.childWidth)
	v2 = Cryo.Dictionary.join(v2, joined.children or {})
	return React.createElement(BaseCell, {
		Size = joined.Size,
		BackgroundTransparency = joined.BackgroundTransparency,
		BackgroundColor3 = joined.BackgroundColor3,
		dividerColor3 = joined.dividerColor3,
		dividerTransparency = joined.dividerTransparency,
		avatarCircleCellWidth = joined.avatarCircleCellWidth,
		onPressedBackgroundColor3 = joined.onPressedBackgroundColor3,
		onPressedBackgroundTransparency = joined.onPressedBackgroundTransparency,
		testId = if FFlagDebugAppChatEnableDomLocators then joined.testId else nil,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		LayoutOrder = joined.LayoutOrder,
		onActivated = joined.onActivated,
		showDivider = joined.showDivider,
	}, {
		leftAlign = React.createElement("Frame", {
			Size = UDim2.new(1, xOffset, 1, 0),
			BackgroundTransparency = 1,
		}, {
			uiPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, joined.paddingLeft),
			}),
			layout = React.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			circleHolder = React.createElement("Frame", {
				Size = UDim2.new(0, joined.avatarCircleCellWidth, 1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 0,
			}, {
				layout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = if joined.hideLeftAvatarPadding
						then Enum.HorizontalAlignment.Left
						else Enum.HorizontalAlignment.Center,
				}),

				circleSizeContainer = not joined.isLoading and React.createElement("Frame", {
					Size = UDim2.new(0, joined.avatarCircleSize, 0, joined.avatarCircleSize),
					BackgroundTransparency = 1,
				}, {
					conversationFacePile = if hasConversationId
						then React.createElement(ConversationFacePile, {
							conversationId = joined.conversationId,
							participants = joined.participants,
							onActivated = joined.onCircleActivated or joined.onActivated,
							selectable = if joined.onCircleActivated == nil then false else nil,
						})
						else nil,

					avatarCircle = if not hasConversationId
						then React.createElement(AvatarCircle, {
							circleColor3 = joined.BackgroundColor3,
							circleTransparency = joined.BackgroundTransparency,
							circleInteriorBackgroundColor3 = joined.avatarCircleBackgroundColor3,
							circleDividerColor3 = joined.avatarCircleDividerColor3,
							circleDividerTransparency = joined.avatarCircleDividerTransparency,

							thumbnails = joined.thumbnails,
							presenceImage = joined.avatarCirclePresenceImage,
							presenceImageColor3 = joined.avatarCirclePresenceImageColor3,
							presenceImageTransparency = joined.avatarCirclePresenceImageTransparency,
							selectable = if joined.onCircleActivated == nil then false else nil,
							showNewPresenceImage = joined.showNewPresenceImage,

							onActivated = joined.onCircleActivated or joined.onActivated,
						})
						else nil,
				}) or React.createElement(Skeleton, {
					Size = UDim2.new(0, joined.avatarCircleSize, 0, joined.avatarCircleSize),
					radius = Radius.Circle,
				}),
			}),

			conversationInfo = React.createElement("Frame", {
				Size = UDim2.new(1, -joined.avatarCircleCellWidth, 1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				layout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,

					Padding = UDim.new(0, 2),
				}),

				titleContainer = not joined.isLoading and React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, yOffset),
					LayoutOrder = 1,
				}, {
					layout = React.createElement("UIListLayout", {
						VerticalAlignment = if FFlagAppChatFixPlusBadgeAlignment
							then Enum.VerticalAlignment.Center
							else Enum.VerticalAlignment.Bottom,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,

						Padding = UDim.new(0, 4),
					}),

					title = React.createElement("TextLabel", {
						BackgroundTransparency = 1,
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 0, yOffset),

						TextSize = joined.titleTextSize,
						TextColor3 = joined.titleTextColor3,
						TextTransparency = joined.titleTextTransparency,
						FontFace = normalizeFontFace(joined.titleFont),
						Text = joined.titleText or "",
						TextTruncate = Enum.TextTruncate.SplitWord,
						TextXAlignment = Enum.TextXAlignment.Left,
						LayoutOrder = 1,
					}, {
						flex = React.createElement("UIFlexItem", {
							FlexMode = Enum.UIFlexMode.Shrink,
						}),
					}),

					subscriptionBadge = if FFlagAppChatFixPlusBadgeAlignment
						then (if joined.isRobloxSubscriber then React.createElement(Foundation.Icon, {
							name = Foundation.Enums.IconName.RobloxPlus,
							size = Foundation.Enums.IconSize.Small,
							style = {
								Color3 = joined.titleTextColor3,
								Transparency = joined.titleTextTransparency,
							},
							LayoutOrder = 2,
						}) else nil)
						else React.createElement(Foundation.View, {
							tag = "size-400-400",
							LayoutOrder = 2,
							Visible = joined.isRobloxSubscriber == true,
						}, {
							Icon = React.createElement(Foundation.Icon, {
								name = Foundation.Enums.IconName.RobloxPlus,
								size = Foundation.Enums.IconSize.Small,
								style = {
									Color3 = joined.titleTextColor3,
									Transparency = joined.titleTextTransparency,
								},
							}),
						}),

					secondaryTitle = React.createElement("TextLabel", {
						BackgroundTransparency = 1,
						Size = UDim2.new(0, 0, 0, joined.secondaryTitleTextSize),

						TextSize = joined.secondaryTitleTextSize,
						TextColor3 = joined.secondaryTitleTextColor3,
						TextTransparency = joined.secondaryTitleTextTransparency,
						FontFace = normalizeFontFace(joined.secondaryTitleFont),
						Text = joined.secondaryTitleText or "",
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
						LayoutOrder = if FFlagEnableBlackbirdCheck then 3 else 2,
					}, {
						flex = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
					}),
				}) or React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, yOffset),
					radius = Radius.Small,
					LayoutOrder = 1,
				}),

				userPresenceLabelWithIcon = if joined.subTitleText
					then React.createElement(
						"Frame",
						{
							BackgroundTransparency = 1,
							Size = UDim2.new(1, 0, 0, sum),
							LayoutOrder = 2,
							[React.Change.AbsoluteSize] = if FFlagAppChatTimestampInSubtitle
								then function(guiObject)
									setState(guiObject.AbsoluteSize.X)
								end
								else nil,
						},
						{
							layout = React.createElement("UIListLayout", {
								VerticalAlignment = Enum.VerticalAlignment.Center,
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								FillDirection = Enum.FillDirection.Horizontal,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(
									0,
									if FFlagAppChatTimestampInSubtitle and not joined.subTitleIcon then 0 else joined.subTitlePadding
								),
							}),
							subTitleIcon = if joined.subTitleIcon and not joined.isLoading
								then React.createElement(ImageSetLabel, {
									Size = UDim2.new(0, sum, 0, sum),
									BackgroundTransparency = 1,
									Image = joined.subTitleIcon,
									ImageColor3 = joined.subTitleIconColor3,
									ImageTransparency = joined.subTitleIconTransparency,
									LayoutOrder = 1,
								})
								else nil,

							userPresenceLabel = if joined.isLoading
								then React.createElement(Skeleton, {
									Size = UDim2.new(0.6, 0, 0, yOffset2),
									radius = Radius.Small,
									LayoutOrder = 2,
								})
								else React.createElement(
									"TextLabel",
									{
										BackgroundTransparency = 1,
										AutomaticSize =
											if FFlagAppChatTimestampInSubtitle then Enum.AutomaticSize.X else nil,

										Size = if FFlagAppChatTimestampInSubtitle
											then UDim2.new(0, 0, 0, yOffset2)
											else UDim2.new(
												1,
												if joined.subTitleIcon then -sum - joined.subTitlePadding else 0,
												0,
												yOffset2
											),

										TextSize = joined.subTitleTextSize + 1,
										TextColor3 = joined.subTitleTextColor3,
										TextTransparency = joined.subTitleTextTransparency,
										TextXAlignment = Enum.TextXAlignment.Left,
										Text = joined.subTitleText,
										TextTruncate = if FFlagAppChatTimestampInSubtitle
											then Enum.TextTruncate.SplitWord
											else Enum.TextTruncate.AtEnd,
										FontFace = normalizeFontFace(joined.subTitleTextFont),
										LayoutOrder = 2,
									},
									if FFlagAppChatTimestampInSubtitle then {
										sizeConstraint = React.createElement("UISizeConstraint", {
											MaxSize = maxSize,
										}),
									} else nil
								),

							timestampLabel = if FFlagAppChatTimestampInSubtitle and joined.subTitleTimestamp and not joined.isLoading
								then React.createElement("TextLabel", {
									BackgroundTransparency = 1,
									AutomaticSize = Enum.AutomaticSize.X,
									Size = UDim2.new(0, 0, 0, yOffset2),

									TextSize = joined.subTitleTextSize + 1,
									TextColor3 = joined.subTitleTextColor3,
									TextTransparency = joined.subTitleTextTransparency,
									TextXAlignment = Enum.TextXAlignment.Left,
									Text = text,
									FontFace = normalizeFontFace(joined.subTitleTextFont),
									LayoutOrder = 3,
									[React.Change.AbsoluteSize] = function(guiObject)
										setState2(guiObject.AbsoluteSize.X)
									end,
								})
								else nil,
						}
					)
					else nil,
			}),
		}),

		rightAlign = React.createElement(
			"Frame",
			{
				Size = UDim2.new(0, joined.childWidth, 1, 0),
				Position = UDim2.new(1, -joined.childWidth, 0, 0),
				BackgroundTransparency = 1,
			},
			Cryo.Dictionary.join({
				uiPadding = React.createElement("UIPadding", {
					PaddingRight = UDim.new(0, joined.paddingRight),
				}),
				layout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			}, v2)
		),
	})
end

return React.memo(PresenceBubbleCell)