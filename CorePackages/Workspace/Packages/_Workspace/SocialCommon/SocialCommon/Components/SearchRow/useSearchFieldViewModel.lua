local UserInputService = game:GetService("UserInputService")

local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface

local FFlagAppChatSearchFieldReleaseFocusOnConsoleKeyboard = require(SocialCommon.Flags.FFlagAppChatSearchFieldReleaseFocusOnConsoleKeyboard)

local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local SearchFieldView = require(script.Parent.SearchFieldView)

local function useSearchFieldViewModel(props)
	local ref = React.useRef(nil)
	local onExit = props.onExit
	local onChanged = props.onChanged

	local ref2 = React.useRef(Enum.KeyCode.None)

	local ref3 = React.useRef(false)

	local onFocusLost = React.useCallback(function(input)
		ref2.current = if input then input.KeyCode else Enum.KeyCode.None

		ref3.current = false
	end, {})

	local callback = React.useCallback(
		InputHandlers.onRelease(function(object)
			local current = ref2.current

			local flag = current ~= Enum.KeyCode.None
				and object.eventData ~= nil
				and object.eventData.KeyCode == current

			if not flag and onExit == nil then
				return
			end

			object:cancel()

			if flag then
				ref2.current = Enum.KeyCode.None
				return
			end

			onExit()
		end),
		{ onExit or false }
	)

	local ref4 = React.useRef(nil)
	local containerRef = ReactFocusNavigation.useEventHandler(
		FocusNavigationEventNameEnum.NavigateBack,
		callback,
		nil,
		ref4
	)

	local callback2 = React.useCallback(function(): boolean
		local focusedTextBox = UserInputService:GetFocusedTextBox()
		local current = ref4.current
		if focusedTextBox and current and not focusedTextBox:IsDescendantOf(current) then
			focusedTextBox:ReleaseFocus()
			return true
		end
		return false
	end, {})

	React.useEffect(function()
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
			local current = ref4.current
			local focusedTextBox = UserInputService:GetFocusedTextBox()
			local isMouseButton1 = input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			if not isMouseButton1 or not current or not focusedTextBox or focusedTextBox:IsDescendantOf(current) then
				return
			end
			local basePlayerGui = current:FindFirstAncestorWhichIsA("BasePlayerGui")
			if not basePlayerGui then
				return
			end
			for _, instance in basePlayerGui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y) do
				if instance.Active then
					if instance:IsDescendantOf(current) and callback2() and ref.current then
						ref.current.focus()
					end
					return
				end
			end
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { callback2 })

	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)

	local callback3 = React.useCallback(
		function()
			if ref4.current and focusNavigation and focusNavigation.focusedGuiObject:getValue() ~= nil then
				focusGuiObject(ref4.current)
			end
		end,
		{
			focusGuiObject,
			focusNavigation,
		}
	)

	local onChanged2 = React.useCallback(function(kind: string)
		if kind == "" then
			callback3()
			if not (FFlagAppChatSearchFieldReleaseFocusOnConsoleKeyboard and isTenFootInterface()) then
				ref3.current = true
				if ref.current then
					ref.current.focus()
				end
			end
		end
		onChanged(kind)
	end, { onChanged, callback3 })

	local onFocusGained = props.onFocusGained
	local callback4 = React.useCallback(function()
		if ref3.current then
			ref3.current = false
			return
		end
		if onFocusGained then
			onFocusGained()
		end
	end, { onFocusGained })

	if FFlagAppChatSearchFieldReleaseFocusOnConsoleKeyboard and isTenFootInterface() then
		React.useEffect(function()
			local current = ref4.current
			if current == nil then
				return
			end

			local textBox = current:FindFirstChildWhichIsA("TextBox", true)
			if textBox == nil then
				return
			end

			local returnPressedFromOnScreenKeyboardConnection = textBox.ReturnPressedFromOnScreenKeyboard:Connect(function()
				textBox:ReleaseFocus()
			end)
			return function()
				returnPressedFromOnScreenKeyboardConnection:Disconnect()
			end
		end, {})
	end

	local shouldAutoFocus = props.shouldAutoFocus or false
	React.useEffect(function()
		if shouldAutoFocus then
			callback3()
			callback2()
			if ref.current then
				ref.current.focus()
			end
		end
	end, { shouldAutoFocus, callback3, callback2 })

	return {
		text = props.text,
		placeholder = props.placeholder,
		onChanged = onChanged2,
		onFocusGained = if onFocusGained then callback4 else nil,
		onFocusLost = onFocusLost,
		inputRef = ref,
		containerRef = containerRef,
		testId = props.testId,
		LayoutOrder = props.LayoutOrder,
	}
end

return useSearchFieldViewModel