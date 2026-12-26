local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local PeopleService = require(parent.PeopleService)

local View = Foundation.View
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor
local useSignalState = SignalsReact.useSignalState

local Flags = PeopleService.getService("Flags")
local GetFFlagAddPeoplePageCardLayout = Flags.GetFFlagAddPeoplePageCardLayout

local function useIconName(data, signalState: string, signalState2: boolean)
	return React.useMemo(function()
		if data.animatedIcon then
			return signalState
		end

		if data.icon then
			if data.icon.off and data.buttonState then
				return if signalState2 then data.icon.off else data.icon.on
			end
			return data.icon.on
		end

		return ""
	end, { signalState, signalState2, data.icon, data.animatedIcon, data.buttonState })
end

local function useTransparency(isDisabled: boolean, tokens) -- 1 equivalent call inferred from this helper
	return React.useMemo(function()
		if isDisabled then
			return tokens.Color.Common.Shadow.Transparency
		end
		return nil
	end, { isDisabled })
end

local function useButtonSize(hasText: boolean, tokens) -- 1 equivalent call inferred from this helper
	return React.useMemo(function(): UDim2
		if hasText then
			return UDim2.fromOffset(tokens.Size.Size_1800 * 2, tokens.Size.Size_1000)
		end
		return UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000)
	end, { hasText })
end

local function MemoizedIconElement(props)
	local tokens = useTokens()

	local signalState = useSignalState(props.animatedIcon or Signals.createSignal(""))
	local signalState2 = useSignalState(props.buttonState or Signals.createSignal(false))
	local isDisabled = useSignalState(props.isGrayedOut or Signals.createSignal(false))

	local iconName = useIconName(props, signalState, signalState2)
	local transparency = useTransparency(isDisabled, tokens) -- inferred equivalent call
	local transparency2 = if props.isBuilderIcon then nil else transparency

	return React.useMemo(
		function()
			if not iconName or iconName == "" then
				return nil
			elseif props.isBuilderIcon then
				return (React.createElement(IconButton, {
					icon = iconName,
					size = IconSize.Medium,
					LayoutOrder = props.LayoutOrder,
					Selectable = false,
					variant = ButtonVariant.Utility,
					isDisabled = isDisabled,
					onActivated = props.onActivated,
					ref = props.onMount,
				}))
			end
			return (React.createElement(Icon, {
				name = iconName,
				size = IconSize.Medium,
				LayoutOrder = props.LayoutOrder,
				style = { Transparency = transparency2 },
			}))
		end,
		{
			props.isBuilderIcon,
			iconName,
			props.LayoutOrder,
			isDisabled,
			props.onActivated,
			props.onMount,
			transparency2,
		}
	)
end

local function createTextElement(text: string, isDisabled: boolean?, signalState, onActivated, layoutOrder: number) -- 1 equivalent call inferred from this helper
	if not text then
		return nil
	end

	return React.createElement(Button, {
		text = text,
		fillBehavior = FillBehavior.Fill,
		Selectable = false,
		variant = if isDisabled then ButtonVariant.Text else signalState,
		onActivated = onActivated,
		LayoutOrder = layoutOrder,
	})
end

local function PersonButton(props)
	local tokens = useTokens()

	local isDisabled = useSignalState(props.isDisabled or Signals.createSignal(false))
	local signalState = useSignalState(
		type(props.text) == "function" and props.text or Signals.createSignal(props.text)
	)
	local signalState2 = useSignalState(
		type(props.buttonVariant) == "function" and props.buttonVariant or Signals.createSignal(props.buttonVariant)
	)

	local size = useButtonSize(props.text ~= nil, tokens) -- inferred equivalent call

	local selectionImageObject = useCursor({
		radius = UDim.new(0, tokens.Radius.Medium),
		offset = tokens.Size.Size_150,
		borderWidth = tokens.Stroke.Thicker,
	})

	local textElement = createTextElement(signalState, isDisabled, signalState2, props.onActivated, 2) -- inferred equivalent call

	local createElement = React.createElement
	local tag

	if GetFFlagAddPeoplePageCardLayout() then
		tag = {
			["radius-medium row align-y-center align-x-center"] = true,
			["bg-action-standard"] = not props.text and not props.isBackgroundTransparent,
		}
	else
		tag = {
			["radius-medium row align-y-center align-x-center"] = props.text ~= nil,
			["radius-medium row align-y-center align-x-center bg-action-standard"] = props.text == nil,
		}
	end

	local props2 = {
		tag = tag,
		Size = size,
		LayoutOrder = props.LayoutOrder,
		onActivated = props.onActivated,
		isDisabled = isDisabled,
		selection = { SelectionImageObject = selectionImageObject },
		ref = props.onMount,
	}

	return createElement(View, props2, {
		Icon = React.createElement(MemoizedIconElement, {
			icon = props.icon,
			animatedIcon = props.animatedIcon,
			buttonState = props.buttonState,
			LayoutOrder = props.LayoutOrder,
			isGrayedOut = props.isGrayedOut,
			isBuilderIcon = props.isBuilderIcon,
			onActivated = props.onActivated,
			onMount = props.onMount,
		}),
		Text = textElement,
	})
end

return PersonButton