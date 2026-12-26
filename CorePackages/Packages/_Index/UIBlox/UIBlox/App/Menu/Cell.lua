local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local withStyle = require(parent3.Core.Style.withStyle)
local validateColorInfo = require(parent3.Core.Style.Validator.validateColorInfo)
local withSelectionCursorProvider = require(parent3.App.SelectionImage.withSelectionCursorProvider)
local CursorKind = require(parent3.App.SelectionImage.CursorKind)
local StyleTypes = require(parent3.App.Style.StyleTypes)
local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object

local ImageSetComponent = require(parent4.UIBlox.Core.ImageSet.ImageSetComponent)
local Images = require(parent4.UIBlox.App.ImageSet.Images)
local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)
local divideTransparency = require(parent3.Utility.divideTransparency)
local validateFontInfo = require(parent4.UIBlox.Core.Style.Validator.validateFontInfo)

local ControlState = require(parent4.UIBlox.Core.Control.Enum.ControlState)

local KeyLabel = require(script.Parent.KeyLabel.KeyLabel)
local RoundedFrame = require(script.Parent.RoundedFrame)

local Interactable = require(parent3.Core.Control.Interactable)

local component_assetscircle_17 = Images["component_assets/circle_17"]

local Cell = Roact.PureComponent:extend("Cell")

Cell.validateProps = t.strictInterface({
	icon = t.optional(t.union(t.table, t.string)),

	text = t.string,

	onActivated = t.callback,

	keyCodeLabel = t.optional(t.union(
		t.enum(Enum.KeyCode),
		t.strictInterface({
			key = t.enum(Enum.KeyCode),
			axis = t.optional(t.string),
		})
	)),

	selected = t.optional(t.boolean),

	iconColorOverride = t.optional(t.Color3),

	textColorOverride = t.optional(t.Color3),

	elementHeight = t.integer,
	hasRoundTop = t.boolean,
	hasRoundBottom = t.boolean,

	hasDivider = t.boolean,

	disabled = t.optional(t.boolean),
	stayOnActivated = t.optional(t.boolean),

	renderRightSideGadget = t.optional(t.callback),
	rightSideGadgetSize = t.optional(t.Vector2),

	leftPaddingOffset = t.optional(t.number),
	layoutOrder = t.integer,
	setButtonRef = t.optional(t.union(t.callback, t.table)),
	cursorKind = t.optional(CursorKind.isEnumValue),

	isElementBackgroundVisible = t.optional(t.boolean),

	dividerOffset = t.optional(t.number),

	dividerSize = t.optional(t.number),

	fontStyle = t.optional(t.union(t.string, validateFontInfo)),

	iconSize = t.optional(t.integer),

	selectedIconSize = t.optional(t.integer),

	iconPaddingLeft = t.optional(t.integer),

	textPadding = t.optional(t.strictInterface({
		left = t.integer,

		right = t.integer,
	})),

	selectedIconPaddingRight = t.optional(t.integer),

	keyLabelPaddingRight = t.optional(t.integer),

	textOnlyPadding = t.optional(t.integer),

	borderCornerRadius = t.optional(t.integer),

	background = t.optional(validateColorInfo),

	selectionOrder = t.optional(t.number),

	selectionCursor = t.optional(t.table),
})

Cell.defaultProps = {
	selected = false,
	disabled = false,
	rightSideGadgetSize = nil,
	leftPaddingOffset = 0,
	isElementBackgroundVisible = true,
	dividerOffset = 0,
	dividerSize = 1,
	iconSize = 36,
	selectedIconSize = 16,
	iconPaddingLeft = 12,
	textPadding = { left = 12, right = 12 },
	selectedIconPaddingRight = 24,
	textOnlyPadding = 24,
	keyLabelPaddingRight = 16,
	borderCornerRadius = 4,
}

function Cell:init()
	self.state = {
		controlState = ControlState.Default,
		keyLabelWidth = 0,
	}

	function self.keyLabelSizeChanged(guiObject)
		self:setState({ keyLabelWidth = guiObject.AbsoluteSize.X })
	end

	function self.setControlState(controlState)
		self:setState({ controlState = controlState })
	end

	function self.onStateChanged(_, controlState)
		self.setControlState(controlState)
	end
end

function Cell:getImageProperties()
	local imageRectSize = component_assetscircle_17.ImageRectSize
	local imageRectOffset = component_assetscircle_17.ImageRectOffset

	local v = 8 * Images.ImagesResolutionScale
	local v2 = 8 * Images.ImagesResolutionScale
	local rect = Rect.new(v, v2, imageRectSize.x - v, imageRectSize.y - v2)

	local x = imageRectSize.X
	local halfX = math.floor(x / 2)
	local v3, v4, rect2

	if self.props.hasRoundTop and self.props.hasRoundBottom then
		v3 = imageRectSize
		v4 = imageRectOffset
		rect2 = rect
	elseif self.props.hasRoundTop then
		v3 = Vector2.new(x, halfX)
		v4 = imageRectOffset
		rect2 = Rect.new(halfX - 1, halfX - 1, halfX + 1, halfX)
	elseif self.props.hasRoundBottom then
		v3 = Vector2.new(x, halfX)
		v4 = imageRectOffset + Vector2.new(0, halfX)
		rect2 = Rect.new(halfX - 1, 0, halfX + 1, 1)
	else
		v3 = Vector2.new(1, 1)
		v4 = imageRectOffset + Vector2.new(halfX, halfX)
		rect2 = Rect.new(0, 0, 0, 0)
	end

	return v3, v4, rect2
end

function Cell:renderRoundedBackground(zIndex: number, background)
	local udim = UDim.new(0, self.props.borderCornerRadius)
	return Roact.createElement(RoundedFrame, {
		zIndex = zIndex,
		background = background,
		topCornerRadius = if self.props.hasRoundTop then udim else nil,
		bottomCornerRadius = if self.props.hasRoundBottom then udim else nil,
	})
end

function Cell:renderWithSelectionCursor(_)
	return withStyle(function(props)
		local theme = props.Theme
		local font = props.Font
		local settings = props.Settings

		local offset = self.props.textOnlyPadding
		if self.props.icon then
			offset = self.props.iconPaddingLeft
		end
		offset += self.props.leftPaddingOffset
		local paddingRight = 0
		if self.props.keyCodeLabel then
			paddingRight = self.props.keyLabelPaddingRight
		elseif self.props.selected then
			paddingRight = self.props.selectedIconPaddingRight
		end

		local v = {
			Color = Color3.new(1, 1, 1),
			Transparency = 1,
		}

		if self.state.controlState == ControlState.Pressed then
			v = theme.BackgroundOnPress
		elseif self.state.controlState == ControlState.Hover then
			v = theme.BackgroundOnHover
		end

		local imageProperties, imageRectOffset, sliceCenter = self:getImageProperties()

		local v2 = 0
		local flag = true

		if self.props.rightSideGadgetSize ~= nil then
			local x = self.props.rightSideGadgetSize.X + self.props.iconPaddingLeft + self.props.iconSize
			v2 = x + self.props.textPadding.left
		else
			if self.props.icon then
				flag = false
				offset = self.props.iconPaddingLeft
				v2 = self.props.iconPaddingLeft + self.props.iconSize
			end

			if self.props.selected then
				flag = false
				v2 = v2 + self.props.selectedIconSize + self.props.selectedIconPaddingRight
			end

			if self.props.keyCodeLabel then
				flag = false
				v2 = v2 + self.props.keyLabelPaddingRight + self.state.keyLabelWidth
			end

			if flag then
				v2 += self.props.textOnlyPadding * 2
			else
				v2 = v2 + self.props.textPadding.left + self.props.textPadding.right
			end
		end

		local textEmphasis = theme.TextEmphasis
		if self.props.textColorOverride then
			textEmphasis = {
				Color = self.props.textColorOverride,
				Transparency = theme.TextEmphasis.Transparency,
			}
		end
		if self.state.controlState == ControlState.Pressed or self.props.disabled then
			textEmphasis = {
				Color = textEmphasis.Color,
				Transparency = divideTransparency(theme.TextEmphasis.Transparency, 2),
			}
		end

		local backgroundUIDefault = theme.BackgroundUIDefault
		local background = Object.assign({}, {
			Color = backgroundUIDefault.Color,
			Transparency = backgroundUIDefault.Transparency,
		}, self.props.background)
		background.Transparency *= settings.PreferredTransparency

		local isElementBackgroundVisible = self.props.isElementBackgroundVisible

		local children = {
			Background = if isElementBackgroundVisible then self:renderRoundedBackground(-1, background) else nil,

			Divider = Roact.createElement("Frame", {
				BackgroundColor3 = theme.Divider.Color,
				BackgroundTransparency = theme.Divider.Transparency,
				BorderSizePixel = 0,
				Size = UDim2.new(1, -self.props.dividerOffset, 0, self.props.dividerSize),
				Position = UDim2.new(0, self.props.dividerOffset, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				Visible = self.props.hasDivider,
			}),

			StateOverlay = self:renderRoundedBackground(2, v),

			LeftAlignedContent = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				Layout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, self.props.textPadding.left),
				}),

				LeftPadding = Roact.createElement("UIPadding", { PaddingLeft = UDim.new(0, offset) }),

				Icon = self.props.icon and Roact.createElement(ImageSetComponent.Label, {
					Image = self.props.icon,
					Size = UDim2.fromOffset(self.props.iconSize, self.props.iconSize),
					BackgroundTransparency = 1,
					ImageColor3 = self.props.iconColorOverride or theme.IconEmphasis.Color,
					ImageTransparency = divideTransparency(
						theme.IconEmphasis.Transparency,
						if self.props.disabled then 2 else 1
					),
					LayoutOrder = 1,
				}),

				Text = Roact.createElement(GenericTextLabel, {
					fontStyle = self.props.fontStyle or font.Header2,
					colorStyle = textEmphasis,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -v2, 1, 0),
					Text = self.props.text,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = false,
					LayoutOrder = 2,
				}),
			}),

			RightAlignedContent = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				Layout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, self.props.textPadding.right),
				}),

				RightPadding = Roact.createElement("UIPadding", {
					PaddingRight = UDim.new(0, paddingRight),
				}),

				RightSideContent = self.props.renderRightSideGadget
					and self.props.rightSideGadgetSize
					and Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 3,
						Size = UDim2.fromOffset(self.props.rightSideGadgetSize.X, self.props.rightSideGadgetSize.Y),
					}, self.props.renderRightSideGadget())
					or Roact.createFragment({
						KeyLabel = self.props.keyCodeLabel and Roact.createElement(KeyLabel, {
							keyCode = self.props.keyCodeLabel,

							LayoutOrder = 2,

							[Roact.Change.AbsoluteSize] = self.keyLabelSizeChanged,
						}),

						SelectedIcon = Roact.createElement(ImageSetComponent.Label, {
							Image = Images["icons/status/success_small"],
							Size = UDim2.fromOffset(self.props.selectedIconSize, self.props.selectedIconSize),
							LayoutOrder = 1,
							BackgroundTransparency = 1,
							ImageColor3 = theme.IconEmphasis.Color,
							ImageTransparency = theme.IconEmphasis.Transparency,
							Visible = self.props.selected,
						}),
					}),
			}),
		}

		return Roact.createElement(Interactable, {
			Size = UDim2.new(1, 0, 0, self.props.elementHeight),
			BackgroundTransparency = 1,

			Image = nil,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = sliceCenter,
			ImageRectSize = imageProperties,
			ImageRectOffset = imageRectOffset,
			SliceScale = 1 / Images.ImagesResolutionScale,
			ImageTransparency = 1,
			ImageColor3 = background.Color,
			AutoButtonColor = false,
			LayoutOrder = self.props.layoutOrder,
			BorderSizePixel = 0,
			[Roact.Ref] = self.props.setButtonRef,
			SelectionImageObject = self.props.selectionCursor,
			SelectionOrder = self.props.selectionOrder,
			onStateChanged = self.onStateChanged,
			[Roact.Event.Activated] = self.props.onActivated,
			isDisabled = self.props.disabled,
		}, children)
	end)
end

function Cell:render()
	return withSelectionCursorProvider(function(p)
		return self:renderWithSelectionCursor(p)
	end)
end

return Cell