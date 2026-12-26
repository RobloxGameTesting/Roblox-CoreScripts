local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local Cryo = require(VirtualEvents.Parent.Cryo)
local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local EventHostName = require(VirtualEvents.Components.EventHostName)
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)
local Foundation = require(VirtualEvents.Parent.Foundation)
local useCursor = Foundation.Hooks.useCursor

local Cell = UIBlox.App.Table.Cell
local CellHeadDetail = UIBlox.App.Table.CellHeadDetail
local CellTailDescription = UIBlox.App.Table.CellTailDescription
local useStyle = UIBlox.Core.Style.useStyle

local v = { size = UDim2.new(1, 0, 0, 52) }

local function EventHostedBy(props)
	props = Cryo.Dictionary.join(v, props)

	local style = useStyle()
	local localization = useLocalization({ hostedBy = "Feature.VirtualEvents.HostedByLabel" })
	local selectionCursor = useCursor(Foundation.Enums.CursorType.RoundedRect)

	local onActivated = React.useCallback(function()
		if props.onActivated then
			props.onActivated(props.host)
		end
	end, { props })

	return React.createElement(Cell, {
		selectionCursor = selectionCursor,
		size = props.size,
		userInteractionEnabled = true,
		horizontalPadding = 0,
		onActivated = onActivated,
		head = React.createElement(CellHeadDetail, {
			labelText = localization.hostedBy,
			labelTextColor = style.Theme.TextDefault,
			labelTextFont = style.Font.Body,
		}),
		tail = React.createElement(CellTailDescription, {
			text = "",
			renderTextOverride = function()
				return React.createElement(EventHostName, { host = props.host })
			end,
			showArrow = true,
		}),
		layoutWraps = true,
	})
end

return EventHostedBy