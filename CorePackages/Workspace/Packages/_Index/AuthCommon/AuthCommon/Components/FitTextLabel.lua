local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local Immutable = require(parent.AppCommonLib).Immutable
local GetTextSize = require(parent.Style).GetTextSize
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local FitChildren = require(AuthCommon.Components.FitChildren)

local FitTextLabel = Roact.PureComponent:extend("FitTextLabel")

FitTextLabel.defaultProps = {
	fitAxis = FitChildren.FitAxis.Height,
	maxWidth = nil,
}

function FitTextLabel:init()
	function self.onRef(ref)
		self.ref = ref
	end

	function self.resize(data)
		local fitAxis = self.props.fitAxis
		local maxWidth = self.props.maxWidth

		if fitAxis == FitChildren.FitAxis.Width or fitAxis == FitChildren.FitAxis.Both then
			local udim = UDim.new(0, GetTextSize(data.Text, data.TextSize, data.FontFace, Vector2.new(10000, 10000)).X)

			local height

			if maxWidth ~= nil and maxWidth < udim.Offset then
				udim = UDim.new(0, maxWidth)
				height = UDim.new(
					0,
					GetTextSize(data.Text, data.TextSize, data.FontFace, Vector2.new(udim.Offset, 10000)).Y
				)
			else
				height = fitAxis == FitChildren.FitAxis.Both and UDim.new(0, data.TextSize) or data.Size.Height
			end

			self:setState({
				width = udim,
				height = height,
			})
		else
			local udim = UDim.new(
				0,
				GetTextSize(data.Text, data.TextSize, data.FontFace, Vector2.new(data.AbsoluteSize.X, 10000)).Y
			)

			self:setState({
				width = data.Size.Width,
				height = udim,
			})
		end
	end

	self:setState({ width = nil, height = nil })
end

function FitTextLabel:render()
	local fitAxis = self.props.fitAxis or FitChildren.FitAxis.Height
	local result = Immutable.RemoveFromDictionary(self.props, "fitAxis", "maxWidth", "Font", "FontFace")
	local width = self.state.width
	local height = self.state.height

	if width and height then
		result = Immutable.JoinDictionaries(result, { Size = UDim2.new(width, height) })
	end
	return Roact.createElement(
		"TextLabel",
		Immutable.JoinDictionaries(
			result,
			{
				FontFace = if self.props.FontFace or self.props.Font
					then normalizeFontFace(self.props.FontFace or self.props.Font)
					else nil,
			},
			{
				[Roact.Ref] = self.onRef,
				[Roact.Change.Text] = self.resize,
				[Roact.Change.TextSize] = self.resize,
				[Roact.Change.AbsoluteSize] = fitAxis == FitChildren.FitAxis.Height and self.resize or nil,
				[Roact.Change.FontFace] = self.resize,
			}
		)
	)
end

function FitTextLabel:didMount()
	self.resize(self.ref)
end

return FitTextLabel