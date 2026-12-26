local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local formatNumberWithShortUnits = require(VirtualEvents.Common.formatNumberWithShortUnits)
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useStyle = UIBlox.Core.Style.useStyle

local iconsstatusgamespeopleplaying_small = Images["icons/status/games/people-playing_small"]

local udim = UDim.new(0, 6)

local function AttendanceCount(props)
	local style = useStyle()
	local localization = useLocalization({
		interested = "Feature.VirtualEvents.AttendanceBeforeEvent",
		attendingNow = "Feature.VirtualEvents.AttendanceDuringEvent",
	})

	local isOngoing = props.eventStatus == "Ongoing"

	return React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = udim,
		}),

		Icon = React.createElement(ImageSetLabel, {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(18, 18),
			Image = iconsstatusgamespeopleplaying_small,
			ImageColor3 = style.Theme.IconEmphasis.Color,
			BackgroundTransparency = 1,
		}),

		Label = React.createElement(StyledTextLabel, {
			layoutOrder = 2,
			fontStyle = style.Font.Header1,
			colorStyle = style.Theme.TextEmphasis,

			text = ("%s %s"):format(
				formatNumberWithShortUnits(if isOngoing then props.attending else props.interested),
				if isOngoing then localization.attendingNow else localization.interested
			),
		}),
	})
end

return AttendanceCount