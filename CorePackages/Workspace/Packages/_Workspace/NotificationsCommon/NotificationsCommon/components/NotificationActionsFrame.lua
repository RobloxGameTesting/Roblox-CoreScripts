local Package = script.Parent.Parent
local context = Package.context
local dependencies = require(Package.dependencies)
local React = require(Package.Parent.React)
local UIBlox = dependencies.UIBlox
local Foundation = require(Package.Parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local kind = require(Package.type)
local ButtonStack = UIBlox.App.Button.ButtonStack
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local constants = require(Package.constants)
local FFlagStreamNotifCTARevamp = require(Package.Flags.FFlagStreamNotifCTARevamp)
local GetFFlagStreamNotifCTARevampExposure = require(Package.Flags.GetFFlagStreamNotifCTARevampExposure)
local GetFStringStreamNotifCTARevampIxpLayer = require(Package.Flags.GetFStringStreamNotifCTARevampIxpLayer)
local IXPServiceWrapper = require(Package.Parent.IxpServiceWrapper).IXPServiceWrapper
local DefaultContentPadding = constants.DefaultContentPadding
local DefaultButtonHeight = constants.DefaultButtonHeight

local useNotificationCardState = require(context.useNotificationCardState)
local useNotificationCardData = require(context.useNotificationCardData)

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

local function fn2(notificationCardState, handleActions, notificationPayload)
	local tokens = useTokens()
	local captionLarge = tokens.Typography.CaptionLarge
	local result = {}
	if notificationCardState then
		for _, item in ipairs(notificationCardState) do
			local v = {
				buttonType = fn(item.buttonStyle), -- inferred equivalent call
				props = {
					text = item.label.text,
					fontStyle = captionLarge,
					onActivated = function()
						if handleActions and notificationPayload then
							handleActions(item, notificationPayload)
						end
					end,
				},
			}
			table.insert(result, v)
		end
	end
	return result
end

local done = false

local function StreamCtaExposureLogger()
	React.useEffect(function()
		local fStringStreamNotifCTARevampIxpLayer = GetFStringStreamNotifCTARevampIxpLayer()
		if done or fStringStreamNotifCTARevampIxpLayer == "" then
			return
		end
		done = true
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(fStringStreamNotifCTARevampIxpLayer)
	end, {})
	return nil
end

local function getFoundationVariant(buttonVariant: string?) -- 1 equivalent call inferred from this helper
	if buttonVariant == "soft_emphasis" then
		return Foundation.Enums.ButtonVariant.SoftEmphasis
	elseif buttonVariant == "alert" then
		return Foundation.Enums.ButtonVariant.Alert
	end
	return Foundation.Enums.ButtonVariant.Standard
end

local function renderFoundationButtons(notificationCardState, handleActions, notificationPayload)
	local children = {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, DefaultContentPadding),
		}),
	}
	for layoutOrder, item in ipairs(notificationCardState) do
		children["Button" .. layoutOrder] = React.createElement(Foundation.Button, {
			LayoutOrder = layoutOrder,
			text = item.label.text,
			variant = getFoundationVariant(item.buttonVariant), -- inferred equivalent call
			size = Foundation.Enums.InputSize.Small,
			fillBehavior = Foundation.Enums.FillBehavior.Fill,
			onActivated = function()
				if handleActions and notificationPayload then
					handleActions(item, notificationPayload)
				end
			end,
		})
	end
	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, children)
end

local function NotificationActionsFrame()
	local notificationCardState = useNotificationCardState("button")
	local notificationCardData = useNotificationCardData()
	local handleActions = notificationCardData.handleActions

	local buttons = fn2(notificationCardState, handleActions, notificationCardData.notificationPayload)
	if #buttons > 0 then
		return (React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 3,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, DefaultContentPadding),
			}),
			ActionButtons = if FFlagStreamNotifCTARevamp
				then renderFoundationButtons(
					notificationCardState,
					handleActions,
					notificationCardData.notificationPayload
				)
				else buttons and React.createElement(ButtonStack, {
					buttonHeight = DefaultButtonHeight,
					buttons = buttons,
					marginBetween = DefaultContentPadding,
				}),
			ExposureLogger =
				if GetFFlagStreamNotifCTARevampExposure() then React.createElement(StreamCtaExposureLogger) else nil,
		}))
	end
	return nil
end

return NotificationActionsFrame