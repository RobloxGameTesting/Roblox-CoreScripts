local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatDetailsTelemetryEvents = require(AppChat.Components.ChatDetails.ChatDetailsTelemetryEvents)
local ChatDetailsTelemetryLayer = require(AppChat.Telemetry.Layers.ChatDetailsTelemetryLayer)
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local FlexIconWithTextCell = require(AppChat.Components.Cells.FlexIconWithTextCell)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local useIsInExperience = require(AppChat.Hooks.useIsInExperience)

local v = {
	bodyText = "Placeholder body",
	subTitleText = "Placeholder subtitle",
	iconImage = nil,
	cellHeight = 48,
	onActivated = function() end,
}

local function CreateUnfilteredChatCell(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style
	local tokens = useTokens()
	local isInExperience = useIsInExperience()
	local telemetry = useTelemetry(ChatDetailsTelemetryLayer.Context)

	useEffectOnMount(function()
		telemetry.emit(ChatDetailsTelemetryEvents.ChatDetailsCreateUnfilteredChatCellRendered, {})
	end)

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = joined.layoutOrder,
		Size = UDim2.fromScale(1, 0),
	}, {
		CreateUnfilteredChatRow = React.createElement(FlexIconWithTextCell, {
			LayoutOrder = joined.layoutOrder,
			onActivated = joined.onActivated,
			primaryIcon = joined.iconImage,
			showDivider = false,
			Size = UDim2.new(1, 0, 0, joined.cellHeight),
			style = joinedStyle,
			Text = joined.bodyText,
			SubTitleText = joined.subTitleText,
			isDisabled = joined.isLoading,
			BackgroundTransparency = if isInExperience then tokens.Color.None.Transparency else nil,
		}),
	})
end

return CreateUnfilteredChatCell