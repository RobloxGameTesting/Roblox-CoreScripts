local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local ControlState = Foundation.Enums.ControlState

local submitFreeTrialTopBarChip = require(InExperienceShop.submitFreeTrialTopBarChip)
local getChipDismissInput = require(script.Parent.getChipDismissInput)
local isDismissSwipe = require(script.Parent.isDismissSwipe)

local function useFreeTrialChipDismiss(data)
	local isVisible = data.isVisible
	local isSettled = data.isSettled
	local revealLayer = data.revealLayer
	local chipRef = data.chipRef
	local hovered, setHovered = React.useState(false)
	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)
	local chipDismissInput, v = getChipDismissInput()

	local function cancelHoverHide() -- 3 equivalent calls inferred from this helper
		local current = ref2.current
		if current ~= nil then
			task.cancel(current)
			ref2.current = nil
		end
	end

	local function showCloseButton() -- 3 equivalent calls inferred from this helper
		cancelHoverHide() -- inferred equivalent call
		setHovered(true)
	end

	local function scheduleHideCloseButton() -- 2 equivalent calls inferred from this helper
		cancelHoverHide() -- inferred equivalent call
		ref2.current = task.delay(0.15, function()
			ref2.current = nil
			setHovered(false)
		end)
	end

	local function onChipStateChanged(p)
		if p == ControlState.Hover or p == ControlState.Selected then
			showCloseButton() -- inferred equivalent call
		elseif p == ControlState.Default or p == ControlState.Initialize then
			scheduleHideCloseButton() -- inferred equivalent call
		end
	end

	local function onCloseActivated()
		submitFreeTrialTopBarChip.dismiss()
	end

	local function onCloseStateChanged(p)
		if p == ControlState.Hover or p == ControlState.Pressed then
			showCloseButton() -- inferred equivalent call
		end
	end

	local function consumeSuppressedActivation(): boolean
		if ref.current then
			ref.current = false
			return true
		end
		return false
	end

	local ref3 = React.useRef(function(_) end)
	local ref4 = React.useRef(function(_) end)

	React.useLayoutEffect(function()
		local current = chipRef.current
		if current == nil or not isVisible then
			return
		end

		local connections = {}
		if chipDismissInput then
			table.insert(
				connections,
				current.MouseEnter:Connect(function()
					showCloseButton() -- inferred equivalent call
				end)
			)

			table.insert(
				connections,
				current.MouseLeave:Connect(function()
					scheduleHideCloseButton() -- inferred equivalent call
				end)
			)
		end

		if v then
			local position
			local function onTouchBegan(input)
				if input.UserInputType == Enum.UserInputType.Touch then
					position = input.Position
				end
			end
			local function onTouchEnded(input)
				if input.UserInputType ~= Enum.UserInputType.Touch or position == nil then
					return
				end
				local offset = input.Position - position
				position = nil
				if isDismissSwipe(offset.X, offset.Y) then
					ref.current = true
					submitFreeTrialTopBarChip.dismiss()
				end
			end
			ref3.current = onTouchBegan
			ref4.current = onTouchEnded
			table.insert(connections, current.InputBegan:Connect(onTouchBegan))
			table.insert(connections, current.InputEnded:Connect(onTouchEnded))
		end

		return function()
			function ref3.current(_) end
			function ref4.current(_) end
			for _, connection in connections do
				connection:Disconnect()
			end
			cancelHoverHide() -- inferred equivalent call
		end
	end, { isVisible, isSettled, revealLayer, chipDismissInput, v })

	return {
		hovered = hovered,
		pointerDismiss = chipDismissInput,
		onChipStateChanged = onChipStateChanged,
		onCloseActivated = onCloseActivated,
		onCloseStateChanged = onCloseStateChanged,
		onTouchBegan = function(input)
			ref3.current(input)
		end,
		onTouchEnded = function(input)
			ref4.current(input)
		end,
		consumeSuppressedActivation = consumeSuppressedActivation,
	}
end

return useFreeTrialChipDismiss