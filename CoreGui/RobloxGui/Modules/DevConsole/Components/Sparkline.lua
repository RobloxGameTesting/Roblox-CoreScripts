local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local HighlightBlue = Constants.Color.HighlightBlue
local udim = UDim2.fromOffset(52, 13)

local Sparkline = Roact.Component:extend("Sparkline")

function Sparkline:init()
	self.graphRef = Roact.createRef()
	self.state = { absSize = nil }
end

function Sparkline:didMount()
	self:setState({ absSize = self.graphRef.current.AbsoluteSize })
end

function Sparkline:didUpdate()
	local absoluteSize = self.graphRef.current.AbsoluteSize
	if self.state.absSize ~= absoluteSize then
		self:setState({ absSize = absoluteSize })
	end
end

function Sparkline:render()
	local dataSet = self.props.dataSet
	local getY = self.props.getY
	local minY = self.props.minY
	local maxY = self.props.maxY
	local color = self.props.color or HighlightBlue
	local absSize = self.state.absSize

	local children = {}
	if absSize and dataSet then
		local list = {}
		local iterator = dataSet:iterator()
		local result = iterator:next()
		while result do
			table.insert(list, getY(result))
			result = iterator:next()
		end

		local difference = maxY - minY
		local len = #list
		for i = 2, len do
			local v = difference > 0 and (list[i] - minY) / difference or 0.5
			local v2 = difference > 0 and (list[i - 1] - minY) / difference or 0.5

			local product = (i - 1) / (len - 1) * absSize.X
			local product2 = (i - 2) / (len - 1) * absSize.X
			local product3 = v * absSize.Y
			local product4 = v2 * absSize.Y

			local midpoint = (product + product2) / 2
			local midpoint2 = (product3 + product4) / 2
			local x = product - product2
			local y = product3 - product4

			local xOffset = math.sqrt(x * x + y * y)
			local v3 = math.deg(math.atan2(y, x))

			children["seg" .. i] = Roact.createElement("Frame", {
				Size = UDim2.new(0, xOffset, 0, LineWidth),
				Position = UDim2.new(0, midpoint - xOffset / 2, 1, -midpoint2),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Rotation = -v3,
			})
		end
	end

	return Roact.createElement("Frame", {
		Size = self.props.size or udim,
		Position = self.props.pos,
		LayoutOrder = self.props.layoutOrder,
		BackgroundTransparency = 1,
		[Roact.Ref] = self.graphRef,
	}, children)
end

return Sparkline