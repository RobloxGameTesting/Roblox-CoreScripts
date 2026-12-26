local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Cryo = require(parent5.Cryo)
local Roact = require(parent5.Roact)
local t = require(parent5.t)

local ToastIcon = require(parent.ToastIcon)
local ToastText = require(parent.ToastText)

local Button = require(parent3.Button.Button)
local ButtonType = require(parent3.Button.Enum.ButtonType)

local StandardButtonSize = require(parent4.Core.Button.Enum.StandardButtonSize)
local UIBloxConfig = require(parent4.UIBloxConfig)

local ToastFrame = Roact.PureComponent:extend("ToastFrame")

ToastFrame.validateProps = t.strictInterface({
	anchorPoint = t.optional(t.Vector2),
	buttonProps = t.optional(t.strictInterface({
		buttonDimensions = t.Vector2,
		buttonText = t.string,
		onActivated = t.callback,
	})),
	iconProps = t.optional(ToastIcon.validateProps),
	iconChildren = t.optional(t.table),
	isCompact = t.optional(t.boolean),
	layoutOrder = t.optional(t.integer),
	padding = t.numberMin(0),
	position = t.optional(t.UDim2),
	size = t.UDim2,
	subtitleTextProps = t.optional(ToastText.validateProps),
	textFrameSize = t.UDim2,
	titleTextProps = ToastText.validateProps,
	buttonType = t.optional(ButtonType.isEnumValue),
})

ToastFrame.defaultProps = {
	padding = 0,
	size = UDim2.new(1, 0, 1, 0),
	textFrameSize = UDim2.new(1, 0, 1, 0),
}

local function renderToastIcon(iconProps, children)
	if iconProps then
		if type(iconProps.Image) == "function" then
			return iconProps.Image(iconProps)
		end
		return Roact.createElement(
			ToastIcon,
			Cryo.Dictionary.join(iconProps, { LayoutOrder = 1 }),
			children
		)
	end

	return nil
end

function ToastFrame:render()
	local buttonProps = self.props.buttonProps
	local buttonText = buttonProps and buttonProps.buttonText
	local y = buttonProps and buttonProps.buttonDimensions.Y
	local x = buttonProps and buttonProps.buttonDimensions.X

	local buttonType
	if buttonProps then
		buttonType = buttonProps.buttonType or ButtonType.PrimarySystem
	end
	local isCompact = self.props.isCompact
	local iconProps = self.props.iconProps
	local onActivated = buttonProps and buttonProps.onActivated
	local padding = self.props.padding
	local subtitleTextProps = self.props.subtitleTextProps

	local padding2 = if UIBloxConfig.useFoundationToastButtonSizing then padding else 0

	local verticalAlignment
	if not subtitleTextProps then
		verticalAlignment = Enum.VerticalAlignment.Center
	elseif isCompact then
		verticalAlignment = Enum.VerticalAlignment.Top
	else
		verticalAlignment = Enum.VerticalAlignment.Center
	end

	return Roact.createElement("Frame", {
		AnchorPoint = self.props.anchorPoint,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = self.props.layoutOrder,
		Position = self.props.position,
		Size = self.props.size,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = if isCompact then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, padding),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = if isCompact then Enum.HorizontalAlignment.Center else Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		UIPadding = padding > 0 and Roact.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, padding),
			PaddingLeft = UDim.new(0, padding),
			PaddingRight = UDim.new(0, padding),
			PaddingTop = UDim.new(0, padding),
		}),
		ToastMessageFrame = Roact.createElement("Frame", {
			AnchorPoint = self.props.anchorPoint,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			LayoutOrder = 1,
			Position = self.props.position,
			Size = if not buttonProps then self.props.size
				elseif isCompact then UDim2.new(1, 0, 1, -y - padding2)
				else UDim2.new(1, -x - padding2, 1, 0),
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, padding),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = verticalAlignment
					or (if isCompact then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Center),
			}),
			ToastIcon = renderToastIcon(iconProps, self.props.iconChildren),
			ToastTextFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = self.props.textFrameSize,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				ToastTitle = Roact.createElement(
					ToastText,
					Cryo.Dictionary.join(self.props.titleTextProps, { LayoutOrder = 1 })
				),

				ToastSubtitle = subtitleTextProps and Roact.createElement(
					ToastText,
					Cryo.Dictionary.join(subtitleTextProps, { LayoutOrder = 2 })
				),
			}),
		}),

		ToastButton = buttonProps and Roact.createElement(Button, {
			buttonType = buttonType,
			fitContent = not isCompact,
			layoutOrder = 2,
			maxWidth = if not isCompact then buttonProps.buttonDimensions.X else nil,
			onActivated = onActivated,
			standardSize = StandardButtonSize.Small,
			text = buttonText,
		}),
	})
end

return ToastFrame