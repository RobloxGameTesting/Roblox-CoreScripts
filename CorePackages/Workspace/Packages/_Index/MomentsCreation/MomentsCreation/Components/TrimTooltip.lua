local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Text = Foundation.Text
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local getFormatTime = require(MomentsCreation.Utils.getFormatTime)

local DragHandle = require(MomentsCreation.Enums.DragHandle)

local function TrimTooltip(props)
	local tokens = useTokens()

	local isLeftHandle = props.activeHandle == DragHandle.LeftHandle or props.activeHandle == DragHandle.RightHandle
	if not isLeftHandle or not props.timeLength then
		return nil
	end

	local handlePosition
	if props.activeHandle == DragHandle.LeftHandle then
		handlePosition = props.leftHandlePosition
	elseif props.activeHandle == DragHandle.RightHandle then
		handlePosition = props.rightHandlePosition
	end

	if handlePosition == nil then
		return nil
	end

	local timeLength = props.timeLength

	return React.createElement(View, {
		tag = "col align-x-center align-y-bottom gap-xsmall anchor-bottom-center",
		Position = handlePosition:map(function(xScale: number)
			return UDim2.new(xScale, 0, 0, -tokens.Padding.Small)
		end),
	}, {
		TextContainer = React.createElement(
			View,
			{ tag = "anchor-center-center size-1600-800 radius-small bg-system-contrast", LayoutOrder = 1 },
			{
				TimeText = React.createElement(Text, {
					tag = "position-center-center anchor-center-center auto-xy text-caption-medium content-inverse-default",
					Text = handlePosition:map(function(value: number)
						return getFormatTime(value * timeLength)
					end),
				}),
			}
		),

		VerticalBar = React.createElement(View, {
			tag = "anchor-center-center size-50-300 bg-system-contrast",
			LayoutOrder = 2,
		}),
	})
end

return TrimTooltip