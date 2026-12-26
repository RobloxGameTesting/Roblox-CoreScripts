local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Motion = require(parent.Motion)
local useMotion = Motion.useMotion
local AnimatePresence = Motion.AnimatePresence

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local InputSize = require(Foundation.Enums.InputSize)
local Spinner = require(script.Parent.Spinner)
local endAlignedIcons = require(script.Parent.endAlignedIcons)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)

local FillBehavior = require(Foundation.Enums.FillBehavior)

local ControlState = require(Foundation.Enums.ControlState)

local ButtonIcon = require(script.Parent.ButtonIcon)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local Constants = require(Foundation.Constants)

local Flags = require(Foundation.Utility.Flags)
local withDefaults = require(Foundation.Utility.withDefaults)

local withCommonProps = require(Foundation.Utility.withCommonProps)

local useButtonMotionStates = require(script.Parent.useButtonMotionStates)
local useButtonVariants = require(script.Parent.useButtonVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext

local byVariant = {
	[ButtonVariant.Link] = {
		format = "<u>%s</u>",
		controlState = { ControlState.Hover, ControlState.Pressed },
	},
}

local function onProgressChange(x: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(math.max(0, x - 0.0001), 0),
		NumberSequenceKeypoint.new(math.min(1, x + 0.0001), Constants.DISABLED_TRANSPARENCY),
		NumberSequenceKeypoint.new(1, Constants.DISABLED_TRANSPARENCY),
	})
end

local function getTransparency(transparency: number?, transparency2) -- 2 equivalent calls inferred from this helper
	return transparency2:map(function(value)
		if transparency ~= nil then
			return transparency + (1 - transparency) * value
		end
		return value
	end)
end

local v = {
	isDisabled = false,
	isLoading = false,
	variant = ButtonVariant.Standard,
	size = InputSize.Medium,
	width = UDim.new(0, 0),
	inputDelay = 0,
	testId = "--foundation-button",
}

local function Button(p, ref)
	local result = withDefaults(p, v)
	local inputDelay = result.inputDelay

	local state, onStateChanged = React.useBinding(ControlState.Initialize)
	local state2, setState = React.useState(inputDelay > 0)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0, function()
		setState(false)
	end)

	local endAlignedIcon = result.icon and endAlignedIcons[result.icon]

	React.useEffect(function()
		if state2 == false then
			fn(ReactOtter.instant(0))
		end
	end, { state2 })

	React.useEffect(function()
		if state2 then
			setState(false)
		end

		if inputDelay > 0 then
			setState(true)
			fn((ReactOtter.ease(1, {
				duration = inputDelay,
				easingStyle = Enum.EasingStyle.Quad,
			})))
		end
	end, { inputDelay })

	local tokens = useTokens()
	local presentationContext = usePresentationContext()
	local buttonVariants = useButtonVariants(
		tokens,
		result.size,
		result.variant,
		if presentationContext then presentationContext.colorNamespace else nil
	)

	local buttonMotionStates = useButtonMotionStates(
		buttonVariants.content.style.Transparency,
		Constants.DISABLED_TRANSPARENCY
	)
	local motion, fn2 = useMotion(buttonMotionStates.Default)
	local motion2, fn3 = useMotion(buttonMotionStates.Default)

	React.useEffect(function()
		if result.isLoading then
			fn3(buttonMotionStates.Loading)
		else
			fn3(buttonMotionStates.Default)
		end
	end, { result.isLoading })

	React.useEffect(function()
		if result.isDisabled then
			fn2(buttonMotionStates.Disabled)
		else
			fn2(buttonMotionStates.Default)
		end
	end, { result.isDisabled })

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, buttonVariants.container.radius),
			offset = tokens.Size.Size_200,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens, buttonVariants.container.radius })

	local v2 = result.text and result.text ~= ""

	local callback = React.useCallback(function(p)
		local entry = byVariant[result.variant]
		if v2 and entry and table.find(entry.controlState, p) then
			return (entry.format:format(result.text))
		end
		return result.text
	end, { result.text, result.variant, v2 })

	local createElement = React.createElement

	local x = if result.width.Scale == 0 and result.width.Offset == 0 then Enum.AutomaticSize.X else nil
	local udim = UDim.new(0, buttonVariants.container.radius)
	local backgroundStyle = if buttonVariants.container.style
		then getTransparency(buttonVariants.container.style.Transparency, motion.transparency):map( -- inferred equivalent call
			function(transparency)
				return {
					Color3 = buttonVariants.container.style.Color3,
					Transparency = transparency,
				}
			end
		)
		else nil
	local flexItem

	if result.fillBehavior then
		flexItem = {
			FlexMode = if result.fillBehavior == FillBehavior.Fill then Enum.UIFlexMode.Fill else Enum.UIFlexMode.Shrink,
		}
	else
		flexItem = nil
	end

	local v3 = {
		AutomaticSize = x,
		cornerRadius = udim,
		backgroundStyle = backgroundStyle,
		flexItem = flexItem,
		stroke = if buttonVariants.container.stroke
			then {
				Color = buttonVariants.container.stroke.Color,
				Transparency = getTransparency(buttonVariants.container.stroke.Transparency, motion.transparency), -- inferred equivalent call
			}
			else nil,

		Size = UDim2.new(
			if result.fillBehavior == FillBehavior.Fill then 1 else result.width.Scale,
			if result.fillBehavior == FillBehavior.Fill then 0 else result.width.Offset,
			0,
			buttonVariants.container.height
		),

		selection = {
			Selectable = not result.isDisabled and result.Selectable,
			NextSelectionUp = result.NextSelectionUp,
			NextSelectionDown = result.NextSelectionDown,
			NextSelectionLeft = result.NextSelectionLeft,
			NextSelectionRight = result.NextSelectionRight,
		},
		cursor = cursor,
		onActivated = result.onActivated,
		onStateChanged = onStateChanged,
		isDisabled = result.isDisabled or result.isLoading or state2,
		stateLayer = buttonVariants.container.stateLayer,
		tag = buttonVariants.container.tag,
		ref = ref,
	}

	return createElement(
		View,
		withCommonProps(result, v3),
		{
			Loading = if result.isLoading
				then React.createElement("Folder", {}, {
					PresenceWrapper = React.createElement(AnimatePresence, {}, {
						Spinner = React.createElement(Spinner, {
							Size = buttonVariants.icon.size
								- (if Flags.FoundationUsePath2DSpinner then UDim2.fromOffset(
									tokens.Padding.XSmall,
									tokens.Padding.XSmall
								) else UDim2.fromOffset(0, 0)),
							style = motion.transparency:map(function(transparency)
								return {
									Color3 = buttonVariants.content.style.Color3,
									Transparency = transparency,
								}
							end),
							testId = `{result.testId}--spinner`,
						}),
					}),
				})
				else nil,

			IconWrapper = if result.icon
				then React.createElement(View, {
					Size = if result.icon then buttonVariants.icon.size else nil,
					LayoutOrder = if result.icon then (if endAlignedIcon then 3 else 1) else nil,
					testId = if result.icon then `{result.testId}--icon-wrapper` else nil,
				}, {
					Icon = React.createElement(ButtonIcon, {
						icon = result.icon,
						isLoading = result.isLoading,
						variant = result.variant,
						size = result.size,
						disabledTransparencyBinding = motion.transparency,
						textTransparencyBinding = motion2.textTransparency,
						testId = result.testId,
					}),
				})
				else nil,

			Text = if v2
				then React.createElement(Text, {
					Text = state:map(callback),
					RichText = byVariant[result.variant] ~= nil,
					tag = buttonVariants.text.tag,
					textStyle = React.joinBindings({ motion.transparency, motion2.textTransparency }):map(function(list)
						local item = list[1]
						local item2 = list[2]
						return {
							Color3 = buttonVariants.content.style.Color3,
							Transparency = item2 + item,
						}
					end),
					LayoutOrder = 2,
					testId = `{result.testId}--text`,
				})
				else nil,

			Gradient = if state2
				then React.createElement("UIGradient", {
					Transparency = animatedBinding:map(onProgressChange),
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Button))