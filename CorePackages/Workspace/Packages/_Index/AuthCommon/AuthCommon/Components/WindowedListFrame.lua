local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)
local ArgCheck = require(parent.ArgCheck)

local Colors = require(parent.Style).Colors

local Graphite = Colors.Graphite

local WindowedListFrame = Roact.PureComponent:extend("WindowedListFrame")

function WindowedListFrame:init()
	self.state = {
		windowStart = 1,
		windowSize = 5,
		topPadding = 0,
	}

	function self.updateWindow(scrollingFrame)
		local props = self.props
		local v = props.ButtonSizeY + 1

		local y = scrollingFrame.AbsoluteSize.Y
		local y2 = scrollingFrame.CanvasPosition.Y

		if y > 0 then
			local windowStart = math.max(1, math.floor(y2 / v) + 1)
			local windowSize = math.floor(y / v) + 2

			if windowStart ~= self.state.windowStart or windowSize ~= self.state.windowSize then
				self:setState({
					windowStart = windowStart,
					windowSize = windowSize,
					topPadding = v * (windowStart - 1),
				})
			end
		end
	end
end

WindowedListFrame.defaultProps = {
	List = {},
	ButtonSizeY = 20,
	ScrollingFrameOffset = 0,
	ListButtonProps = {},
}

function WindowedListFrame:render()
	local props = self.props
	local listButton = props.ListButton
	local listButtonProps = props.ListButtonProps
	local list = props.List

	local len = #list
	local children = {
		Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
		}),
	}

	ArgCheck.isInTypes(listButton, { "function", "table" }, "ListButton prop in WindowedListFrame")
	if listButton then
		local windowStart = self.state.windowStart
		local windowSize = self.state.windowSize

		for i = windowStart, math.min(#list, windowStart + windowSize) do
			local data = list[i]
			local layoutOrder = i + i
			children[layoutOrder] = Roact.createElement(listButton, {
				Size = UDim2.new(1, 0, 0, props.ButtonSizeY),
				LayoutOrder = layoutOrder,
				Data = data,
				ListButtonProps = listButtonProps,
			})
			layoutOrder += 1
			children[layoutOrder] = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = Graphite,
				LayoutOrder = layoutOrder,
				BorderSizePixel = 0,
			})
		end
	end

	return Roact.createElement("ScrollingFrame", {
		Position = UDim2.new(0, 0, 0, props.ScrollingFrameOffset),
		Size = UDim2.new(1, 8, 1, -props.ScrollingFrameOffset),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Graphite,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, len * (props.ButtonSizeY + 1)),
		[Roact.Change.CanvasPosition] = self.updateWindow,
		[Roact.Change.AbsoluteSize] = self.updateWindow,
	}, {
		ListHolder = Roact.createElement("Frame", {
			Size = UDim2.new(1, -8, 0, 1),
			Position = UDim2.new(0, 0, 0, self.state.topPadding),
			BackgroundTransparency = 1,
		}, children),
	})
end

return WindowedListFrame