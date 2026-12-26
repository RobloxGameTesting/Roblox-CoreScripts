local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)

local withStyle = require(parent3.Core.Style.withStyle)

local ControllerBarHint = require(script.Parent.ControllerBarHint)

local GetTextSize = require(parent3.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent3.Core.Text.GetFontFromFontStyle)

local ControllerBarHintInternalPadding = require(script.Parent.BarConstants).ControllerBarHintInternalPadding
local DefaultKeyLabelSize = require(parent2.Menu.MenuConstants).DefaultKeyLabelSize

local ControllerBar = Roact.PureComponent:extend("ControllerBar")

local leftHint = t.strictInterface({
	keyCode = t.enum(Enum.KeyCode),

	text = t.string,
})

ControllerBar.validateProps = t.strictInterface({
	leftHint = leftHint,
	rightHints = t.optional(t.map(t.number, leftHint)),
})

function ControllerBar:init()
	self.state = {
		controllerBarWidth = 0,
		hintStringsConcat = nil,
		requiredSpace = nil,
		hintRatios = nil,
	}
end

function ControllerBar:calculateHintRatios(rightHints)
	local sum = 84
	local text = ""

	local result = {}
	local sum2 = 0
	local joined = Cryo.List.join({ self }, rightHints or {})
	for _, v in ipairs(joined) do
		result[v.text] = GetTextSize(
			v.text,
			17,
			Enum.Font.ArialBold,
			Vector2.new(10000, 10000)
		).X

		sum2 += result[v.text]

		sum = sum + DefaultKeyLabelSize + ControllerBarHintInternalPadding

		text ..= v.text
	end

	for k, v in pairs(result) do
		result[k] = v / sum2
	end

	sum += math.max(#joined - 2, 0) * 40

	return result, sum, text
end

function ControllerBar.getDerivedStateFromProps(props)
	local hintRatios, requiredSpace, hintStringsConcat = ControllerBar.calculateHintRatios(
		props.leftHint,
		props.rightHints
	)

	return {
		hintRatios = hintRatios,
		requiredSpace = requiredSpace,
		hintStringsConcat = hintStringsConcat,
	}
end

function ControllerBar:calculateHintSize(controllerBarWidth, font)
	local difference = controllerBarWidth - self.state.requiredSpace

	local max = font.Header2.RelativeSize * font.BaseSize
	local min = font.Header2.RelativeMinSize * font.BaseSize

	local x = GetTextSize(
		self.state.hintStringsConcat,
		min,
		GetFontFromFontStyle(font.Header2),
		Vector2.new(10000, 10000)
	).X

	if difference >= x then
		local x2 = GetTextSize(
			self.state.hintStringsConcat,
			max,
			GetFontFromFontStyle(font.Header2),
			Vector2.new(10000, 10000)
		).X
		local ratio = (max - min) / (x2 - x)
		local difference2 = max - ratio * x2

		return nil, math.clamp(difference * ratio + difference2, min, max)
	end

	local result = {}
	for k, hintRatio in pairs(self.state.hintRatios) do
		result[k] = hintRatio * difference
	end

	return result
end

function ControllerBar:render()
	return withStyle(function(p)
		local theme = p.Theme

		local hintSize, hintTextSize = self:calculateHintSize(self.state.controllerBarWidth, p.Font)

		local function makeHint(leftHint, p)
			local joined = Cryo.Dictionary.join(leftHint, {
				key = "Hint" .. tostring(p),
				hintTextSize = hintTextSize,
				maxWidth = hintSize and hintSize[leftHint.text] or nil,
			})

			return Roact.createElement(ControllerBarHint, joined)
		end

		local fragment
		if self.props.rightHints then
			fragment = Roact.createFragment(Cryo.List.map(self.props.rightHints, makeHint))
		end

		return Roact.createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundTransparency = theme.BackgroundUIContrast.Transparency,
			BackgroundColor3 = theme.BackgroundUIContrast.Color,
			Size = UDim2.new(1, 0, 0, 72),
			Position = UDim2.fromScale(0, 1),
			AnchorPoint = Vector2.new(0, 1),
			[Roact.Change.AbsoluteSize] = function(guiObject)
				self:setState({ controllerBarWidth = guiObject.AbsoluteSize.X })
			end,
			[Roact.Event.AncestryChanged] = function(guiObject)
				self:setState({ controllerBarWidth = guiObject.AbsoluteSize.X })
			end,
		}, {
			Padding = Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 24),
				PaddingRight = UDim.new(0, 24),
			}),

			LeftFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.5, 1),
			}, {
				Roact.createElement("UIListLayout", {
					key = "Layout",

					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 40),
				}),

				makeHint(self.props.leftHint, "Left"),
			}),

			RightFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.5, 1),
				Position = UDim2.fromScale(1, 0),
				AnchorPoint = Vector2.new(1, 0),
			}, {
				Layout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 40),
				}),
				RightHints = fragment,
			}),
		})
	end)
end

return ControllerBar