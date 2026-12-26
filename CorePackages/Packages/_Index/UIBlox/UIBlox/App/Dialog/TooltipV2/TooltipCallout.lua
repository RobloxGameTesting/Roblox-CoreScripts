local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local LuauPolyfill = require(parent5.LuauPolyfill)

local Types = require(parent.Types)
local StyledTextLabel = require(parent3.Text.StyledTextLabel)
local Label = require(parent4.Core.ImageSet.ImageSetComponent).Label
local Button = require(parent3.Button.Button)
local ButtonType = require(parent3.Button.Enum.ButtonType)
local StandardButtonSize = require(parent4.Core.Button.Enum.StandardButtonSize)

local keyLabel = parent3.Menu.KeyLabel
local KeyLabel = require(keyLabel.KeyLabel)
local Types2 = require(keyLabel.Types)
local getKeyLabelWidth = require(keyLabel.Utilities).getKeyLabelWidth

local useStyle = require(parent4.Core.Style.useStyle)
local Constants = require(parent.Constants)
local GetTextSize = require(parent4.Core.Text.GetTextSize)
local TooltipOrientation = require(parent2.Tooltip.Enum.TooltipOrientation)
local IconButton = require(parent4.App.Button.IconButton)
local IconSize = require(parent4.App.ImageSet.Enum.IconSize)
local Images = require(parent4.App.ImageSet.Images)
local UIBloxConfig = require(parent4.UIBloxConfig)

local function product(a: Vector2, b: Vector2): Vector2 -- 2 equivalent calls inferred from this helper
	return Vector2.new(a.X * b.X, a.Y * b.Y)
end

function getOffsetPosition(triggerPointCenter: Vector2, triggerPointRadius: Vector2, orientation, y: number)
	return triggerPointCenter
		+ product(Constants.ORIENTATION_VECTOR[orientation], triggerPointRadius + Vector2.new(y, y)) -- inferred equivalent call
end

local function vectorToPosition(vector: Vector2): UDim2 -- 8 equivalent calls inferred from this helper
	return UDim2.fromOffset(vector.X, vector.Y)
end

local function getContentAnchorPoint(orientation) -- 2 equivalent calls inferred from this helper
	return Vector2.new(0.5, 0.5) - 0.5 * Constants.ORIENTATION_VECTOR[orientation]
end

local function convertPadding(value: number?, padding: number): UDim -- 6 equivalent calls inferred from this helper
	return UDim.new(0, value or padding)
end

local function addOffsets(state: Vector2, dict): Vector2 -- 2 equivalent calls inferred from this helper
	return state + Vector2.new(
		dict[TooltipOrientation.Left] + dict[TooltipOrientation.Right],
		dict[TooltipOrientation.Top] + dict[TooltipOrientation.Bottom]
	)
end

local function getHotkeysAndWidth(hotkeyCodes, xOffset, font)
	if not hotkeyCodes or #hotkeyCodes == 0 then
		return nil, xOffset
	end
	local children = {}
	local xOffset2 = 0
	for layoutOrder, keyCode in ipairs(hotkeyCodes) do
		children[layoutOrder] = React.createElement(KeyLabel, {
			keyCode = keyCode,
			LayoutOrder = layoutOrder,
		})
		xOffset2 += getKeyLabelWidth(keyCode, font)
	end
	xOffset2 += Constants.HOTKEY_PADDING * (#hotkeyCodes - 1)
	xOffset2 = math.max(xOffset2, xOffset)
	children.Layout = React.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, Constants.HOTKEY_PADDING),
	})
	return React.createElement("Frame", {
		Name = "Hotkeys",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromOffset(xOffset2, 0),
		LayoutOrder = 3,
	}, children), xOffset2
end

local function TooltipWithRef(props, ref)
	assert(props.headerText or props.bodyText, "Must supply either header or body")
	assert(
		not (props.renderCustomComponents and props.buttonProps),
		"renderCustomComponents and buttonProps are not compatible"
	)

	local state, setState = React.useState(Vector2.zero)
	local style = useStyle()

	local textAlignment = props.textAlignment or Enum.TextXAlignment.Left
	local horizontalAlignment = Enum.HorizontalAlignment[textAlignment.Name]

	local theme = style.Theme
	local font = style.Font
	local settings = style.Settings

	local baseSize = font.BaseSize
	local captionHeader = font.CaptionHeader
	local product2 = baseSize * captionHeader.RelativeSize

	local x = Constants.MAX_WIDTH
		- (props.PaddingLeft or Constants.DEFAULT_PADDING)
		- (props.PaddingRight or Constants.DEFAULT_PADDING)
	local vector2 = Vector2.new(x, math.huge)

	local xOffset = 0
	local min
	if props.headerText then
		local vector2_2 = Vector2.new(x, 2 * product2)
		local currentVector2 = vector2_2
		if props.onClose then
			currentVector2 -= Vector2.new(Constants.CLOSE_BUTTON_SIZE, 0)
		end

		local textSize = GetTextSize(props.headerText, product2, captionHeader.Font, currentVector2)

		min = textSize:Min(vector2_2)
		xOffset = math.max(xOffset, min.X)
	end

	local fontStyle
	if UIBloxConfig.enableTooltipV2BodyFontFix then
		fontStyle = font.BodySmall
	else
		fontStyle = font.CaptionBody
	end

	local textSize
	if props.bodyText then
		textSize = GetTextSize(props.bodyText, baseSize * fontStyle.RelativeSize, fontStyle.Font, vector2)
		xOffset = math.max(xOffset, textSize.X)
	end

	if props.minContentWidth then
		xOffset = math.max(xOffset, props.minContentWidth)
	end

	local hotkeysAndWidth
	hotkeysAndWidth, xOffset = getHotkeysAndWidth(props.hotkeyCodes, xOffset, font)

	local children
	if props.renderCustomComponents then
		children = {
			Content = props.renderCustomComponents(xOffset),
			SizeConstraint = React.createElement("UISizeConstraint", { MaxSize = vector2 }),
		}
	elseif props.buttonProps then
		local props2 = LuauPolyfill.Object.assign({}, props.buttonProps, {
			buttonType = ButtonType.PrimarySystem,
			standardSize = StandardButtonSize.XSmall,
			fontStyle = captionHeader,
		})
		children = {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
			}),

			SizeContraint = React.createElement("UISizeConstraint", { MinSize = Vector2.new(0, 28) }),
			Button = React.createElement(Button, props2),
		}
	end

	local customContent = children and React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.new(0, xOffset, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
		Name = props.renderCustomComponents and "CustomComponents" or "ButtonFrame",
	}, children)

	local additional
	if hotkeysAndWidth and customContent then
		additional = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.new(0, xOffset, 0, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = convertPadding(props.listPadding, Constants.DEFAULT_LIST_PADDING), -- inferred equivalent call
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Hotkeys = hotkeysAndWidth,
			CustomContent = customContent,
		})
	else
		additional = hotkeysAndWidth or customContent
	end

	local v = if props.useLargeDropShadow then Constants.DropShadow.Large else Constants.DropShadow.Small

	local key = Constants.OPPOSITE_ORIENTATION[props.orientation]
	local offsets = addOffsets(state, v.OFFSET) -- inferred equivalent call

	local clone = table.clone(v.OFFSET)

	local difference = Constants.CONTENT_TO_CARET_TIP - clone[key]
	local clamped = math.max(0, difference)

	clone[key] += clamped
	local vector2_2 = Vector2.new(clone[TooltipOrientation.Left], clone[TooltipOrientation.Top])

	local max = Vector2.zero:Max(Constants.ORIENTATION_VECTOR[props.orientation] * clamped)

	local vector = vector2_2
		+ product(state, getContentAnchorPoint(props.orientation)) -- inferred equivalent call
		- props.contentOffsetVector
		+ Constants.ORIENTATION_VECTOR[key] * Constants.CONTENT_TO_CARET_CENTER
	local offsets2 = addOffsets(state, clone) -- inferred equivalent call

	local rounded = math.floor(props.distanceOffset + 0.5)
	local position = getOffsetPosition(
		props.triggerPointCenter,
		props.triggerPointRadius,
		props.orientation,
		Constants.CARET_DISTANCE + math.min(0, difference) + rounded
	) + props.contentOffsetVector

	local backgroundUIDefault = theme.BackgroundUIDefault
	local backgroundColor = props.backgroundColor or backgroundUIDefault.Color
	local product3 = (props.backgroundTransparency or backgroundUIDefault.Transparency) * settings.PreferredTransparency

	return React.createElement("CanvasGroup", {
		GroupTransparency = props.transparency,
		Position = vectorToPosition(position), -- inferred equivalent call
		Size = vectorToPosition(offsets2), -- inferred equivalent call
		AnchorPoint = getContentAnchorPoint(props.orientation), -- inferred equivalent call
		BackgroundTransparency = if props.canvasBackground then props.canvasBackground.Transparency else 1,
		BackgroundColor3 = if props.canvasBackground then props.canvasBackground.Color else nil,
		BorderSizePixel = 0,
	}, {
		Caret = React.createElement(Label, {
			Image = Constants.CARET_IMAGE,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = vectorToPosition(vector), -- inferred equivalent call
			BackgroundTransparency = 1,
			Size = Constants.CARET_SIZE,
			Rotation = Constants.CARET_ROTATION[props.orientation],
			ImageColor3 = backgroundColor,
			ImageTransparency = product3,
			ZIndex = 2,
		}),
		DropShadow = React.createElement(Label, {
			Image = v.IMAGE,
			ImageColor3 = theme.DropShadow.Color,
			ImageTransparency = theme.DropShadow.Transparency,
			BackgroundTransparency = 1,
			Position = vectorToPosition(max), -- inferred equivalent call
			Size = vectorToPosition(offsets), -- inferred equivalent call
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = v.SLICE_CENTER,
			ZIndex = 1,
		}),
		Box = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			Position = vectorToPosition(vector2_2), -- inferred equivalent call
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = product3,
			[React.Change.AbsoluteSize] = function(guiObject)
				setState(guiObject.AbsoluteSize)
				if props.onContentSizeChanged then
					props.onContentSizeChanged(guiObject.AbsoluteSize)
				end
			end,
			ref = ref,
			ZIndex = 2,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = horizontalAlignment,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = convertPadding(props.listPadding, Constants.DEFAULT_LIST_PADDING), -- inferred equivalent call
			}),
			Padding = React.createElement("UIPadding", {
				PaddingTop = convertPadding(props.PaddingTop, Constants.DEFAULT_PADDING), -- inferred equivalent call
				PaddingBottom = convertPadding(props.PaddingBottom, Constants.DEFAULT_PADDING), -- inferred equivalent call
				PaddingLeft = convertPadding(props.PaddingLeft, Constants.DEFAULT_PADDING), -- inferred equivalent call
				PaddingRight = convertPadding(props.PaddingRight, Constants.DEFAULT_PADDING), -- inferred equivalent call
			}),
			Corner = React.createElement("UICorner", { CornerRadius = Constants.CORNER_RADIUS }),
			Header = props.headerText and React.createElement(StyledTextLabel, {
				text = props.headerText,
				fontStyle = captionHeader,
				colorStyle = theme.TextEmphasis,
				textYAlignment = Enum.TextYAlignment.Center,
				textXAlignment = textAlignment,
				textTruncate = Enum.TextTruncate.AtEnd,
				layoutOrder = 1,
				size = vectorToPosition(min), -- inferred equivalent call
				fluidSizing = false,
				richText = props.enableHeaderRichText,
				lineHeight = 1,
			}),
			Body = props.bodyText and React.createElement(StyledTextLabel, {
				text = props.bodyText,
				fontStyle = fontStyle,
				colorStyle = theme.TextEmphasis,
				textYAlignment = Enum.TextYAlignment.Center,
				textXAlignment = textAlignment,
				textTruncate = Enum.TextTruncate.None,
				layoutOrder = 2,
				size = vectorToPosition(textSize), -- inferred equivalent call
				fluidSizing = false,
				richText = props.enableBodyRichText,
				lineHeight = 1,
			}),
			Additional = additional,
		}),
		CloseButton = props.onClose ~= nil and React.createElement("Frame", {
			BackgroundTransparency = 1,
			ZIndex = 3,
			Size = UDim2.fromOffset(Constants.CLOSE_BUTTON_SIZE, Constants.CLOSE_BUTTON_SIZE),
			Position = UDim2.new(
				1,
				-(Constants.CLOSE_BUTTON_SIZE + Constants.CLOSE_BUTTON_PADDING * 2),
				0,
				Constants.CLOSE_BUTTON_SIZE / 2
			),
		}, {
			Button = React.createElement(IconButton, {
				backgroundTransparency = 1,
				icon = Images["icons/navigation/close"],
				iconSize = IconSize.Small,
				size = UDim2.new(1, 0, 1, 0),
				onActivated = props.onClose,
			}),
		}),
	})
end

return React.forwardRef(TooltipWithRef)