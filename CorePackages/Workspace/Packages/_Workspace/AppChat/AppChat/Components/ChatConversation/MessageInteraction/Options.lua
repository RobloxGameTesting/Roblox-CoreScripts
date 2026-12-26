local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local BuilderIcons = require(parent.BuilderIcons)
local Cryo = require(parent.Cryo)
local OptionsEnum = require(script.Parent.OptionsEnum)

local FFlagAppChatEnableMessageContextMenu = require(AppChat.Flags.FFlagAppChatEnableMessageContextMenu)
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions
local SignalsMigrationConfig = require(AppChat.Flags.SignalsMigrationConfig)

local v = {
	LayoutOrder = 1,
	isIncoming = false,
	handleEvent = function(_, _, _) end,
	emitImpressionTelemetryEvent = function() end,
}

function Options(options)
	local union = Cryo.Dictionary.union(v, options)
	local tokens = Foundation.Hooks.useTokens()

	React.useEffect(function()
		union.emitImpressionTelemetryEvent()
	end, {})

	local onActivated = React.useCallback(function()
		union.handleEvent(React.Event.Activated, nil, OptionsEnum.Reply)
	end, { union.handleEvent })

	local onActivated2 = React.useCallback(function()
		union.handleEvent(React.Event.Activated, nil, OptionsEnum.MessageContextMenu)
	end, { union.handleEvent })

	local onActivated3 = if FFlagAppChatEnableReactions
		then React.useCallback(function()
			union.handleEvent(React.Event.Activated, nil, OptionsEnum.Reaction)
		end, { union.handleEvent })
		else nil

	local children = {
		Reply = React.createElement(Foundation.IconButton, {
			onActivated = onActivated,
			icon = BuilderIcons.Icon.ArrowThickToRight,
			variant = Foundation.Enums.ButtonVariant.Standard,
			size = Foundation.Enums.InputSize.Medium,
			isCircular = true,
			LayoutOrder = if union.isIncoming then 1 else -1,
		}),
		Reaction = if union.showReactionButton and onActivated3
			then React.createElement(Foundation.IconButton, {
				onActivated = onActivated3,
				icon = BuilderIcons.Icon.CircleFaceEmoji,
				variant = Foundation.Enums.ButtonVariant.Standard,
				size = Foundation.Enums.InputSize.Medium,
				isCircular = true,
				LayoutOrder = if union.isIncoming then 2 else -2,
			})
			else nil,

		MessageContextMenu = if FFlagAppChatEnableMessageContextMenu
			then React.createElement(Foundation.IconButton, {
				onActivated = onActivated2,
				icon = BuilderIcons.Icon.ThreeDotsHorizontal,
				variant = Foundation.Enums.ButtonVariant.Standard,
				size = Foundation.Enums.InputSize.Medium,
				isCircular = true,
				LayoutOrder = if union.isIncoming then 2 else -2,
			})
			else nil,
	}

	if SignalsMigrationConfig.shouldUseViewRecyclerMessageList then
		return React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(),
			LayoutOrder = union.LayoutOrder,
		}, {
			Buttons = React.createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.XY,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.new(),
				},
				Cryo.Dictionary.join(children, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, tokens.Gap.XXSmall),
					}),
				})
			),
		})
	end

	return React.createElement(Foundation.View, {
		tag = "row auto-xy gap-xxsmall",
		LayoutOrder = union.LayoutOrder,
	}, children)
end

return React.memo(Options)