local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useSelector = require(VirtualEvents.Parent.RoactUtils).Hooks.RoactRodux.useSelector
local useNavigation = require(VirtualEvents.Parent.Navigation).useNavigation
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization

local useStyle = UIBlox.Core.Style.useStyle
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local udim = UDim.new(0, 24)
local udim_2 = UDim.new(0, 12)

local function selectScreenSize(p)
	return p.ScreenSize
end

local function EventNotificationsModal(props)
	local style = useStyle()
	local navigation = useNavigation()
	local screenSize = useSelector(selectScreenSize)

	local localization = useLocalization({
		title = "Feature.VirtualEvents.EnableNotificationsModalTitle",
		body = "Feature.VirtualEvents.EnableNotificationsModalBody",
		notNow = "Feature.VirtualEvents.NotNowButton",
		getNotified = "Feature.VirtualEvents.GetNotifiedButton",
	})

	local callback = React.useCallback(function()
		if props.onClose then
			props.onClose()
		end

		navigation.goBack()
	end, { props.onClose, navigation })

	local onActivated = React.useCallback(function()
		if props.onConfirm then
			props.onConfirm()
		end

		callback()
	end, { props.onConfirm, callback })

	return React.createElement(PartialPageModal, {
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		title = localization.title,
		screenSize = screenSize,
		buttonStackProps = {
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = callback,
						text = localization.notNow,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onActivated,
						text = localization.getNotified,
					},
				},
			},
		},
		contentPadding = udim,
		onCloseClicked = callback,
	}, {
		Wrapper = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = udim_2,
			}),

			Padding = React.createElement("UIPadding", {
				PaddingTop = udim_2 + udim_2,
				PaddingBottom = udim_2,
			}),

			Body = React.createElement(StyledTextLabel, {
				text = localization.body,
				textXAlignment = Enum.TextXAlignment.Center,
				fontStyle = style.Font.Body,
				colorStyle = style.Theme.TextMuted,
				size = UDim2.fromScale(1, 0),
				automaticSize = Enum.AutomaticSize.Y,
				fluidSizing = false,
			}),
		}),
	})
end

return EventNotificationsModal