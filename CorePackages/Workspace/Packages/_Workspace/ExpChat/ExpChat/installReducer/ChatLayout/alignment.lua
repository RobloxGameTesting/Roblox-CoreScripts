local GuiService = game:GetService("GuiService")
local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary

local Actions = ExpChat.Actions
local ChatLayoutHorizontalAlignmentChanged = require(Actions.ChatLayoutHorizontalAlignmentChanged)
local ChatLayoutVerticalAlignmentChanged = require(Actions.ChatLayoutVerticalAlignmentChanged)
local ChatLayoutOffsetsChanged = require(Actions.ChatLayoutOffsetsChanged)
local ChatLayoutOffsetsReset = require(Actions.ChatLayoutOffsetsReset)
local FFlagExpChatWindowLayoutRules = require(ExpChat.Flags.FFlagExpChatWindowLayoutRules)

local y = GuiService:GetGuiInset().Y

local state = {
	Position = UDim2.new(0, 8, 0, 4),
	AnchorPoint = Vector2.new(0, 0),
	UIListLayoutVerticalAlignment = Enum.VerticalAlignment.Top,
}

if FFlagExpChatWindowLayoutRules then
	state.HorizontalAlignment = Enum.HorizontalAlignment.Left
	state.VerticalAlignment = Enum.VerticalAlignment.Top
	state.HorizontalOffset = 8
	state.VerticalOffset = 4
end

local reducer
reducer = Rodux.createReducer(state, {
	[ChatLayoutHorizontalAlignmentChanged.name] = function(props, p)
		local position = props.Position
		local anchorPoint = props.AnchorPoint

		local horizontalOffset = if FFlagExpChatWindowLayoutRules then props.HorizontalOffset else 8

		if p.value == Enum.HorizontalAlignment.Left then
			position = UDim2.new(0, horizontalOffset, position.Y.Scale, position.Y.Offset)
			anchorPoint = Vector2.new(0, anchorPoint.Y)
		elseif p.value == Enum.HorizontalAlignment.Center then
			position = UDim2.new(0.5, 0, position.Y.Scale, position.Y.Offset)
			anchorPoint = Vector2.new(0.5, anchorPoint.Y)
		elseif p.value == Enum.HorizontalAlignment.Right then
			position = UDim2.new(1, -horizontalOffset, position.Y.Scale, position.Y.Offset)
			anchorPoint = Vector2.new(1, anchorPoint.Y)
		end

		return Dictionary.join(props, {
			Position = position,
			AnchorPoint = anchorPoint,
			HorizontalAlignment = if FFlagExpChatWindowLayoutRules then p.value else nil,
		})
	end,

	[ChatLayoutVerticalAlignmentChanged.name] = function(props, p)
		local position = props.Position
		local anchorPoint = props.AnchorPoint

		local verticalOffset = if FFlagExpChatWindowLayoutRules then props.VerticalOffset else 4

		if p.value == Enum.VerticalAlignment.Top then
			position = UDim2.new(position.X.Scale, position.X.Offset, 0, verticalOffset)
			anchorPoint = Vector2.new(anchorPoint.X, 0)
		elseif p.value == Enum.VerticalAlignment.Center then
			position = UDim2.new(position.X.Scale, position.X.Offset, 0.5, -y)
			anchorPoint = Vector2.new(anchorPoint.X, 0.5)
		elseif p.value == Enum.VerticalAlignment.Bottom then
			position = UDim2.new(position.X.Scale, position.X.Offset, 1, -verticalOffset)
			anchorPoint = Vector2.new(anchorPoint.X, 1)
		end

		return Dictionary.join(props, {
			Position = position,
			AnchorPoint = anchorPoint,
			UIListLayoutVerticalAlignment = p.value,
			VerticalAlignment = if FFlagExpChatWindowLayoutRules then p.value else nil,
		})
	end,

	[ChatLayoutOffsetsChanged.name] = function(p, p2)
		local joined = Dictionary.join(p, p2.offsets)

		local result = reducer(joined, ChatLayoutHorizontalAlignmentChanged(joined.HorizontalAlignment))
		return reducer(result, ChatLayoutVerticalAlignmentChanged(joined.VerticalAlignment))
	end,

	[ChatLayoutOffsetsReset.name] = function(p)
		return reducer(
			p,
			ChatLayoutOffsetsChanged({ HorizontalOffset = 8, VerticalOffset = 4 })
		)
	end,
})

return reducer