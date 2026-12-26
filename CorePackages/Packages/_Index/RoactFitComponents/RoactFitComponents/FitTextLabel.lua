-- 13 of 13 functions are the same as in RoactFitComponents 2.1.1 (Roblox, MIT) and take their names from there

local root = script.Parent
local Packages = root.Parent

local Cryo = require(Packages.Cryo)
local Roact = require(Packages.Roact)

local success, value = pcall(function()
	return game:GetEngineFeature("TextBoundsRoundUp")
end)
local EngineFeatureTextBoundsRoundUp = success and value

local TextService = game:GetService("TextService")
local function getTextHeight(text, fontSize, font, widthCap)
	if EngineFeatureTextBoundsRoundUp then
		return TextService:GetTextSize(text, fontSize, font, Vector2.new(widthCap, 10000)).Y
	end
	return TextService:GetTextSize(text, fontSize, font, Vector2.new(widthCap, 10000)).Y + 2
end

local function getTextWidth(text, fontSize, font)
	if EngineFeatureTextBoundsRoundUp then
		return TextService:GetTextSize(text, fontSize, font, Vector2.new(10000, 10000)).X
	end
	return TextService:GetTextSize(text, fontSize, font, Vector2.new(10000, 10000)).X + 2
end

local function getFontTextBoundsAsync(text, fontSize, font, width)
	local params = Instance.new("GetTextBoundsParams")
	params.Text = text
	params.Font = font
	params.Size = fontSize
	params.Width = width

	local success, bounds = pcall(function()
		return TextService:GetTextBoundsAsync(params)
	end)
	params:Destroy()

	if success and typeof(bounds) == "Vector2" then
		return bounds
	end

	return nil
end

local Width = { FitToText = {} }

local FitTextLabel = Roact.PureComponent:extend("FitTextLabel")

FitTextLabel.defaultProps = {
	Font = Enum.Font.SourceSans,
	Text = "Label",
	TextSize = 12,
	TextWrapped = true,
	maximumWidth = math.huge,
}

function FitTextLabel:init()
	self.measurementId = 0
	self.mounted = false

	if Roact.Ref == "ref" then
		self.frameRef = self.props.forwardedRef or Roact.createRef()
	else
		self.frameRef = self.props[Roact.Ref] or Roact.createRef()
	end

	function self.onResize()
		if not self.frameRef.current then
			return
		end

		if typeof(self.props.Font) == "Font" then
			self:__resizeForFont(self.frameRef.current)
		else
			self.measurementId += 1
			self.frameRef.current.Size = self:__getSize(self.frameRef.current)
		end
	end
end

function FitTextLabel:render()
	local instanceType = self.props.onActivated and "TextButton" or "TextLabel"
	return Roact.createElement(instanceType, self:__getFilteredProps())
end

function FitTextLabel:didMount()
	self.mounted = true
	self.onResize()
end

function FitTextLabel:didUpdate()
	self.onResize()
end

function FitTextLabel:willUnmount()
	self.mounted = false
	self.measurementId += 1
end

function FitTextLabel:__getFilteredProps()
	local initialWidth = typeof(self.props.width) == "UDim" and self.props.width or UDim.new(0, 0)
	local filteredProps = {
		width = Cryo.None,
		maximumWidth = Cryo.None,
		onActivated = Cryo.None,
		forwardedRef = Cryo.None,
		Size = UDim2.new(initialWidth, UDim.new(0, 0)),
		[Roact.Ref] = self.frameRef,

		[Roact.Children] = Cryo.Dictionary.join(self.props[Roact.Children] or {}, {
			sizeConstraint = self.props.maximumWidth < math.huge
				and Roact.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(self.props.maximumWidth, math.huge),
				}),
		}),

		[Roact.Event.Activated] = self.props.onActivated,

		[Roact.Change.AbsoluteSize] = function(rbx)
			if self.props[Roact.Change.AbsoluteSize] then
				self.props[Roact.Change.AbsoluteSize](rbx)
			end
			self.onResize()
		end,
	}

	if typeof(self.props.Font) == "Font" then
		filteredProps.Font = Cryo.None
		filteredProps.FontFace = self.props.Font
	end

	return Cryo.Dictionary.join(self.props, filteredProps)
end

function FitTextLabel:__resizeForFont(rbx)
	self.measurementId += 1
	local measurementId = self.measurementId

	local text = self.props.Text
	local fontSize = self.props.TextSize
	local font = self.props.Font
	local maximumWidth = self.props.maximumWidth
	local width = self.props.width
	local widthCap = math.max(maximumWidth < math.huge and maximumWidth or 0, rbx.AbsoluteSize.X)

	task.spawn(function()
		if width == Width.FitToText then
			local widthBounds = getFontTextBoundsAsync(text, fontSize, font, 10000)
			width = UDim.new(0, widthBounds and math.min(math.ceil(widthBounds.X), maximumWidth) or 0)
		end

		if not self.mounted or self.measurementId ~= measurementId then
			return
		end

		local heightBounds = getFontTextBoundsAsync(text, fontSize, font, widthCap)
		local textHeight = heightBounds and math.ceil(heightBounds.Y) or fontSize

		if not self.mounted or self.measurementId ~= measurementId or not self.frameRef.current then
			return
		end

		self.frameRef.current.Size = UDim2.new(width, UDim.new(0, textHeight))
	end)
end

function FitTextLabel:__getSize(rbx): UDim2
	local maximumWidth = self.props.maximumWidth
	local width = self.props.width
	if width == Width.FitToText then
		local textWidth = getTextWidth(self.props.Text, self.props.TextSize, self.props.Font)
		width = UDim.new(0, math.min(textWidth, maximumWidth))
	end

	local widthCap = math.max(maximumWidth < math.huge and maximumWidth or 0, rbx.AbsoluteSize.X)
	local textHeight = getTextHeight(
		self.props.Text,
		self.props.TextSize,
		self.props.Font,
		widthCap
	)

	return UDim2.new(width, UDim.new(0, textHeight))
end

local FitTextLabelForwardRef = if Roact.Ref == "ref"
	then Roact.forwardRef(function(props, ref)
		return Roact.createElement(FitTextLabel, Cryo.Dictionary.join(props, { forwardedRef = ref }))
	end)
	else FitTextLabel

FitTextLabelForwardRef.Width = Width

return FitTextLabelForwardRef