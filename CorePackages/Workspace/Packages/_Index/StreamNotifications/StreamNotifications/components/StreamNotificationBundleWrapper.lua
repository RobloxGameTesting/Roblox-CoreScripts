local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local components = StreamNotifications.components
local parent = StreamNotifications.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local constants = require(StreamNotifications.constants)
local ReactOtter = require(parent.ReactOtter)

local NotificationsCommon = require(parent.NotificationsCommon)
local StreamNotificationAnimationWrapper = require(components.StreamNotificationAnimationWrapper)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local NotificationHelper = NotificationsCommon.NotificationHelper

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local iconsactionstruncationExpand = Images["icons/actions/truncationExpand"]
local iconsactionstruncationCollapse = Images["icons/actions/truncationCollapse"]

local udim = UDim.new(0, 12)
local udim_2 = UDim.new(0, 24)

local yOffset = constants.DefaultPadding * 4
local udim_3 = UDim2.fromOffset(24, 24)

local EventStream = require(StreamNotifications.analytics.analyticsService).EventStream
local analyticsConstants = require(StreamNotifications.analytics.analyticsConstants)

local options = {
	stiffness = 207,
	damping = 24,
	mass = 1,
}

local function StreamNotificationBundleWrapper(data)
	local style = useStyle()
	local tokens = useTokens()
	local fontFace = normalizeFontFace(tokens.Typography.TitleMedium.Font)
	local fontSize = tokens.Typography.TitleMedium.FontSize

	local state, setState = React.useState(true)
	local state2, setState2 = React.useState(74)
	local state3, setState3 = React.useState(true)

	local animatedBinding, fn = ReactOtter.useAnimatedBinding({
		shadowHeight = 0,
		shadowWidth = 1,
	})

	local localization = useLocalization({
		moreText = constants.Text.ShowMoreKey,
		lessText = constants.Text.ShowLessKey,
	})

	local onHeightChange = React.useCallback(function(p: number, p2: number)
		if p == 1 and state then
			setState2(p2)
		end
	end)

	local function fn2(notifications)
		local result = {}
		for _, notification in notifications do
			if notification.id then
				table.insert(result, notification.id)
			end
		end
		return result
	end

	local function fn3()
		setState(function(flag): boolean
			NotificationHelper.fireEvent(
				EventStream,
				analyticsConstants.Context.click,
				if flag then analyticsConstants.EventNames.bundleOpened else analyticsConstants.EventNames.bundleClosed,
				{
					bundleKey = data.notifications[1].content.bundleKey or nil,
					totalNotifications = #data.notifications or nil,
					notificationIds = fn2(data.notifications) or nil,
				}
			)

			if flag then
				for bundlePosition, notification in data.notifications do
					NotificationHelper.fireEvent(
						EventStream,
						analyticsConstants.Context.seen,
						analyticsConstants.EventNames.notificationViewed,
						{
							notificationId = notification.id or nil,
							notificationType = notification.content.notificationType or nil,
							bundlePosition = bundlePosition,
							bundleKey = notification.content.bundleKey or nil,
							clientEventsPayload = notification.content.clientEventsPayload or nil,
						}
					)
				end
			end

			return not flag
		end)
	end

	React.useEffect(function()
		fn({
			shadowHeight = ReactOtter.spring(if state then 0 else 1, options),
			shadowWidth = ReactOtter.spring(if state then 1 else 0, options),
		})
	end, { state })

	React.useEffect(function()
		setState3(#data.notifications > 1)
	end, { data.notifications })

	local element = React.useMemo(
		function()
			local children = {}
			for layoutOrder, notification in ipairs(data.notifications) do
				local collapsed = false

				local v
				if data.impressionMetadataByNotificationId then
					v = data.impressionMetadataByNotificationId[notification.id]
				end

				if state and state3 then
					collapsed = true
				end
				children[notification.id] = React.createElement(StreamNotificationAnimationWrapper, {
					layoutOrder = layoutOrder,
					notification = notification,
					finishDismissNotification = data.finishDismissNotification,
					handleActions = data.handleActions,
					openMetaActions = data.openMetaActions,
					onHeightChange = onHeightChange,
					collapsed = collapsed,
					impressionsTag = data.impressionsTag,
					impressionIndex = v and v.impressionIndex or nil,
				})
			end

			children.UIPadding = React.createElement("UIPadding", {
				PaddingTop = if not state and state3 then UDim.new(0, 40) else UDim.new(0, 0),
			})

			children.UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			})

			if state and state3 then
				children.Shadow1 = React.createElement("Frame", {
					Size = animatedBinding:map(function(value)
						return UDim2.new(1, 0, 0, value.shadowHeight * state2 + constants.DefaultPadding)
					end),
					LayoutOrder = #data.notifications + 1,
					ZIndex = -(#data.notifications + 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, {
					React.createElement("Frame", {
						Size = animatedBinding:map(function(value)
							return UDim2.new(
								1,
								-(constants.DefaultPadding * 4 * value.shadowWidth),
								0,
								state2 - constants.DefaultPadding
							)
						end),
						BackgroundColor3 = style.Theme.BackgroundDefault.Color,
						BackgroundTransparency = 0,
						BorderSizePixel = 0,
						Position = UDim2.new(0.5, 0, 0, 0),
						AnchorPoint = Vector2.new(0.5, 0),
					}, {
						UICorner = React.createElement("UICorner", { CornerRadius = udim }),
					}),
				})
			else
				children.Shadow1 = nil
			end

			if state and state3 then
				children.Shadow2 = React.createElement("Frame", {
					Size = animatedBinding:map(function(value)
						return UDim2.new(1, 0, 0, value.shadowHeight * state2 + constants.DefaultPadding * 2)
					end),
					LayoutOrder = #data.notifications + 2,
					BackgroundTransparency = 1,
					ZIndex = -(#data.notifications + 2),
					BorderSizePixel = 0,
				}, {
					React.createElement("Frame", {
						Size = animatedBinding:map(function(value)
							return UDim2.new(
								1,
								-(constants.DefaultPadding * 6 * value.shadowWidth),
								0,
								state2 - constants.DefaultPadding
							)
						end),
						BackgroundColor3 = style.Theme.BackgroundContrast.Color,
						BackgroundTransparency = 0,
						BorderSizePixel = 0,
						Position = UDim2.new(0.5, 0, 0, 0),
						AnchorPoint = Vector2.new(0.5, 0),
					}, {
						UICorner = React.createElement("UICorner", { CornerRadius = udim }),
					}),
				})
			else
				children.Shadow2 = nil
			end

			return React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				LayoutOrder = data.layoutOrder,
			}, {
				UIPadding = React.createElement("UIPadding", {
					PaddingBottom = if state and state3 then UDim.new(0, constants.DefaultPadding) else UDim.new(0, 0),
				}),
				ShowLessButton = if not state and state3
					then React.createElement("TextButton", {
						Size = UDim2.new(0, 160, 0, 40),
						Text = "",
						FontFace = fontFace,
						TextSize = fontSize,
						[React.Event.Activated] = fn3,
						BackgroundTransparency = 1,
						BackgroundColor3 = style.Theme.BackgroundMuted.Color,
						AutoButtonColor = false,
						LayoutOrder = 1,
						ZIndex = 4,
						Position = UDim2.new(1, 0, 0, 0),
						AnchorPoint = Vector2.new(1, 0),
						BorderSizePixel = 0,
					}, {
						React.createElement("Frame", {
							Size = UDim2.new(1, -constants.DefaultPadding, 1, -constants.DefaultPadding),
							BackgroundTransparency = 0,
							BackgroundColor3 = style.Theme.BackgroundContrast.Color,
							Position = UDim2.new(1, -constants.DefaultPadding, 0, 0),
							AnchorPoint = Vector2.new(1, 0),
							ZIndex = 10,
							BorderSizePixel = 0,
						}, {
							UICorner = React.createElement("UICorner", { CornerRadius = udim_2 }),
							ShowLessTextAndIconFrame = React.createElement("Frame", {
								AutomaticSize = Enum.AutomaticSize.XY,
								Position = UDim2.new(0.5, 0, 0.5, 0),
								AnchorPoint = Vector2.new(0.5, 0.5),
								BorderSizePixel = 0,
								BackgroundTransparency = 1,
							}, {
								UIListLayout = React.createElement("UIListLayout", {
									FillDirection = Enum.FillDirection.Horizontal,
									SortOrder = Enum.SortOrder.LayoutOrder,
									HorizontalAlignment = Enum.HorizontalAlignment.Center,
								}),
								ShowLessText = React.createElement("TextLabel", {
									Text = localization and localization.lessText,
									LayoutOrder = 1,
									FontFace = fontFace,
									TextSize = fontSize,
									BackgroundTransparency = 1,
									TextColor3 = style.Theme.TextMuted.Color,
									Size = UDim2.new(0, 0, 1, 0),
									AutomaticSize = Enum.AutomaticSize.X,
								}, {
									React.createElement("UIPadding", {
										PaddingRight = UDim.new(0, constants.DefaultPadding),
									}),
								}),
								CollapseIcon = React.createElement(ImageSetLabel, {
									LayoutOrder = 2,
									AnchorPoint = Vector2.new(0.5, 0.5),
									Position = UDim2.fromScale(0.5, 0.5),
									Size = udim_3,
									BackgroundTransparency = 1,
									BorderSizePixel = 0,
									Image = iconsactionstruncationCollapse,
									ImageColor3 = style.Theme.UIEmphasis.Color,
								}),
							}),
						}),
					})
					else nil,

				InvisibleExpandButton = React.createElement("TextButton", {
					Size = UDim2.new(
						1,
						0,
						0,
						if state and state3 then state2 + constants.DefaultPadding * 2 else 0
					),

					BackgroundTransparency = 1,
					Text = "",
					[React.Event.Activated] = fn3,
					ZIndex = 5,
					BorderSizePixel = 0,
					AutoButtonColor = false,
				}),
				NumberMoreButton = if state2 ~= 0 and state and #data.notifications > 1
					then React.createElement("Frame", {
						Size = UDim2.new(0, 125, 0, yOffset),
						AutomaticSize = Enum.AutomaticSize.X,
						Position = UDim2.new(0.5, 0, 1, 0),
						AnchorPoint = Vector2.new(0.5, 1),
						ZIndex = 10,
						BackgroundColor3 = style.Theme.BackgroundContrast.Color,
						BackgroundTransparency = 0,
					}, {
						UICorner = React.createElement("UICorner", { CornerRadius = udim_2 }),
						NumberedMoreTextAndIconFrame = React.createElement("Frame", {
							AutomaticSize = Enum.AutomaticSize.XY,
							Position = UDim2.new(0.5, 0, 0.5, 0),
							AnchorPoint = Vector2.new(0.5, 0.5),
							BorderSizePixel = 0,
							BackgroundTransparency = 1,
						}, {
							UIListLayout = React.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Horizontal,
								SortOrder = Enum.SortOrder.LayoutOrder,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
							}),
							NumberMoreText = React.createElement("TextLabel", {
								Text = localization and localization.moreText and string.gsub(
									localization.moreText,
									"{notificationCount}",
									tostring(#data.notifications - 1)
								),
								LayoutOrder = 1,
								FontFace = fontFace,
								TextSize = fontSize,
								BackgroundTransparency = 1,
								TextColor3 = style.Theme.TextMuted.Color,
								Size = UDim2.new(0, 0, 1, 0),
								AutomaticSize = Enum.AutomaticSize.X,
							}, {
								React.createElement("UIPadding", {
									PaddingRight = UDim.new(0, constants.DefaultPadding),
								}),
							}),
							ExpandIcon = React.createElement(ImageSetLabel, {
								LayoutOrder = 2,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
								Size = udim_3,
								BackgroundTransparency = 1,
								BorderSizePixel = 0,
								Image = iconsactionstruncationExpand,
								ImageColor3 = style.Theme.UIEmphasis.Color,
							}),
						}),
					})
					else nil,

				ListOfNotifications = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					ZIndex = 3,
					BorderSizePixel = 0,
				}, children),
			})
		end,
		{
			data.notifications,
			state,
			state2,
			state3,
			data.impressionsTag,
			data.impressionMetadataByNotificationId,
			fontFace,
			fontSize,
		}
	)
	return element
end

return StreamNotificationBundleWrapper