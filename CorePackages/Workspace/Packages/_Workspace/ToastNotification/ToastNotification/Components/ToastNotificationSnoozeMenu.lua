local Package = script.Parent.Parent
local parent = Package.Parent
local ReactRoblox = require(parent.ReactRoblox)

local dependencies = require(Package.dependencies)
local NotificationTypeEnum = require(Package.type).NotificationTypeEnum
local ShowNotificationSnoozeMenuSignal = require(Package.Signals).ShowNotificationSnoozeMenuSignal
local DismissNotificationSnoozeMenuSignal = require(Package.Signals).DismissNotificationSnoozeMenuSignal
local NotificationSnoozeMenuVisibleSignal = require(Package.Signals).NotificationSnoozeMenuVisibleSignal
local default = require(Package.ToastNotificationSnoozeManager).default

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Cryo = dependencies.Cryo
local Localization = dependencies.Localization
local React = dependencies.React
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox

local useLocalization = Localization.Hooks.useLocalization

local Colors = UIBlox.App.Style.Colors
local Interactable = UIBlox.Core.Control.Interactable
local useCursor = UIBlox.App.SelectionCursor.useCursor
local useStyle = UIBlox.Core.Style.useStyle

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local FocusRoot = FocusNavigationUtils.FocusRoot
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FFlagEnableAppChatSnoozeMenuFocus = require(parent.SharedFlags).FFlagEnableAppChatSnoozeMenuFocus

local GetFFlagAppChatInExpToastSnoozeMenuDismissFix = require(parent.SharedFlags).GetFFlagAppChatInExpToastSnoozeMenuDismissFix
local defineFastFlag = game:DefineFastFlag("SnoozeMenuTextXAlignment", false)
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags).FFlagKeepSideSheetOpenBesideMenu

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local v = {
	[NotificationTypeEnum.ChatNewMessage] = UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology()
		and "CommonUI.Features.Label.Chat"
		or "Feature.Squads.Label.Party",
}

local list = {
	[1] = {
		textKey = "fifteenMinutes",
		durationMinutes = 15,
	},
	[2] = {
		textKey = "fourHours",
		durationMinutes = 240,
	},
	[3] = {
		textKey = "oneDay",
		durationMinutes = 1440,
	},
	[4] = {
		textKey = "untilITurnItBackOn",
		durationMinutes = -1,
	},
}

local function ToastNotificationSnoozeMenu()
	local style = useStyle()
	local tokens = useTokens()
	local localization = useLocalization((Cryo.Dictionary.union(v, {
		fifteenMinutes = "Feature.Notifications.Action.SnoozeFifteenMinutes",
		fourHours = "Feature.Notifications.Action.SnoozeFourHours",
		oneDay = "Feature.Notifications.Action.SnoozeOneDay",
		oneHour = "Feature.Notifications.Action.SnoozeOneHour",
		untilITurnItBackOn = "Feature.Notifications.Action.UntilITurnItBackOn",
		snoozeFeedback = "Feature.Notifications.Heading.SnoozeFeedback",
	})))

	local visible, setVisible = React.useState(false)
	local state, setState = React.useState({})

	local callback = React.useCallback(function()
		setVisible(false)
	end, { setVisible })

	React.useEffect(function()
		local connection = ShowNotificationSnoozeMenuSignal:connect(function(p)
			setState(p)
			setVisible(true)
		end)

		local connection2
		if GetFFlagAppChatInExpToastSnoozeMenuDismissFix() then
			connection2 = DismissNotificationSnoozeMenuSignal:connect(function()
				callback()
			end)
		end

		return function()
			connection:disconnect()
			if GetFFlagAppChatInExpToastSnoozeMenuDismissFix() then
				connection2:disconnect()
			end
		end
	end, { setVisible })

	local eventHandlers
	if FFlagEnableAppChatSnoozeMenuFocus then
		eventHandlers = React.useMemo(function()
			local byNavigateBack = {}
			byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					callback()
					object:cancel()
				end),
			}
			return byNavigateBack
		end, { callback })

		React.useEffect(function()
			NotificationSnoozeMenuVisibleSignal:fire({ visible = visible })
		end, { visible })
	end

	local selectionImageObject = if FFlagEnableAppChatSnoozeMenuFocus then useCursor() else nil

	local children = React.useMemo(function()
		local children = {}

		for layoutOrder, item in ipairs(list) do
			table.insert(
				children,
				React.createElement("TextButton", {
					key = if FFlagKeepSideSheetOpenBesideMenu then tostring(layoutOrder) else nil,
					Size = UDim2.new(
						1,
						0,
						0,
						if FFlagEnableAppChatSnoozeMenuFocus then tokens.Size.Size_1400 else 56
					),
					BackgroundTransparency = 1,
					FontFace = normalizeFontFace(tokens.Typography.TitleLarge.Font),
					LayoutOrder = layoutOrder,
					SelectionImageObject = selectionImageObject,
					Text = localization[item.textKey],
					TextSize = style.Font.Header2.RelativeSize * style.Font.BaseSize,
					TextColor3 = Colors.White,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					[React.Event.Activated] = function()
						if state.notificationType then
							local notificationType = state.notificationType
							if type(state.notificationType) == "table" then
								notificationType = state.notificationType[1]
							end

							default:snoozeNotification({
								context = state.context,
								displayOrder = if FFlagKeepSideSheetOpenBesideMenu then state.displayOrder else nil,

								notificationType = state.notificationType,
								durationMinutes = item.durationMinutes,
								modalMessage = localization.snoozeFeedback:gsub(
									"{title}",
									localization[notificationType] or ""
								)
									:gsub(
										"{duration}",
										localization[item.textKey]
									),
							})
						end
						setVisible(false)
					end,
				}, {
					UIPadding = if FFlagEnableAppChatSnoozeMenuFocus
						then React.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, tokens.Padding.XXLarge),
							PaddingRight = UDim.new(0, tokens.Padding.XXLarge),
						})
						else nil,

					Border = React.createElement("Frame", {
						Size = if FFlagEnableAppChatSnoozeMenuFocus
							then UDim2.new(1, tokens.Padding.XXLarge, 0, 1)
							else UDim2.new(1, 0, 0, 1),
						BackgroundTransparency = 0.8,
						BackgroundColor3 = Colors.White,
						LayoutOrder = layoutOrder,
					}),
				})
			)

			local _ = layoutOrder + 1
		end

		return children
	end, {
		state,
		tokens.Typography.TitleLarge.Font,
	})

	local snoozeMenuOverlay = if visible
		then React.createElement(Interactable, {
			Size = UDim2.fromScale(1, 1),
			AutoButtonColor = false,
			BackgroundColor3 = Colors.Black,
			BackgroundTransparency = 0.6,
			onStateChanged = function() end,
			[React.Event.Activated] = callback,
		}, {
			SnoozeMenu = React.createElement(
				if FFlagEnableAppChatSnoozeMenuFocus then FocusRoot else Interactable,
				if FFlagEnableAppChatSnoozeMenuFocus then {
					eventHandlers = eventHandlers,
					eventMap = eventMap,
					frameProps = {
						AnchorPoint = Vector2.new(0.5, 0.5),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundColor3 = style.Theme.BackgroundDefault.Color,
						BackgroundTransparency = style.Theme.BackgroundDefault.Transparency,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.new(1, -tokens.Padding.Small * 2, 0, 0),
					},
					isAutoFocusRoot = true,
					isIsolated = true,
					surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
				} else {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, -16, 0, 0),
					AutoButtonColor = false,
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = style.Theme.BackgroundDefault.Color,
					BackgroundTransparency = style.Theme.BackgroundDefault.Transparency,
					onStateChanged = function() end,
				},
				{
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, style.Tokens.Radius.Large),
					}),
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					UIPadding = if FFlagEnableAppChatSnoozeMenuFocus
						then nil
						else React.createElement("UIPadding", { PaddingLeft = UDim.new(0, 24) }),
					UISizeConstraint = React.createElement("UISizeConstraint", {
						MaxSize = Vector2.new(400, math.huge),
					}),
					TitleContainer = React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.new(1, 0, 0, 0),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					}, {
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
						UIPadding = React.createElement("UIPadding", {
							PaddingBottom = UDim.new(
								0,
								if FFlagEnableAppChatSnoozeMenuFocus then tokens.Padding.XLarge else 20
							),
							PaddingRight = UDim.new(
								0,
								if FFlagEnableAppChatSnoozeMenuFocus then tokens.Padding.XXLarge else 24
							),
							PaddingTop = UDim.new(
								0,
								if FFlagEnableAppChatSnoozeMenuFocus then tokens.Padding.XLarge else 20
							),
							PaddingLeft =
								if FFlagEnableAppChatSnoozeMenuFocus then UDim.new(0, tokens.Padding.XXLarge) else nil,
						}),

						Title = React.createElement("TextLabel", {
							AutomaticSize = Enum.AutomaticSize.XY,
							BackgroundTransparency = 1,
							FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
							LayoutOrder = 1,
							Text = state.title or "",
							TextSize = style.Font.Body.RelativeSize * style.Font.BaseSize,
							TextColor3 = Colors.White,
							TextWrapped = true,
							TextXAlignment = if defineFastFlag then Enum.TextXAlignment.Left else nil,
						}),
						Description = if state and state.description and state.description ~= ""
							then React.createElement("TextLabel", {
								AutomaticSize = Enum.AutomaticSize.XY,
								BackgroundTransparency = 1,
								FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
								LayoutOrder = 2,
								Text = state.description or "",
								TextSize = style.Font.CaptionBody.RelativeSize * style.Font.BaseSize,
								TextColor3 = style.Theme.TextDefault.Color,
							})
							else nil,
					}),

					SnoozeOptions = React.createElement("Frame", {
						LayoutOrder = 2,
						BackgroundTransparency = 1,
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.new(1, 0, 0, 0),
					}, {
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						SnoozeOptions = Roact.createFragment(children),
					}),
				}
			),
		})
		else nil

	if FFlagKeepSideSheetOpenBesideMenu and snoozeMenuOverlay and state.displayOrder ~= nil then
		return ReactRoblox.createPortal({
			SnoozeMenuLayer = React.createElement("ScreenGui", {
				DisplayOrder = state.displayOrder,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				IgnoreGuiInset = true,
			}, { SnoozeMenuOverlay = snoozeMenuOverlay }),
		}, game:GetService("CoreGui"))
	end

	return snoozeMenuOverlay
end

return ToastNotificationSnoozeMenu