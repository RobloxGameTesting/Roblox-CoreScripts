local GuiService = game:GetService("GuiService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local ReactUtils = require(parent.ReactUtils)
local Otter = require(parent.Otter)
local useDismissOnEscapeOrMenu = require(ChatUIPrimitives.Hooks.useDismissOnEscapeOrMenu)
local FFlagExpChatExpressionTrayReducedMotion = require(ChatUIPrimitives.Flags.FFlagExpChatExpressionTrayReducedMotion)

local useEventConnection = ReactUtils.useEventConnection

local options = {
	dampingRatio = 1,
	frequency = 3.5,
}

local function getSafeInsets()
	local insetArea = GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets)
	local guiServiceInsetArea = GuiService:GetInsetArea(Enum.ScreenInsets.None)
	return {
		left = math.max(0, insetArea.Min.X - guiServiceInsetArea.Min.X),
		right = math.max(0, guiServiceInsetArea.Max.X - insetArea.Max.X),
		bottom = math.max(0, guiServiceInsetArea.Max.Y - insetArea.Max.Y),
	}
end

local function insetsEqual(p, safeInsets): boolean -- 1 equivalent call inferred from this helper
	return p.left == safeInsets.left and p.right == safeInsets.right and p.bottom == safeInsets.bottom
end

local function ExpressionSheetView(props)
	local overlay = Foundation.Hooks.useOverlay()
	local reducedMotion = false
	if FFlagExpChatExpressionTrayReducedMotion then
		reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	end
	local isOpen = props.isOpen
	local height = props.height or 240

	local state, setState = React.useState(false)
	local state2, setState2 = React.useBinding(1)
	local ref = React.useRef(nil)

	local state3, setState3 = React.useState(getSafeInsets)
	local callback = React.useCallback(function()
		setState3(function(p)
			local safeInsets = getSafeInsets()
			if insetsEqual(p, safeInsets) then -- inferred equivalent call
				return p
			end
			return safeInsets
		end)
	end, {})
	useEventConnection(
		if overlay ~= nil then overlay:GetPropertyChangedSignal("AbsoluteSize") else nil,
		callback
	)

	local yOffset = height + state3.bottom

	React.useEffect(function()
		if reducedMotion then
			if ref.current then
				ref.current:destroy()
				ref.current = nil
			end
			setState2(if isOpen then 0 else 1)
			setState(isOpen)
		elseif isOpen then
			setState(true)
			if ref.current then
				ref.current:destroy()
			end
			local singleMotor = Otter.createSingleMotor(state2:getValue())
			ref.current = singleMotor
			singleMotor:onStep(setState2)
			singleMotor:setGoal(Otter.spring(0, options))
		elseif ref.current then
			ref.current:setGoal(Otter.spring(1, options))
			ref.current:onComplete(function()
				setState(false)
			end)
		end
	end, { isOpen, reducedMotion })

	React.useEffect(function()
		return function()
			if ref.current then
				ref.current:destroy()
				ref.current = nil
			end
		end
	end, {})

	useDismissOnEscapeOrMenu(isOpen, props.onPressedOutside)

	if not state or overlay == nil then
		return nil
	end

	return ReactRoblox.createPortal(
		React.createElement(
			Foundation.View,
			{ tag = "size-full" },
			{
				Backdrop = if isOpen
					then React.createElement("TextButton", {
						Text = "",
						AutoButtonColor = false,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 1,
						[React.Event.Activated] = props.onPressedOutside,
					})
					else nil,

				Tray = React.createElement(Foundation.View, {
					Position = state2:map(function(value: number)
						return UDim2.new(0.5, 0, 1, math.round(value * yOffset))
					end),
					Size = UDim2.new(1, 0, 0, yOffset),
					ZIndex = 2,
					tag = "anchor-bottom-center stroke-standard stroke-default clip bg-surface-200",
					padding = {
						bottom = UDim.new(0, state3.bottom),
						left = UDim.new(0, state3.left),
						right = UDim.new(0, state3.right),
					},
					onActivated = function() end,
					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
				}, { Container = props.content }),
			}
		),
		overlay
	)
end

return React.memo(ExpressionSheetView)