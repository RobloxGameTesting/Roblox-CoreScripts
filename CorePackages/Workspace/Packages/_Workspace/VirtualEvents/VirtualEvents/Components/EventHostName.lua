local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)

local useStyle = UIBlox.Core.Style.useStyle
local EmojiTextLabel = UIBlox.Core.Text.EmojiTextLabel
local Emoji = UIBlox.App.Emoji.Enum.Emoji

local function EventHostName(props)
	local style = useStyle()
	local verified = if props.host.hasVerifiedBadge then Emoji.Verified else nil

	local state, setState = React.useState(0)

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.TextSize)
	end, { setState })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		Layout = React.createElement("UIListLayout", {
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),

		UserImage = React.createElement("ImageLabel", {
			LayoutOrder = 1,
			BackgroundColor3 = style.Theme.Badge.Color,
			BackgroundTransparency = style.Theme.Badge.Transparency,
			Image = string.format(
				"rbxthumb://type=%s&id=%i&w=150&h=150",
				props.host.hostType == "group" and "GroupIcon" or "AvatarHeadShot",
				props.host.hostId
			),
			Size = if props.changeHostImageSize then UDim2.fromOffset(32, 32) else UDim2.fromOffset(state, state),
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		}),

		EmojiName = React.createElement(EmojiTextLabel, {
			Text = props.host.hostName,
			LayoutOrder = 2,
			emoji = verified,
			fontStyle = style.Font.Header2,
			colorStyle = style.Theme.TextEmphasis,
			[React.Change.AbsoluteSize] = callback,
		}),

		EmojiToArrowMargin = if verified
			then React.createElement("Frame", {
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(state - 4, 0),
			})
			else nil,
	})
end

return EventHostName