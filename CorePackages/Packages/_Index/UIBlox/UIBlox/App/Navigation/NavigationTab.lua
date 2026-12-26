local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local UIBloxConfig = require(Package.UIBloxConfig)
local Logger = require(Package.Logger)

local ControlState = require(Package.Core.Control.Enum.ControlState)
local StateLayer = require(Package.Core.Control.StateLayer)
local useStyle = require(Package.Core.Style.useStyle)
local Label = require(Package.Core.ImageSet.ImageSetComponent).Label
local NavigationTabLayout = require(Package.App.Navigation.Enum.NavigationTabLayout)
local ImagesTypes = require(Package.App.ImageSet.ImagesTypes)
local StyleTypes = require(Package.App.Style.StyleTypes)
local GetTextSize = require(Package.Core.Text.GetTextSize)

local isBuilderIcon = Foundation.Utility.isBuilderIcon
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local Radius = Foundation.Enums.Radius
local Icon = Foundation.Icon
local Popover = Foundation.Popover
local StatusIndicator = Foundation.StatusIndicator
local Text = Foundation.Text
local View = Foundation.View

local migrateBadgeVariant = require(Package.Utility.migrateBadgeVariant)

local vector2 = Vector2.new(math.huge, math.huge)

local v = {
	hasLabel = false,
	isChecked = false,
	badgeValue = nil,
	layout = NavigationTabLayout.Stacked,
	tooltipSide = PopoverSide.Right,
	tooltipAlign = PopoverAlign.Center,
}

local function NavigationTabTooltip(props)
	local tokens = useStyle().Tokens

	return React.createElement(Popover.Root, { isOpen = props.isOpen }, {
		Anchor = React.createElement(Popover.Anchor, { anchorRef = props.anchorRef }),
		Content = React.createElement(
			Popover.Content,
			{
				hasArrow = false,
				align = props.align,
				side = {
					position = props.side,
					offset = props.offset or tokens.Size.Size_200,
				},
				radius = Radius.Small,
				backgroundStyle = tokens.Inverse.Surface.Surface_0,
				selectionGroup = false,
			},
			React.createElement(
				View,
				{ tag = "auto-xy padding-x-small padding-y-xsmall" },
				{
					Title = React.createElement(Text, {
						Text = props.labelText,
						tag = "auto-xy text-body-small content-inverse-emphasis",
					}),
				}
			)
		),
	})
end

local forwardRef = React.forwardRef(function(p, ref)
	local joined = Cryo.Dictionary.join(v, p)
	local tokens = useStyle().Tokens

	local hasWidth = UIBloxConfig.addNavigationTabTooltipAndTruncation
		and joined.layout == NavigationTabLayout.Stacked
		and (joined.width ~= nil or joined.fillWidth == true)
	local scale = if joined.width then joined.width.Scale else 0
	local offset = if joined.width then joined.width.Offset else 0

	local state, setState = React.useBinding(Vector2.zero)
	local callback = React.useCallback(function(guiObject)
		local absoluteSize = guiObject.AbsoluteSize
		local value = state:getValue()
		local v = if hasWidth then value.Y ~= absoluteSize.Y else value ~= absoluteSize
		if v then
			setState(absoluteSize)
		end
	end, { hasWidth })

	local size = React.useMemo(function()
		return state:map(function(vector: Vector2): UDim2
			if hasWidth then
				return UDim2.new(scale, offset, 0, vector.Y)
			end
			return UDim2.fromOffset(vector.X, vector.Y)
		end)
	end, { hasWidth, scale, offset })

	local ref2 = React.useRef(nil)

	local isOpen, setIsOpen = React.useState(false)

	local hasLabelText = UIBloxConfig.addNavigationTabTooltipAndTruncation
		and joined.enableTooltip
		and joined.layout == NavigationTabLayout.Stacked
		and joined.hasLabel
		and joined.labelText ~= nil

	if
		UIBloxConfig.addNavigationTabTooltipAndTruncation
		and joined.enableTooltip
		and (not joined.hasLabel or joined.labelText == nil)
	then
		Logger:warning("NavigationTab enableTooltip requires hasLabel and labelText")
	end

	local ref3 = React.useRef(nil)

	local callback2 = React.useCallback(function()
		if ref3.current then
			task.cancel(ref3.current)
			ref3.current = nil
		end
	end, {})

	React.useEffect(function()
		return callback2
	end, { callback2 })

	local callback3 = React.useCallback(function(p, p2)
		if joined.onStateChanged then
			joined.onStateChanged(p, p2)
		end

		if not hasLabelText then
			return
		end

		callback2()

		if p2 ~= ControlState.Hover and p2 ~= ControlState.Selected and p2 ~= ControlState.SelectedPressed then
			setIsOpen(false)
			return
		end

		local thread
		thread = task.delay(tokens.Time.Time_500, function()
			if ref3.current ~= thread then
				return
			end
			ref3.current = nil
			setIsOpen(true)
		end)
		ref3.current = thread
	end, { joined.onStateChanged, hasLabelText, callback2, tokens.Time.Time_500 })

	local fontSize
	if joined.labelTypography then
		fontSize = joined.labelTypography.FontSize
		if fontSize ~= nil and typeof(fontSize) ~= "number" then
			fontSize = fontSize:getValue()
		end
	end
	local udim = React.useMemo(function(): UDim2?
		if joined.hasLabel and joined.labelText and joined.labelTypography then
			local textSize = GetTextSize(joined.labelText, fontSize, joined.labelTypography.Font, vector2)
			return UDim2.new(0, textSize.X + 2, 0, textSize.Y + 2)
		end
		return nil
	end, { joined.hasLabel, joined.labelText, joined.labelTypography, fontSize })

	local icon
	local udim_2 = UDim2.fromOffset(tokens.Size.Size_700, tokens.Size.Size_700)
	if joined.renderIcon then
		icon = joined.renderIcon(joined.isChecked)
	else
		local image = if joined.isChecked and joined.iconCheckedImage then joined.iconCheckedImage else joined.iconImage
		local style = if joined.isChecked then tokens.Color.Content.Emphasis else tokens.Color.Content.Default
		local name
		local variant
		if UIBloxConfig.addFoundationNavigationTabIcon then
			if typeof(image) == "string" then
				if isBuilderIcon(image) then
					name = image
				end
			elseif typeof(image) == "table" and image.name ~= nil and isBuilderIcon(image.name) then
				name = image.name
				variant = image.variant
			end
		end

		if UIBloxConfig.addFoundationNavigationTabIcon and name ~= nil then
			icon = React.createElement(
				View,
				{ tag = "size-0-0 auto-xy padding-xxsmall" },
				{
					Icon = React.createElement(Icon, {
						name = name,
						size = InputSize.Large,
						variant = variant,
						style = style,
					}),
				}
			)
		else
			icon = React.createElement(Label, {
				BackgroundTransparency = 1,
				Size = udim_2,
				Image = image,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = style.Color3,
				ImageTransparency = style.Transparency,
			})
		end
	end
	if joined.layout == NavigationTabLayout.Stacked and joined.badgeValue ~= nil then
		icon = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = udim_2,
			LayoutOrder = 1,
		}, {
			Icon = icon,
			Badge = React.createElement(StatusIndicator, {
				Position = UDim2.fromScale(1, 0),
				AnchorPoint = Vector2.new(0.6, 0.35),
				value = tonumber(joined.badgeValue),
				variant = migrateBadgeVariant(joined.badgeVariant),
				max = if tonumber(joined.badgeValue) then 99 else nil,
			}),
		})
	end

	local label
	if joined.hasLabel and joined.labelText then
		local v2 = if joined.isChecked then tokens.Color.Content.Emphasis else tokens.Color.Content.Default
		label = React.createElement("TextLabel", {
			AutomaticSize = if hasWidth then Enum.AutomaticSize.Y elseif udim then nil else Enum.AutomaticSize.XY,
			Size = if hasWidth then UDim2.fromScale(1, 0) else udim,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = false,
			TextTruncate = if hasWidth then Enum.TextTruncate.AtEnd else nil,
			Text = joined.labelText,
			FontFace = if joined.labelTypography then normalizeFontFace(joined.labelTypography.Font) else nil,
			TextSize = if joined.labelTypography then joined.labelTypography.FontSize else nil,
			LineHeight = if joined.labelTypography then joined.labelTypography.LineHeight else nil,
			TextColor3 = v2.Color3,
			TextTransparency = v2.Transparency,
		}, {
			UITextSizeConstraint = if UIBloxConfig.addNavigationTabTooltipAndTruncation and joined.labelMaxTextSize
				then React.createElement("UITextSizeConstraint", {
					MaxTextSize = joined.labelMaxTextSize,
				})
				else nil,
		})
	end

	local contents
	local udim_3
	if joined.layout == NavigationTabLayout.Stacked then
		udim_3 = UDim.new(0, tokens.Radius.Medium)
		local size_1200 = tokens.Size.Size_1200
		contents = React.createElement("Frame", {
			AutomaticSize = if hasWidth then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Size = if hasWidth then UDim2.new(1, 0, 0, size_1200) else UDim2.fromOffset(size_1200, size_1200),
			ref = if UIBloxConfig.addNavigationTabTooltipAndTruncation then ref2 else nil,
			[React.Change.AbsoluteSize] = callback,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, tokens.Size.Size_200),
				PaddingBottom = UDim.new(0, tokens.Size.Size_200),
			}),
			UIListLayout = React.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = if UIBloxConfig.removeStackedNavigationTabIconLabelSpacing
					then nil
					else UDim.new(0, tokens.Size.Size_100),
			}),
			Icon = icon,
			Label = label,
		})
	elseif joined.layout == NavigationTabLayout.Inline then
		udim_3 = UDim.new(0, tokens.Size.Size_300)
		local press
		if joined.isChecked then
			press = tokens.Color.State.Press
		else
			press = { Transparency = 1, Color3 = nil }
		end
		contents = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = press.Transparency,
			BackgroundColor3 = press.Color3,
			Size = UDim2.fromOffset(tokens.Size.Size_1200, tokens.Size.Size_1000),
			[React.Change.AbsoluteSize] = callback,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, tokens.Size.Size_100),
				PaddingBottom = UDim.new(0, tokens.Size.Size_100),
				PaddingLeft = UDim.new(0, tokens.Size.Size_300),
				PaddingRight = UDim.new(0, tokens.Size.Size_300),
			}),
			UIListLayout = React.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, tokens.Size.Size_300),
			}),
			UICorner = React.createElement("UICorner", { CornerRadius = udim_3 }),
			Icon = icon,
			Label = label,
			Badge = if joined.badgeValue ~= nil
				then React.createElement(StatusIndicator, {
					LayoutOrder = 3,
					value = tonumber(joined.badgeValue),
					variant = migrateBadgeVariant(joined.badgeVariant),
					max = if tonumber(joined.badgeValue) then 99 else nil,
				})
				else nil,
		})
	end

	return React.createElement("Frame", {
		ref = ref,
		Size = size,
		BackgroundTransparency = 1,
		AnchorPoint = joined.anchorPoint,
		Position = joined.position,
		LayoutOrder = joined.layoutOrder,
	}, {
		UIFlexItem = if UIBloxConfig.addNavigationTabTooltipAndTruncation and joined.layout == NavigationTabLayout.Stacked and joined.fillWidth
			then React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill })
			else nil,

		Contents = contents,
		StateLayer = React.createElement(StateLayer, {
			affordance = "Background",
			cornerRadius = udim_3,
			zIndex = 10,
			onActivated = joined.onActivated,
			onStateChanged =
				if UIBloxConfig.addNavigationTabTooltipAndTruncation then callback3 else joined.onStateChanged,
		}),
		Tooltip = if UIBloxConfig.addNavigationTabTooltipAndTruncation and hasLabelText
			then React.createElement(NavigationTabTooltip, {
				isOpen = isOpen,
				anchorRef = ref2,
				labelText = joined.labelText,
				side = joined.tooltipSide,
				align = joined.tooltipAlign,
				offset = joined.tooltipOffset,
			})
			else nil,
	})
end)

return forwardRef