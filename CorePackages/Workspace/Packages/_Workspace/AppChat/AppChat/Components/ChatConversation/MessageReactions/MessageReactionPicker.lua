local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactRoblox = require(parent.ReactRoblox)
local Reactions = require(parent.Reactions)
local SignalsReact = require(parent.SignalsReact)

local GetMessageReactionPickerStore = require(AppChat.Stores.GetMessageReactionPickerStore)
local FocusedBubbleContext = require(script.Parent.Parent.Bubble.FocusedBubbleContext)
local MessageReactionChip = require(script.Parent.MessageReactionChip)
local getFocusedMessageOffset = require(script.Parent.Parent.Utils.getFocusedMessageOffset)
local useMessageReactionPickerViewModel = require(script.Parent.useMessageReactionPickerViewModel)

local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local vector2 = Vector2.new(1, 0)

local options = { frequency = 3, dampingRatio = 1, restingVelocityLimit = 0.05, restingPositionLimit = 0.0005 }

local function ignorePress() end

local function getAnchorPosition(guiObject, isIncoming: boolean, overlay) -- 3 equivalent calls inferred from this helper
	local x = guiObject.AbsolutePosition.X + (isIncoming and 0 or guiObject.AbsoluteSize.X)
	return Vector2.new(x, guiObject.AbsolutePosition.Y) - overlay.AbsolutePosition
end

local function toScale(p: Vector2, areaSize: Vector2): UDim2 -- 2 equivalent calls inferred from this helper
	local vector = p / areaSize
	return UDim2.fromScale(vector.X, vector.Y)
end

local function getSlot(bubble) -- 1 equivalent call inferred from this helper
	local parent = bubble.Parent
	return if parent ~= nil and parent:IsA("GuiObject") then parent else nil
end

local function OpenReactionPickerContent(props)
	local tokens = Foundation.Hooks.useTokens()
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local openPicker = props.openPicker
	local isOpen = props.isOpen
	local onClosed = props.onClosed

	local callback = React.useCallback(function(p: number)
		if p == 0 then
			onClosed()
		end
	end, { onClosed })
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0, callback)
	React.useEffect(function()
		local v = if isOpen then 1 else 0
		local v2 = if reducedMotion then ReactOtter.instant(v) else ReactOtter.spring(v, options)
		fn(v2)
	end, { isOpen, reducedMotion })

	local current, setCurrent = React.useState(nil)
	local result = React.useMemo(function()
		return { current = current }
	end, { current })

	local messageReactionPickerViewModel = useMessageReactionPickerViewModel(openPicker, isOpen, result)

	local result2 = React.useMemo(function()
		local bubble = openPicker.bubble
		local anchorPosition = getAnchorPosition(bubble, openPicker.isIncoming, props.overlay) -- inferred equivalent call

		local current = props.messageAreaRef.current
		local areaPosition = if current then current.AbsolutePosition - props.overlay.AbsolutePosition else Vector2.zero
		local absoluteSize = if current then current.AbsoluteSize else props.overlay.AbsoluteSize

		local sum = tokens.Size.Size_1000 + 2 * tokens.Padding.Small + tokens.Size.Size_300
		local focusedMessageOffset = getFocusedMessageOffset(
			anchorPosition.Y,
			bubble.AbsoluteSize.Y,
			sum,
			tokens.Padding.Large,
			areaPosition.Y + absoluteSize.Y
		)
		local max = math.max(focusedMessageOffset, areaPosition.Y - anchorPosition.Y)
		local x
		if openPicker.isIncoming then
			x = areaPosition.X + tokens.Padding.XLarge
		else
			x = anchorPosition.X - tokens.Padding.XSmall
		end
		local slot = getSlot(bubble) -- inferred equivalent call
		return {
			homePosition = anchorPosition,
			openPosition = Vector2.new(x, anchorPosition.Y + max),
			slot = slot,
			slotOffset = if slot
				then anchorPosition - getAnchorPosition(slot, openPicker.isIncoming, props.overlay) -- inferred equivalent call
				else Vector2.zero,
			areaPosition = areaPosition,
			areaSize = absoluteSize,
			bubbleSize = bubble.AbsoluteSize,
		}
	end, { openPicker, props.overlay, props.messageAreaRef, tokens })

	local position = React.useMemo(function()
		local slot = result2.slot
		return animatedBinding:map(function(alpha: number)
			local position
			if isOpen or slot == nil then
				position = result2.homePosition
			else
				position = getAnchorPosition(slot, openPicker.isIncoming, props.overlay) + result2.slotOffset -- inferred equivalent call
			end
			local v = position:Lerp(result2.openPosition, alpha)
			local position2 = if isOpen then result2.openPosition else position
			if (v - position2).Magnitude < 0.5 then
				v = position2
			end
			return toScale(v - result2.areaPosition, result2.areaSize)
		end)
	end, { animatedBinding, result2, isOpen, openPicker, props.overlay })

	local isUngrouped = result2.openPosition ~= result2.homePosition and isOpen
	local value = React.useMemo(function()
		return { isUngrouped = isUngrouped }
	end, { isUngrouped })

	local backgroundStyle = React.useMemo(function()
		local backdrop = tokens.Color.Common.Backdrop
		return animatedBinding:map(function(value: number)
			return {
				Color3 = backdrop.Color3,
				Transparency = math.lerp(1, backdrop.Transparency, value),
			}
		end)
	end, { tokens, animatedBinding })

	local anchorPoint = if openPicker.isIncoming then nil else vector2

	return React.createElement(React.Fragment, nil, {
		Overlay = ReactRoblox.createPortal({
			ReactionPickerBackdrop = React.createElement(Foundation.View, {
				tag = "size-full",
				backgroundStyle = backgroundStyle,
				stateLayer = { affordance = StateLayerAffordance.None },
				onActivated = messageReactionPickerViewModel.onDismiss,
				isDisabled = not isOpen,
				ZIndex = 1,
				testId = "MessageReactionPickerBackdrop",
			}),

			ReactionPickerBarAnchor = React.createElement(Foundation.View, {
				Position = UDim2.fromOffset(result2.openPosition.X, result2.openPosition.Y),
				Size = UDim2.fromOffset(result2.bubbleSize.X, result2.bubbleSize.Y),
				AnchorPoint = anchorPoint,
				ref = setCurrent,
			}),
			ReactionPickerArea = React.createElement(Foundation.View, {
				Position = toScale(result2.areaPosition, props.overlay.AbsoluteSize), -- inferred equivalent call
				Size = toScale(result2.areaSize, props.overlay.AbsoluteSize), -- inferred equivalent call
				tag = "clip",
				ZIndex = 2,
			}, {
				ReactionPickerBubble = React.createElement(Foundation.View, {
					tag = "auto-xy",
					Position = position,
					AnchorPoint = anchorPoint,
					testId = "MessageReactionPickerBubble",
				}, {
					Message = React.createElement(Foundation.View, {
						tag = {
							["col auto-xy"] = true,
							["align-x-left"] = openPicker.isIncoming,
							["align-x-right"] = not openPicker.isIncoming,
						},
					}, {
						Bubble = React.createElement(
							FocusedBubbleContext.Provider,
							{ value = value },
							openPicker.renderBubble()
						),
						ReactionChip = React.createElement(MessageReactionChip, {
							conversationId = openPicker.conversationId,
							messageId = openPicker.messageId,
							isIncoming = openPicker.isIncoming,
							layoutOrder = 1,
							isDisabled = true,
						}),
					}),
					InputShield = React.createElement(Foundation.View, {
						tag = "size-full",
						stateLayer = { affordance = StateLayerAffordance.None },
						onActivated = ignorePress,
						ZIndex = 2,
						testId = "MessageReactionPickerBubbleShield",
					}),
				}),
			}),
		}, props.overlay),
		Picker = React.createElement(Reactions.ReactionPickerPopover, messageReactionPickerViewModel),
	})
end

local function OpenReactionPicker(props)
	local overlay = Foundation.Hooks.useOverlay()

	if overlay == nil then
		return nil
	end

	return React.createElement(OpenReactionPickerContent, {
		messageAreaRef = props.messageAreaRef,
		openPicker = props.openPicker,
		isOpen = props.isOpen,
		onClosed = props.onClosed,
		overlay = overlay,
	})
end

local function MessageReactionPicker(props)
	local messageReactionPickerStore = GetMessageReactionPickerStore(false)
	local signalState = SignalsReact.useSignalState(messageReactionPickerStore.getOpenPicker)
	local openPicker = SignalsReact.useSignalState(messageReactionPickerStore.getShownPicker)

	if openPicker == nil then
		return nil
	end

	return React.createElement(OpenReactionPicker, {
		messageAreaRef = props.messageAreaRef,
		openPicker = openPicker,
		isOpen = signalState ~= nil,
		onClosed = messageReactionPickerStore.onPickerClosed,
	})
end

return React.memo(MessageReactionPicker)