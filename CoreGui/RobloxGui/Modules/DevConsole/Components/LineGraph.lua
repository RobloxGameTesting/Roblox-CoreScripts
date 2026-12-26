local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local LineGraphHoverDisplay = require(script.Parent.LineGraphHoverDisplay)

local Constants = require(script.Parent.Parent.Constants)
local Text = Constants.Color.Text
local HighlightBlue = Constants.Color.HighlightBlue
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor

local PointWidth = Constants.Graph.PointWidth
local PointOffset = Constants.Graph.PointOffset
local Padding = Constants.Graph.Padding
local Scale = Constants.Graph.Scale
local InnerPaddingY = Constants.Graph.InnerPaddingY
local InnerScaleY = Constants.Graph.InnerScaleY
local TextPadding = Constants.Graph.TextPadding

local LineGraph = Roact.Component:extend("LineGraph")

function LineGraph:init()
	function self.onGraphInputChanged(_, input)
		if input.UserInputType == Enum.UserInputType.MouseMovement and not self.state.holdPos then
			self:setState({ inputPosition = input.Position })
		end
	end

	function self.onGraphInputEnded(_, input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			if not self.state.holdPos then
				self:setState({ inputPosition = false })
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			self:setState({
				holdPos = not self.state.holdPos,
			})
		end
	end

	self.graphRef = Roact.createRef()
	self.state = { selectedTimeStamps = {} }
end

function LineGraph:didUpdate()
	if self.state.absGraphSize ~= self.graphRef.current.AbsoluteSize then
		local absoluteSize = self.graphRef.current.AbsoluteSize
		local absolutePosition = self.graphRef.current.AbsolutePosition

		self:setState({
			absGraphSize = absoluteSize,
			absGraphPos = absolutePosition,
		})
	end
end

function LineGraph:didMount()
	local absoluteSize = self.graphRef.current.AbsoluteSize
	local absolutePosition = self.graphRef.current.AbsolutePosition

	self:setState({
		absGraphSize = absoluteSize,
		absGraphPos = absolutePosition,
	})
end

function LineGraph:render()
	local size = self.props.size
	local pos = self.props.pos

	local graphData = self.props.graphData

	local getX = self.props.getX
	local getY = self.props.getY

	local stringFormatX = self.props.stringFormatX
	local stringFormatY = self.props.stringFormatY

	local axisLabelX = self.props.axisLabelX
	local axisLabelY = self.props.axisLabelY

	local layoutOrder = self.props.layoutOrder

	local inputPosition = self.state.inputPosition
	local absGraphSize = self.state.absGraphSize
	local absGraphPos = self.state.absGraphPos

	local x = getX(graphData:back())
	local x2 = getX(graphData:front())
	local maxY = self.props.maxY
	local minY = self.props.minY

	local hoverLineY

	local children = ({})
	if absGraphSize then
		local list = {}
		local iterator = graphData:iterator()
		local data = iterator:next()
		while data do
			local y = getY(data)
			local x3 = getX(data)

			local difference = x - x2
			local x4 = difference > 0 and (x3 - x2) / difference or 0

			local difference2 = maxY - minY
			local y2 = difference2 > 0 and (y - minY) / difference2 or 1

			local v = {
				X = x4,
				Y = y2,
				data = data,
			}

			table.insert(list, v)

			data = iterator:next()
		end

		for i = 2, #list do
			local xOffset = list[i].X * absGraphSize.X
			local product = list[i].Y * absGraphSize.Y * InnerScaleY
			local product2 = list[i - 1].X * absGraphSize.X
			local product3 = list[i - 1].Y * absGraphSize.Y * InnerScaleY

			if xOffset ~= product2 then
				local midpoint = (xOffset + product2) / 2
				local midpoint2 = (product + product3) / 2

				local x3 = xOffset - product2
				local y = product - product3

				local xOffset2 = math.sqrt(x3 * x3 + y * y)
				local v = math.deg(math.atan2(y, x3))

				table.insert(
					children,
					Roact.createElement("Frame", {
						Size = UDim2.new(0, xOffset2, 0, LineWidth),
						Position = UDim2.new(0, midpoint - xOffset2 / 2, 1 - InnerPaddingY, -midpoint2),
						BackgroundColor3 = HighlightBlue,
						BorderSizePixel = 0,
						Rotation = -v,
					})
				)

				table.insert(
					children,
					Roact.createElement("Frame", {
						Size = UDim2.new(0, PointWidth, 0, PointWidth),
						Position = UDim2.new(0, xOffset, 1 - InnerPaddingY, -product - PointOffset),
						BackgroundColor3 = HighlightBlue,
						BorderSizePixel = 0,
					})
				)

				if inputPosition then
					local dx = inputPosition.X - absGraphPos.X
					if xOffset > dx and product2 < dx then
						local x4 = getX(list[i].data)
						local x5 = getX(list[i - 1].data)
						local y2 = getY(list[i].data)
						local y3 = getY(list[i - 1].data)

						local ratio = (dx - product2) / x3
						hoverLineY = product3 + y * ratio

						local hoverValX = (x4 - x5) * ratio + x5
						local hoverValY = (y2 - y3) * ratio + y3

						children.HoverDetails = Roact.createElement(LineGraphHoverDisplay, {
							hoverLineX = dx,
							hoverLineY = hoverLineY,
							hoverValX = hoverValX,
							hoverValY = hoverValY,
							stringFormatX = stringFormatX,
							stringFormatY = stringFormatY,
						})
					end
				end
			end
		end

		if #list > 0 then
			local product = list[#list].Y * absGraphSize.Y * InnerScaleY
			local y = getY(list[#list].data)

			local flag = not (hoverLineY and math.abs(product - hoverLineY) < 10)

			local v = hoverLineY and math.abs(hoverLineY) < 10
			local flag2 = not (v or math.abs(product) < 10)

			if flag then
				children.LatestEntryLine = Roact.createElement("Frame", {
					Size = UDim2.new(1, TextPadding, 0, LineWidth),
					Position = UDim2.new(0, -TextPadding, 1 - InnerPaddingY, -product),
					BackgroundColor3 = LineColor,
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
				})

				children.LatestEntryText = Roact.createElement("TextLabel", {
					Text = stringFormatY and stringFormatY(y) or y,
					TextColor3 = Text,
					TextXAlignment = Enum.TextXAlignment.Right,

					Position = UDim2.new(0, -TextPadding - 2, 1 - InnerPaddingY, -product),
					BackgroundTransparency = 1,
				})
			end

			if flag2 then
				children.AxisTextY0 = Roact.createElement("TextLabel", {
					Text = stringFormatY and stringFormatY(minY) or minY,
					TextColor3 = Text,
					TextXAlignment = Enum.TextXAlignment.Right,

					Position = UDim2.new(0, -TextPadding - 2, 1 - InnerPaddingY, 0),
					BackgroundTransparency = 1,
				})
			end

			children.AxisX = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, LineWidth),
				Position = UDim2.new(0, 0, 1, 0),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			})
			children.AxisY = Roact.createElement("Frame", {
				Size = UDim2.new(0, LineWidth, 1, 0),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			})
		end
	end

	local yOffset = 2 * TextPadding + 2

	return Roact.createElement("Frame", {
		Size = size,
		Position = pos,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		name = Roact.createElement("TextLabel", {
			Text = axisLabelY,
			TextColor3 = Text,
			TextXAlignment = Enum.TextXAlignment.Left,

			Position = UDim2.new(Padding, 0, Padding, -TextPadding),
			BackgroundTransparency = 1,
		}),

		minX = Roact.createElement("TextLabel", {
			Text = stringFormatX and stringFormatX(x2) or x2,
			TextColor3 = Text,
			TextXAlignment = Enum.TextXAlignment.Center,

			Position = UDim2.new(Padding, 0, Padding + Scale, yOffset),
			BackgroundTransparency = 1,
		}),

		maxX = Roact.createElement("TextLabel", {
			Text = stringFormatX and stringFormatX(x) or x,
			TextColor3 = Text,
			TextXAlignment = Enum.TextXAlignment.Center,

			Position = UDim2.new(Padding + Scale, 0, Padding + Scale, yOffset),
			BackgroundTransparency = 1,
		}),

		axisLabelX = Roact.createElement("TextLabel", {
			Text = axisLabelX,
			TextColor3 = Text,
			TextXAlignment = Enum.TextXAlignment.Center,

			Position = UDim2.new(0.5, 0, Padding + Scale, yOffset),
			BackgroundTransparency = 1,
		}),

		graph = Roact.createElement("Frame", {
			Position = UDim2.new(Padding, 0, Padding, 0),
			Size = UDim2.new(Scale, 0, Scale, 0),
			BackgroundTransparency = 1,

			[Roact.Ref] = self.graphRef,

			[Roact.Event.InputChanged] = self.onGraphInputChanged,
			[Roact.Event.InputEnded] = self.onGraphInputEnded,
		}, children),
	})
end

return LineGraph