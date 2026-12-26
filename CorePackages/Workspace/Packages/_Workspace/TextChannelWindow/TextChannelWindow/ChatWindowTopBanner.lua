local GuiService = game:GetService("GuiService")

local Package = script.Parent.Parent

local React = require(Package.React)
local useEventConnection = require(Package.ReactUtils).useEventConnection
local Foundation = require(Package.Foundation)
local Signals = require(Package.Signals)
local ChatLineReporting = require(Package.ChatLineReporting)
local ChatLineReportRoot = ChatLineReporting.ChatLineReportRoot
local Constants = ChatLineReporting.Constants

local useInExperienceLocalization = require(Package.ChatUIPrimitives).Hooks.useInExperienceLocalization
local useDismissOnEscapeOrMenu = require(Package.ChatUIPrimitives).Hooks.useDismissOnEscapeOrMenu
local ReportMenuFocusRoot = require(script.Parent.ReportMenuFocusRoot)
local FFlagExpChatTCWMemoizeTopBannerView = require(script.Parent.Flags.FFlagExpChatTCWMemoizeTopBannerView)

local stops = {
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
}

local View = Foundation.View
local Icon = Foundation.Icon
local Menu = Foundation.Menu
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local function mapMessagesForReport(list, textChannel)
	local result = table.create(#list)
	for _, item in list do
		if item.messageType == "user" then
			table.insert(result, {
				userId = item.senderUserId,
				text = item.content,
				textChannel = textChannel,
				messageId = item.messageId,
				prefixText = item.prefixText,
			})
		end
	end
	return result
end

local function TopBannerView(props)
	useDismissOnEscapeOrMenu(props.focusNavEnabled == true and props.isOpen, props.onPressedOutside)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, Constants.TopBannerSize),
		BackgroundTransparency = 1,
		ZIndex = props.ZIndex,
	}, {
		Menu = React.createElement(Menu, {
			isOpen = props.isOpen,
			items = props.items,
			size = InputSize.Medium,
			side = PopoverSide.Right,
			align = PopoverAlign.Start,
			onPressedOutside = props.onPressedOutside,
			Position = UDim2.new(1, Constants.IconButtonPositionXOffset, 0, 0),
			ref = if props.focusNavEnabled then props.menuContentRef else nil,
			selectionGroup = if props.focusNavEnabled then stops else nil,
		}, {
			Button = React.createElement(View, {
				Size = UDim2.fromOffset(Constants.IconButtonSize, Constants.IconButtonSize),
				tag = "align-x-center align-y-center radius-medium",
				onActivated = props.onTriggerActivated,
				ref = if props.focusNavEnabled then props.triggerRef else nil,
			}, {
				icon = React.createElement(Icon, {
					name = IconName.ThreeDotsHorizontal,
					size = IconSize.Large,
				}),
			}),
		}),
	})
end

local v = if FFlagExpChatTCWMemoizeTopBannerView then React.memo(TopBannerView) else TopBannerView

local function TopBannerFocusNav(props)
	local isOpen = props.isOpen
	local onOpenChanged = props.onOpenChanged
	React.useEffect(function()
		if onOpenChanged then
			onOpenChanged(isOpen)
		end
	end, { isOpen, onOpenChanged })

	local render = React.useCallback(
		function(p)
			return React.createElement(v, {
				ZIndex = props.ZIndex,
				isOpen = props.isOpen,
				items = props.items,
				onTriggerActivated = props.onTriggerActivated,
				onPressedOutside = props.onPressedOutside,
				focusNavEnabled = props.focusNavEnabled,
				menuContentRef = p.containerRef,
				triggerRef = p.triggerRef,
			})
		end,
		{
			props.ZIndex,
			props.isOpen,
			props.items,
			props.onTriggerActivated,
			props.onPressedOutside,
			props.focusNavEnabled,
		}
	)

	return React.createElement(ReportMenuFocusRoot, {
		isOpen = props.isOpen,
		render = render,
	})
end

local function ChatWindowTopBanner(props)
	local inExperienceLocalization = useInExperienceLocalization()
	local isOpen, setIsOpen = React.useState(false)

	useEventConnection(GuiService:GetPropertyChangedSignal("MenuIsOpen"), function()
		if GuiService.MenuIsOpen then
			setIsOpen(false)
		end
	end)

	local text = inExperienceLocalization("Feature.ReportAbuse.Action.EnterChatLineReporting")

	local onTriggerActivated = React.useCallback(function()
		setIsOpen(not isOpen)
	end, { isOpen })

	local onPressedOutside = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local onActivated = React.useCallback(function()
		local messagesSignal = if props.messagesSignal then props.messagesSignal(false) else {}
		ChatLineReportRoot.initialize(mapMessagesForReport(messagesSignal, props.targetChannel))
		setIsOpen(false)
	end, { props.messagesSignal, props.targetChannel })

	local items = React.useMemo(function()
		return {
			{
				id = "report",
				icon = IconName.SpeechBubbleExclamation,
				text = text,
				onActivated = onActivated,
			},
		}
	end, { text, onActivated })

	return React.createElement(TopBannerFocusNav, {
		ZIndex = props.ZIndex,
		isOpen = isOpen,
		items = items,
		onTriggerActivated = onTriggerActivated,
		onPressedOutside = onPressedOutside,
		focusNavEnabled = props.focusNavEnabled,
		onOpenChanged = props.onOpenChanged,
	})
end

return React.memo(ChatWindowTopBanner)