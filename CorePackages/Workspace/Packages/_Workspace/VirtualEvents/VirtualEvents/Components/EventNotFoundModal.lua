local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useSelector = require(VirtualEvents.Parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization

local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local EmptyState = UIBlox.App.Indicator.EmptyState

local function selectScreenSize(p)
	return p.ScreenSize
end

local function EventNotFoundModal(props)
	local vector = useSelector(selectScreenSize)

	local localization = useLocalization({ notFound = "Feature.VirtualEvents.EventNotFound" })

	return React.createElement(PartialPageModal, {
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		screenSize = vector - Vector2.new(40, 0),
		contentPadding = UDim.new(0, 24),
		onCloseClicked = props.onClose,
	}, {
		Wrapper = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 80),
				PaddingBottom = UDim.new(0, 20),
			}),
			EventNotFound = React.createElement(EmptyState, { text = localization.notFound }),
		}),
	})
end

return EventNotFoundModal