local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useNavigation = require(VirtualEvents.Parent.Navigation).useNavigation
local useSelector = require(VirtualEvents.Parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local UrlBuilder = require(VirtualEvents.Parent.UrlBuilder).UrlBuilder
local SelectableTextLabel = require(script.Parent.SelectableTextLabel)

local udim = UDim.new(0, 24)
local udim_2 = UDim.new(0, 8)
local udim_3 = UDim.new(0, 2)

local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useStyle = UIBlox.Core.Style.useStyle

local function selectScreenSize(p)
	return p.ScreenSize
end

local function ShareEventModal(props)
	local style = useStyle()
	local screenSize = useSelector(selectScreenSize)
	local navigation = useNavigation()

	local text = React.useMemo(function()
		return UrlBuilder.virtualevents.appsflyer({ eventId = props.virtualEventId })
	end, { props.virtualEventId })

	local localization = useLocalization({
		title = "Feature.VirtualEvents.ShareModalTitle",
		body = "Feature.VirtualEvents.ShareModalBody",
		copyLink = "Feature.VirtualEvents.ShareModalLinkCopy",
		callToAction = "Feature.VirtualEvents.ShareModalCallToAction",
	})

	local onCloseClicked = React.useCallback(function()
		navigation.goBack()

		if props.onClose then
			props.onClose()
		end
	end, { props, navigation })

	local onActivated = React.useCallback(function()
		if props.onCopy then
			props.onCopy(text)
		end
	end, { text, props.onCopy })

	return React.createElement(PartialPageModal, {
		title = localization.title,
		screenSize = screenSize,
		contentPadding = udim,
		onCloseClicked = onCloseClicked,
	}, {
		Wrapper = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = udim,
			}),

			Padding = React.createElement("UIPadding", { PaddingTop = udim }),

			Body = React.createElement(StyledTextLabel, {
				layoutOrder = 1,
				text = localization.body,
				fontStyle = style.Font.Body,
				colorStyle = style.Theme.TextMuted,
				size = UDim2.new(1, 0, 0, 40),
				fluidSizing = false,
			}),

			Deeplink = React.createElement("Frame", {
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
			}, {
				Layout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = udim,
				}),

				Field = React.createElement("Frame", {
					LayoutOrder = 1,
					Size = UDim2.fromScale(0.8, 0) - UDim2.fromOffset(udim.Offset, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = style.Theme.UIMuted.Color,
					BackgroundTransparency = 1,
				}, {
					Corner = React.createElement("UICorner", { CornerRadius = udim_3 }),

					Border = React.createElement("UIStroke", { Color = style.Theme.UIDefault.Color }),

					Padding = React.createElement("UIPadding", {
						PaddingTop = udim_2,
						PaddingRight = udim_2,
						PaddingBottom = udim_2,
						PaddingLeft = udim_2,
					}),

					Label = React.createElement(SelectableTextLabel, {
						fontStyle = style.Font.Body,
						colorStyle = style.Theme.TextMuted,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						Text = text,
					}),
				}),

				Action = React.createElement(Button, {
					buttonType = ButtonType.PrimarySystem,
					layoutOrder = 2,
					text = localization.copyLink,
					size = UDim2.new(0.2, 0, 0, 32),
					onActivated = onActivated,
				}),
			}),
		}),
	})
end

return ShareEventModal