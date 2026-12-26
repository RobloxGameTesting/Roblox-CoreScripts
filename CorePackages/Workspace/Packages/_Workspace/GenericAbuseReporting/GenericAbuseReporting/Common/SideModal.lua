local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local Button = Foundation.Button
local ButtonSize = Foundation.Enums.ButtonSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local useTokens = Foundation.Hooks.useTokens

local options = {
	stiffness = 400,
	damping = 40,
	mass = 1,
	restingPositionLimit = 0.5,
	restingVelocityLimit = 0.1,
}

local function isFullWidth(x: number): boolean -- 4 equivalent calls inferred from this helper
	return x < 540
end

local function getAnchorPoint(screenSize: Vector2): Vector2
	if isFullWidth(screenSize.X) then -- inferred equivalent call
		return Vector2.new(0.5, 1)
	end
	return Vector2.new(0, 0)
end

local function getSize(screenSize: Vector2, xOffset: number, yOffset: number): UDim2
	if isFullWidth(screenSize.X) then -- inferred equivalent call
		return UDim2.new(0, screenSize.X, 0, yOffset)
	end
	return UDim2.new(0, xOffset, 0, screenSize.Y)
end

local function getPosition(screenSize: Vector2, width: number): UDim2
	if isFullWidth(screenSize.X) then -- inferred equivalent call
		return UDim2.new(0.5, 0, 1, 0)
	end
	return UDim2.new(1, -width, 0, 0)
end

local function SideModal(props)
	local tokens = useTokens()
	local anchorPoint, setAnchorPoint = React.useState(getAnchorPoint(props.screenSize))
	local size, setSize = React.useState(getSize(props.screenSize, props.width, props.height))
	local position, setPosition = React.useState(getPosition(props.screenSize, props.width))
	local state, setState = React.useState(true)
	local state2, setState2 = React.useState(false)

	local footerContent = React.useMemo(function()
		return if props.footerContent then props.footerContent() else nil
	end, { props.footerContent })

	local v = if footerContent then 35 else 0

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(1, function()
		if not state then
			if state2 then
				if props.buttonProps then
					props.buttonProps.onActivated()
				end
			elseif props.onAbandon then
				props.onAbandon()
			end
		end
	end)

	local result = React.useMemo(function()
		return if state then 0 else 1
	end, { state })

	React.useEffect(function()
		if props.closeWithAnimation then
			setState(false)
		end
	end, { props.closeWithAnimation })

	React.useEffect(function()
		fn(ReactOtter.spring(result, options))
	end, { result })

	React.useEffect(function()
		setAnchorPoint(getAnchorPoint(props.screenSize))
		setSize(getSize(props.screenSize, props.width, props.height))
		setPosition(getPosition(props.screenSize, props.width))
	end, { props.screenSize })

	local onActivated = React.useCallback(function()
		setState(false)
	end, { setState })

	local onActivated2 = React.useCallback(function()
		if props.buttonProps and props.buttonProps.validateState and not props.buttonProps.validateState() then
			return
		end

		setState2(true)
		setState(false)
	end, { setState, setState2, props.buttonProps })

	return React.createElement("TextButton", {
		AutoButtonColor = false,
		BorderSizePixel = 0,
		BackgroundTransparency = animatedBinding:map(function(value: number)
			return value + 0.3
		end),
		BackgroundColor3 = Color3.fromHex("#000000"),
		Text = "",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		[React.Event.Activated] = onActivated,
	}, {
		SideModalContainer = React.createElement(View, {
			AnchorPoint = Vector2.new(1, 0),
			Position = animatedBinding:map(function(value: number): UDim2
				if isFullWidth(props.screenSize.X) then -- inferred equivalent call
					return UDim2.new(1, 0, 0, props.height * value)
				end
				return UDim2.new(1, props.width * value, 0, 0)
			end),
			tag = "size-full",
		}, {
			SideModal = React.createElement(View, {
				AnchorPoint = anchorPoint,
				Position = position,
				Size = size,
				tag = "bg-surface-300 radius-medium col",
			}, {
				IconRow = React.createElement(View, {
					Size = UDim2.new(1, 0, 0, 32),
					tag = "padding-left-medium",
					LayoutOrder = 0,
				}, {
					IconButton = React.createElement(IconButton, {
						icon = "icons/navigation/pushBack",
						size = IconSize.Medium,
						tag = "anchor-center-left position-center-left",
						onActivated = onActivated,
					}),
				}),
				TitleRow = React.createElement(View, {
					Size = UDim2.new(1, 0, 0, 32),
					tag = "auto-xy",
					LayoutOrder = 1,
				}, {
					Title = React.createElement(Text, {
						fontStyle = tokens.Typography.TitleLarge,
						textStyle = tokens.Color.Content.Emphasis,
						Text = props.title,
						TextWrapped = true,
						Size = UDim2.new(1, 0, 0, 32),
						tag = "auto-xy",
					}),
				}),
				Content = React.createElement(View, {
					ClipsDescendants = true,
					Size = if props.buttonProps then UDim2.new(1, 0, 1, -116 - v) else UDim2.new(1, 0, 1, -84 - v),
					tag = "padding-x-medium",
					LayoutOrder = 2,
				}, {
					MiddleContent = React.createElement(
						View,
						{ tag = "size-full" },
						props.children
					),
				}),
				ButtonRow = props.buttonProps and React.createElement(View, {
					Size = UDim2.new(1, 0, 0, 32),
					tag = "padding-x-medium padding-bottom-medium",
					LayoutOrder = 3,
				}, {
					Button = React.createElement(Button, {
						text = props.buttonProps.text,
						variant = ButtonVariant.Emphasis,
						onActivated = onActivated2,
						isDisabled = false,
						size = ButtonSize.Small,
						fillBehavior = FillBehavior.Fill,
					}),
				}),
				BottomFrame = if props.footerContent
					then React.createElement(View, {
						Size = UDim2.new(1, 0, 0, 32),
						tag = "padding-x-medium padding-bottom-medium",
						LayoutOrder = 4,
						BackgroundTransparency = 1,
						AutomaticSize = Enum.AutomaticSize.Y,
					}, { FooterContent = footerContent })
					else nil,
			}),
		}),
	})
end

return SideModal