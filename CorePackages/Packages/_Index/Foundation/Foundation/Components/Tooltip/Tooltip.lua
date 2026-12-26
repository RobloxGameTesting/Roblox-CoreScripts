local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local userInputService = require(Foundation.Utility.Wrappers).Services.UserInputService

local Constants = require(Foundation.Constants)
local Logger = require(Foundation.Utility.Logger)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverContext = require(Foundation.Components.Popover.PopoverContext)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local Radius = require(Foundation.Enums.Radius)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local useScaledValue = require(Foundation.Utility.useScaledValue)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Popover = require(Foundation.Components.Popover)

local v = {
	align = PopoverAlign.Start,
	side = PopoverSide.Right,
	hasArrow = true,
	testId = "--foundation-tooltip",
}

local function AnchorWrapper(props)
	local popover = React.useContext(PopoverContext)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if popover.anchor ~= nil then
			if typeof(popover.anchor) ~= "Instance" then
				Logger:warning("MeasurableRef cannot be an anchor for the tooltip")
				return
			end
			ref.current = popover.anchor:GetPropertyChangedSignal("GuiState"):Connect(function()
				props.onHover(popover.anchor.GuiState == Enum.GuiState.Hover)
			end)
		end

		return function()
			if ref.current ~= nil then
				ref.current:Disconnect()
			end
		end
	end, { popover.anchor, props.onHover })

	return React.createElement(Popover.Anchor, withCommonProps(props, {}), props.children)
end

local function Tooltip(p)
	local result = withDefaults(p, v)
	local isOpen, setIsOpen = React.useState(false)
	local tokens = useTokens()
	local textcaptionmedium = result.text ~= nil and result.text ~= ""
	local scaledValue = useScaledValue(Constants.TOOLTIP_MAX_WIDTH)

	local padding
	if textcaptionmedium then
		padding = {
			top = UDim.new(0, tokens.Size.Size_150),
			bottom = UDim.new(0, tokens.Size.Size_200),
			left = UDim.new(0, tokens.Size.Size_200),
			right = UDim.new(0, tokens.Size.Size_200),
		}
	else
		padding = {
			top = UDim.new(0, tokens.Size.Size_100),
			bottom = UDim.new(0, tokens.Size.Size_150),
			left = UDim.new(0, tokens.Size.Size_150),
			right = UDim.new(0, tokens.Size.Size_150),
		}
	end

	local text = React.useMemo(function()
		if result.shortcut == nil then
			return nil
		end
		local text = ""
		for i, v in result.shortcut do
			local v2 = userInputService:GetStringForKeyCode(v)
			if v2 == nil or v2 == "" then
				v2 = v.Name
			end

			if i > 1 then
				text ..= " + "
			end
			text ..= v2
		end
		return text
	end, { result.shortcut })

	return React.createElement(Popover.Root, {
		isOpen = isOpen,
		testId = result.testId,
	}, {
		Anchor = React.createElement(
			AnchorWrapper,
			withCommonProps(result, { onHover = setIsOpen }),
			result.children
		),
		Content = React.createElement(
			Popover.Content,
			{
				hasArrow = result.hasArrow,
				align = result.align,
				side = {
					position = result.side,
					offset = tokens.Size.Size_200,
				},
				radius = Radius.Small,
				backgroundStyle = tokens.Inverse.Surface.Surface_0,
				selectionGroup = false,
				onPressedOutside = function()
					setIsOpen(false)
				end,
			},
			React.createElement(View, {
				tag = { ["col gap-xsmall auto-xy"] = true },
				padding = padding,
				sizeConstraint = {
					MaxSize = Vector2.new(scaledValue, math.huge),
				},
			}, {
				Header = if result.title ~= "" or result.shortcut
					then React.createElement(
						View,
						{ LayoutOrder = 1, tag = "row flex-between gap-small size-full-0 auto-y" },
						{
							Title = if result.title ~= ""
								then React.createElement(Text, {
									LayoutOrder = 1,
									Text = result.title,
									tag = {
										["shrink auto-xy text-truncate-end content-inverse-emphasis"] = true,
										["text-caption-medium"] = textcaptionmedium,
										["text-body-small"] = not textcaptionmedium,
									},
									testId = `{result.testId}--title`,
								})
								else nil,

							Shortcut = if result.shortcut
								then React.createElement(Text, {
									LayoutOrder = 2,
									Text = text,
									tag = "auto-xy text-body-small content-inverse-muted",
									testId = `{result.testId}--shortcut`,
								})
								else nil,
						}
					)
					else nil,

				Text = if result.text and result.text ~= ""
					then React.createElement(Text, {
						LayoutOrder = 2,
						Text = result.text,
						tag = "auto-xy text-body-small text-wrap text-align-x-left content-inverse-default",
						testId = `{result.testId}--text`,
					})
					else nil,
			})
		),
	})
end

return React.memo(Tooltip)