local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local memo = React.memo
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local Label = require(AppChat.Components.Label.Label)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize

local v = {
	onDotsActivated = function() end,
	shouldShowDots = false,
}

function ParticipantEntryRightFrame(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 1, 0),
		[React.Change.AbsoluteSize] = joined[React.Change.AbsoluteSize],
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 22),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 22),
			PaddingRight = UDim.new(0, 22),
		}),
		label = if joined.labelText
			then React.createElement(Label, {
				backgroundColor3 = joinedStyle.Theme.BackgroundContrast.Color,
				backgroundTransparency = joinedStyle.Theme.BackgroundContrast.Transparency,
				bodyText = joined.labelText,
				layoutOrder = 1,
			})
			else nil,

		dots = if joined.shouldShowDots
			then React.createElement("Frame", {
				Size = UDim2.new(0, 20, 1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Name = "dots",
			}, {
				Dots = React.createElement(IconButton, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					icon = IconName.ThreeDotsHorizontal,
					onActivated = joined.onDotsActivated,
					Position = UDim2.fromScale(0.5, 0.5),
					ref = joined.dotsRef,
					Size = UDim2.new(0, 36, 0, 36),
					testId = if FFlagDebugAppChatEnableDomLocators then joined.testId else nil,
					size = IconSize.Medium,
					variant = ButtonVariant.Utility,
				}),
			})
			else nil,
	})
end

return memo(ParticipantEntryRightFrame)