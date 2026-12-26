local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagExpChatPresetTrayDismissAnalytics = require(ExpChat.Flags.FFlagExpChatPresetTrayDismissAnalytics)
local Config = require(ExpChat.Config)
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local PresetChatButton = require(script.Parent.PresetChatButton)
local PresetChatContainer = require(script.Parent.PresetChatContainer)
local setIsPresetTrayOpen = require(script.Parent.Thunks.setIsPresetTrayOpen)
local FFlagExpChatPresetChatGamepadEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatGamepadEnabled)
local FFlagExpChatPresetFullWidthButtonFixes = require(ExpChat.Flags.FFlagExpChatPresetFullWidthButtonFixes)
local FlyOutWidth = Config.PresetTray.FlyOutWidth
local FlyOutHeight = Config.PresetTray.FlyOutHeight

local function PresetChatFlyOut(props)
	local presetChatStore = GetPresetChatStore(false)
	local isOpen = SignalsReact.useSignalState(presetChatStore.getIsTrayOpen)

	local onPressedOutside = React.useCallback(function()
		setIsPresetTrayOpen(presetChatStore, false)
	end, { presetChatStore })

	React.useEffect(function()
		if not isOpen then
			return
		end

		local inputBeganConnection
		if FFlagExpChatPresetChatGamepadEnabled then
			inputBeganConnection = UserInputService.InputBegan:Connect(function(input, _)
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
					setIsPresetTrayOpen(presetChatStore, false)
				end
			end)
		end

		local menuOpenedConnection = GuiService.MenuOpened:Connect(function()
			if FFlagExpChatPresetTrayDismissAnalytics then
				setIsPresetTrayOpen(presetChatStore, false)
			else
				presetChatStore.setIsTrayOpen(false)
			end
		end)

		return function()
			if inputBeganConnection then
				inputBeganConnection:Disconnect()
			end
			menuOpenedConnection:Disconnect()
		end
	end, { isOpen, presetChatStore })

	return React.createElement(Foundation.Popover.Root, { isOpen = isOpen }, {
		Anchor = React.createElement(Foundation.Popover.Anchor, nil, {
			AnchorWrapper = React.createElement(Foundation.View, {
				tag = "size-0-full auto-x",
				padding = if props.addTopPadding then { top = UDim.new(0, 6) } else nil,

				layout = {
					FillDirection = Enum.FillDirection.Vertical,
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				},
			}, {
				Button = React.createElement(PresetChatButton, {
					fullWidth = props.fullWidthButton,
					size = props.buttonSize,
					isCircular = props.buttonIsCircular,
					targetTextChannel = props.textChannel,
				}),
			}),
		}),
		Content = React.createElement(Foundation.Popover.Content, {
			side = {
				position = if FFlagExpChatPresetFullWidthButtonFixes and props.fullWidthButton
					then Foundation.Enums.PopoverSide.Bottom
					else Foundation.Enums.PopoverSide.Right,
				offset = 7,
			},
			align = {
				position = Foundation.Enums.PopoverAlign.Start,
				offset = if FFlagExpChatPresetFullWidthButtonFixes and props.fullWidthButton then 0 else 3,
			},
			hasArrow = false,
			radius = Foundation.Enums.Radius.Medium,
			onPressedOutside = onPressedOutside,
		}, {
			ContentWrapper = React.createElement(
				Foundation.View,
				{
					Size = UDim2.fromOffset(FlyOutWidth, FlyOutHeight),
				},
				{
					Container = React.createElement(PresetChatContainer, {
						textChannel = props.textChannel,
						compact = true,
						onSendChat = props.onSendChat,
						onSendGlobalChat = props.onSendGlobalChat,
					}),
				}
			),
		}),
	})
end

return React.memo(PresetChatFlyOut)