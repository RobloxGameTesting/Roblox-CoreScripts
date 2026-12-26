local RunService = game:GetService("RunService")
local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)
local Foundation = require(parent4.Foundation)

local ReactUtils = require(parent4.ReactUtils)
local EventConnection = ReactUtils.EventConnection

local Interactable = require(parent2.Control.Interactable)

local ControlState = require(parent2.Control.Enum.ControlState)
local getContentStyle = require(script.Parent.getContentStyle)

local withStyle = require(parent3.Core.Style.withStyle)
local ImageSetComponent = require(parent2.ImageSet.ImageSetComponent)
local Skeleton = Foundation.Skeleton
local IconSize = require(parent3.App.ImageSet.Enum.IconSize)
local getClosestRadius = require(parent3.App.Loading.getClosestRadius)
local getIconSize = require(parent3.App.ImageSet.getIconSize)
local GenericTextLabel = require(parent2.Text.GenericTextLabel.GenericTextLabel)
local withAnimation = require(parent3.Core.Animation.withAnimation)
local validateFontInfo = require(parent2.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent3.Core.Style.Validator.validateTypographyInfo)
local HoverButtonBackground = require(parent2.Button.HoverButtonBackground)
local StandardButtonSize = require(parent.Enum.StandardButtonSize)

local validateImage = require(parent2.ImageSet.Validator.validateImage)

local GenericButton = Roact.PureComponent:extend("GenericButton")

function GenericButton:init()
	self:setState({
		controlState = ControlState.Initialize,
		absoluteSize = Vector2.new(100, 100),
		targetLoadingProgress = 1,
		isButtonUnfocused = RunService:GetRobloxGuiFocused(),
	})

	function self.onStateChanged(p, controlState)
		self:setState({ controlState = controlState })
		if self.props.onStateChanged then
			self.props.onStateChanged(p, controlState)
		end
	end

	function self.onAbsoluteSizeChanged(guiObject)
		self:setState({ absoluteSize = guiObject.AbsoluteSize })
		if self.props[Roact.Change.AbsoluteSize] then
			self.props[Roact.Change.AbsoluteSize](guiObject)
		end
	end

	function self.onRobloxGuiFocusedChanged(flag)
		if flag then
			self:setState({
				targetLoadingProgress = 1,
				isButtonUnfocused = true,
			})
		else
			self:setState({ isButtonUnfocused = false })
		end
	end
end

local buttonStateColorMap = t.interface({ [ControlState.Default] = t.string })

GenericButton.validateProps = t.interface({
	icon = t.optional(validateImage),

	text = t.optional(t.string),

	inputIcon = t.optional(validateImage),

	buttonImage = validateImage,
	fontStyle = t.optional(t.union(t.string, validateFontInfo, validateTypographyInfo)),

	delayedInputImage = t.optional(validateImage),

	buttonStateColorMap = buttonStateColorMap,
	contentStateColorMap = t.optional(buttonStateColorMap),

	textStateColorMap = t.optional(buttonStateColorMap),

	iconStateColorMap = t.optional(buttonStateColorMap),

	inputIconStateColorMap = t.optional(buttonStateColorMap),

	isDisabled = t.optional(t.boolean),

	isLoading = t.optional(t.boolean),

	isDelayedInput = t.optional(t.boolean),

	isHoverBackgroundEnabled = t.optional(t.boolean),

	hoverImage = t.optional(validateImage),

	enableInputDelayed = t.optional(t.boolean),

	delayInputSeconds = t.optional(t.numberPositive),

	onActivated = t.callback,

	onStateChanged = t.optional(t.callback),

	userInteractionEnabled = t.optional(t.boolean),

	standardSize = t.optional(StandardButtonSize.isEnumValue),

	maxWidth = t.optional(t.numberPositive),

	fitContent = t.optional(t.boolean),

	buttonTextOverride = t.optional(t.strictInterface({
		RichText = t.optional(t.boolean),
		Size = t.optional(t.UDim2),
		TextSize = t.optional(t.number),
		TextWrapped = t.optional(t.boolean),
		TextTruncate = t.optional(t.enum(Enum.TextTruncate)),
		TextXAlignment = t.optional(t.enum(Enum.TextXAlignment)),
	})),

	forwardedRef = t.optional(t.union(t.table, t.callback)),

	feedbackType = t.optional(t.string),
})

GenericButton.defaultProps = {
	fontStyle = "Header2",
	isDisabled = false,
	isLoading = false,
	isDelayedInput = false,
	enableInputDelayed = false,
	delayInputSeconds = 3,
	SliceCenter = Rect.new(8, 8, 9, 9),
}

function GenericButton:didMount()
	self:setState({
		targetLoadingProgress = if not self.state.isButtonUnfocused and self.props.enableInputDelayed then 0 else 1,
	})
end

function GenericButton:render()
	local isDelayedInput = self.props.isDelayedInput
	local delayInputSeconds = self.props.delayInputSeconds

	if isDelayedInput and not self.state.isButtonUnfocused then
		local targetLoadingProgress = self.state.targetLoadingProgress

		return withAnimation({ loadingProgress = targetLoadingProgress }, function(p)
			local loadingProgress = math.clamp(p.loadingProgress, 0, 1)
			return self:renderButton(loadingProgress)
		end, {
			frequency = 1 / delayInputSeconds,
			dampingRatio = 0.8,
		})
	end
	if self.state.isButtonUnfocused then
		return self:renderButton(1)
	end

	return self:renderButton()
end

function GenericButton:renderButton(xScale)
	return withStyle(function(value)
		assert(t.table(value), "Style provider is missing.")

		local controlState = self.state.controlState

		local text = self.props.text
		local icon = self.props.icon
		local inputIcon = self.props.inputIcon
		local isLoading = self.props.isLoading
		local isDisabled = self.props.isDisabled
		local isDelayedInput = self.props.isDelayedInput

		local userInteractionEnabled = self.props.userInteractionEnabled

		local buttonImage = self.props.buttonImage
		local fontStyle = self.props.fontStyle
		local delayedInputImage = self.props.delayedInputImage
		local propsButtonStateColorMap = self.props.buttonStateColorMap
		local contentStateColorMap = self.props.contentStateColorMap
		local textStateColorMap = self.props.textStateColorMap or contentStateColorMap
		local iconStateColorMap = self.props.iconStateColorMap or contentStateColorMap
		local inputIconStateColorMap = self.props.inputIconStateColorMap or contentStateColorMap
		local size = self.props.Size
		local standardSize = self.props.standardSize
		local maxWidth = self.props.maxWidth or 640
		local fitContent = self.props.fitContent

		if text then
			assert(buttonStateColorMap(textStateColorMap), "textStateColorMap is missing or invalid.")
		end
		if icon then
			assert(buttonStateColorMap(iconStateColorMap), "iconStateColorMap is missing or invalid.")
		end
		if inputIcon then
			assert(buttonStateColorMap(inputIconStateColorMap), "inputIconStateColorMap is missing or invalid.")
		end
		if isDelayedInput and delayedInputImage == nil then
			isDelayedInput = false
		end

		if isLoading then
			isDisabled = true
		end

		if isDisabled then
			isDelayedInput = false
		end

		if type(fontStyle) == "string" then
			fontStyle = value.Font[fontStyle]
		end

		local image = delayedInputImage
		if xScale == 1 then
			image = buttonImage
		end

		if isDelayedInput and xScale ~= 0 then
			userInteractionEnabled = false
		end

		local contentStyle = getContentStyle(propsButtonStateColorMap, controlState, value)
		local contentStyle2 = text and getContentStyle(textStateColorMap, controlState, value)
		local contentStyle3 = icon and getContentStyle(iconStateColorMap, controlState, value)
		local contentStyle4 = inputIcon and getContentStyle(inputIconStateColorMap, controlState, value)

		local isHoverBackgroundEnabled = controlState == ControlState.Hover
			and self.props.isHoverBackgroundEnabled == true
		local hoverImage = self.props.hoverImage

		local offset = 5
		if standardSize then
			local yOffset
			local v
			if standardSize == StandardButtonSize.Regular then
				yOffset = 48
				offset = 12
				fontStyle = value.Font.Header2
				v = false
			elseif standardSize == StandardButtonSize.Small then
				yOffset = 36
				offset = 8
				fontStyle = value.Font.Header2
				v = false
			elseif standardSize == StandardButtonSize.XSmall then
				yOffset = 28
				offset = 8
				fontStyle = value.Font.CaptionHeader
				v = true
			end
			if fitContent == nil then
				fitContent = v
			end

			local xScale2 = if fitContent then 0 else 1
			size = UDim2.new(xScale2, 0, 0, yOffset)
		end

		local children

		if isLoading then
			children = {
				isLoadingShimmer = Roact.createElement(Skeleton, {
					Size = if standardSize then UDim2.new(1, offset * 2, 1, 0) else UDim2.new(1, 0, 1, 0),
					Position = if standardSize then UDim2.new(0, -offset, 0, 0) else nil,
					radius = getClosestRadius({
						None = value.Tokens.Radius.None,
						Small = value.Tokens.Radius.Small,
						Medium = value.Tokens.Radius.Medium,
						Large = value.Tokens.Size.Size_300,
						XLarge = value.Tokens.Radius.Large,
						Circle = value.Tokens.Radius.Circle,
					}, UDim.new(0, 8)),
				}),
			}
		else
			local v = self.state.absoluteSize.X
			if standardSize and fitContent then
				v = maxWidth
			end

			local y = self.state.absoluteSize.Y - 10
			local x = v - offset * 2
			if icon then
				x -= 5 + getIconSize(IconSize.Medium)
			end
			local vector2 = Vector2.new(x, y)

			local children2 = self.props[Roact.Children] or {
				UIListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 5),
				}),
				Icon = icon and Roact.createElement(ImageSetComponent.Label, {
					Size = UDim2.new(0, getIconSize(IconSize.Medium), 0, getIconSize(IconSize.Medium)),
					BackgroundTransparency = 1,
					Image = icon,
					ImageColor3 = contentStyle3.Color,
					ImageTransparency = contentStyle3.Transparency,
					LayoutOrder = 1,
				}) or nil,
				Text = text and Roact.createElement(
					GenericTextLabel,
					Cryo.Dictionary.join({
						BackgroundTransparency = 1,
						Text = text,
						fontStyle = fontStyle,
						colorStyle = contentStyle2,
						LayoutOrder = 2,
						maxSize = vector2,
						TextWrapped = if standardSize then false else nil,
						TextTruncate = if standardSize then Enum.TextTruncate.AtEnd else nil,

						TextXAlignment = if standardSize and icon then Enum.TextXAlignment.Left else nil,
					}, self.props.buttonTextOverride or {})
				) or nil,
			}

			local v2 = self.props[Roact.Children] or {
				ButtonMiddleContent = Roact.createElement("Frame", {
					AutomaticSize = if fitContent then Enum.AutomaticSize.X else nil,
					Size = if fitContent then UDim2.fromScale(0, 1) else UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
				}, children2),
				ButtonIcon = inputIcon and Roact.createElement(ImageSetComponent.Label, {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -4, 0.5, 0),
					Size = UDim2.new(0, getIconSize(IconSize.Medium), 0, getIconSize(IconSize.Medium)),
					BackgroundTransparency = 1,
					Image = inputIcon,
					ImageColor3 = contentStyle4.Color,
					ImageTransparency = contentStyle4.Transparency,
				}) or nil,
			}
			children = v2
		end

		return Roact.createElement(
			Interactable,
			Cryo.Dictionary.join(self.props, {
				forwardedRef = Cryo.None,
				icon = Cryo.None,
				text = Cryo.None,
				inputIcon = Cryo.None,
				buttonImage = Cryo.None,
				fontStyle = Cryo.None,
				delayedInputImage = Cryo.None,
				buttonStateColorMap = Cryo.None,
				contentStateColorMap = Cryo.None,
				textStateColorMap = Cryo.None,
				iconStateColorMap = Cryo.None,
				inputIconStateColorMap = Cryo.None,
				onActivated = Cryo.None,
				isLoading = Cryo.None,
				isHoverBackgroundEnabled = Cryo.None,
				hoverImage = Cryo.None,
				isDelayedInput = Cryo.None,
				enableInputDelayed = Cryo.None,
				delayInputSeconds = Cryo.None,
				standardSize = Cryo.None,
				maxWidth = Cryo.None,
				fitContent = Cryo.None,
				buttonTextOverride = Cryo.None,
				[Roact.Children] = Cryo.None,

				Size = size,
				AutomaticSize = if fitContent then Enum.AutomaticSize.X else nil,
				[Roact.Ref] = self.props.forwardedRef,
				isDisabled = isDisabled,
				onStateChanged = self.onStateChanged,
				userInteractionEnabled = userInteractionEnabled,
				Image = buttonImage,
				ScaleType = Enum.ScaleType.Slice,
				ImageColor3 = contentStyle.Color,
				ImageTransparency = contentStyle.Transparency,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				[Roact.Event.Activated] = self.props.onActivated,
				[Roact.Change.AbsoluteSize] = self.onAbsoluteSizeChanged,
			}),
			{
				UISizeConstraint = if standardSize and maxWidth
					then Roact.createElement("UISizeConstraint", {
						MaxSize = Vector2.new(maxWidth, math.huge),
					})
					else nil,

				UIPadding = if standardSize
					then Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, offset),
						PaddingRight = UDim.new(0, offset),
					})
					else nil,

				ButtonContent = Roact.createElement("Frame", {
					AutomaticSize = if fitContent then Enum.AutomaticSize.X else nil,
					Size = if fitContent then UDim2.fromScale(0, 1) else UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
				}, children),
				LoadingImage = isDelayedInput and Roact.createElement(ImageSetComponent.Label, {
					Size = UDim2.new(xScale, 0, 1, 0),
					Position = UDim2.new(1, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundTransparency = 1,
					Image = image,
					ImageColor3 = Color3.new(0, 0, 0),
					ImageTransparency = 0.5,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = self.props.SliceCenter,
				}),
				HoverBackground = isHoverBackgroundEnabled and Roact.createElement(HoverButtonBackground, {
					sidePadding = if standardSize then UDim.new(0, offset) else nil,
					image = hoverImage,
					sliceCenter = self.props.SliceCenter,
				}) or nil,
				EventConnection = Roact.createElement(EventConnection, {
					event = RunService.RobloxGuiFocusedChanged,
					callback = self.onRobloxGuiFocusedChanged,
				}),
			}
		)
	end)
end

function GenericButton:didUpdate(p, p2)
	if self.props.enableInputDelayed ~= p.enableInputDelayed then
		self:setState({
			targetLoadingProgress = if self.props.enableInputDelayed then 0 else 1,
		})
	end

	if
		not self.state.isButtonUnfocused
		and p2.isButtonUnfocused
		and self.state.targetLoadingProgress == 1
		and self.props.enableInputDelayed
	then
		self:setState({ targetLoadingProgress = 0 })
	end
end

return Roact.forwardRef(function(p, forwardedRef)
	return Roact.createElement(
		GenericButton,
		Cryo.Dictionary.join(p, { forwardedRef = forwardedRef })
	)
end)