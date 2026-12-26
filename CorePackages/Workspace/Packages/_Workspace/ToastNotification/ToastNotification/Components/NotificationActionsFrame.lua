local Package = script.Parent.Parent
local context = Package.context
local Hooks = Package.Hooks
local utils = Package.utils
local dependencies = require(Package.dependencies)
local UIBlox = dependencies.UIBlox
local Foundation = require(Package.Parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local useLocalization = dependencies.Localization.Hooks.useLocalization
local kind = require(Package.type)
local ButtonStack = UIBlox.App.Button.ButtonStack
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local constants = require(Package.constants)
local DefaultContentPadding = constants.DefaultContentPadding
local DefaultButtonHeight = constants.DefaultButtonHeight

local parent = Package.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local toastNotificationHelper = require(utils.toastNotificationHelper)
local getTimerFromCardData = toastNotificationHelper.getTimerFromCardData

local useNotificationCardState = require(context.useNotificationCardState)
local useNotificationCardData = require(context.useNotificationCardData)
local useTimeRemainingMap = require(Hooks.useTimeRemainingMap)

local function fn(buttonStyle) -- 1 equivalent call inferred from this helper
	if buttonStyle == kind.SENDERButtonStyleEnum.Growth then
		return ButtonType.PrimaryContextual
	elseif buttonStyle == kind.SENDERButtonStyleEnum.Primary then
		return ButtonType.PrimarySystem
	elseif buttonStyle == kind.SENDERButtonStyleEnum.Secondary then
		return ButtonType.Secondary
	elseif buttonStyle == kind.SENDERButtonStyleEnum.Alert then
		return ButtonType.Alert
	end

	return ButtonType.Secondary
end

local function fn2(notificationCardState, localization, handleActions, ref)
	local tokens = useTokens()
	local notificationCardData = useNotificationCardData()

	local timersByShowTimeOnElement = {}
	for _, item in ipairs(notificationCardState) do
		if item.timer and item.timer.showTimeOnElement then
			timersByShowTimeOnElement[item.timer.showTimeOnElement] = getTimerFromCardData(
				notificationCardData,
				item.timer.showTimeOnElement
			)
		end
	end
	local timeRemainingMap = useTimeRemainingMap(timersByShowTimeOnElement, notificationCardData)

	local result = {}
	if notificationCardState then
		for _, item in ipairs(notificationCardState) do
			local text
			if item and item.timer and item.timer.showTimeOnElement then
				text = `{item.label.text} ({timeRemainingMap[item.timer.showTimeOnElement]}{localization.secondsAbbreviated})`
			else
				text = item and item.label and item.label.text or ""
			end

			local buttonType = fn(item.buttonStyle) -- inferred equivalent call

			local v = {
				buttonType = buttonType,
				props = {
					text = text,
					fontStyle = tokens.Typography.TitleLarge,
					onActivated = function()
						if handleActions then
							handleActions(item)
						end
					end,
					buttonRef = if buttonType == ButtonType.PrimaryContextual then ref else nil,
				},
			}
			table.insert(result, v)
		end
	end
	return result
end

local function NotificationActionsFrame(p)
	local notificationCardState = useNotificationCardState("button")
	local notificationCardData = useNotificationCardData()
	local handleActions = notificationCardData.handleActions

	local localization = useLocalization({ secondsAbbreviated = "Feature.Notifications.Label.SecondsAbbreviated" })

	local shouldAutoFocus = p.shouldAutoFocus
	local ref = React.useRef(nil)
	local focusGuiObject = useFocusGuiObject()

	React.useEffect(function()
		if not shouldAutoFocus then
			return
		end

		local current = ref.current
		if not current then
			return
		end

		focusGuiObject(current)

		return function()
			focusGuiObject(nil)
		end
	end, { shouldAutoFocus, focusGuiObject })

	local buttons = fn2(notificationCardState, localization, handleActions, ref)

	if #buttons > 0 then
		return (React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
		}, {
			FocusRoot = React.createElement(FocusRoot, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
				isIsolated = true,
				isFocusable = shouldAutoFocus,
				isAutoFocusRoot = shouldAutoFocus,
			}, {
				ActionButtons = buttons and React.createElement(ButtonStack, {
					buttonHeight = DefaultButtonHeight,
					buttons = buttons,
					marginBetween = DefaultContentPadding,
				}),
			}),
		}))
	end
	return nil
end

return NotificationActionsFrame