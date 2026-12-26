local UserInputService = game:GetService("UserInputService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)

local chatTabNavigationSignal = require(ChatUIPrimitives.chatTabNavigationSignal)

local function withoutTabs(text: string) -- 2 equivalent calls inferred from this helper
	return (string.gsub(text, "\t", ""))
end

local function stripTabs(current) -- 2 equivalent calls inferred from this helper
	local text = current.Text
	local text2 = withoutTabs(text) -- inferred equivalent call
	if text2 == text then
		return
	end
	local cursorPosition = current.CursorPosition
	current.Text = text2

	if cursorPosition > 0 then
		local _, count = string.gsub(string.sub(text, 1, cursorPosition - 1), "\t", "")
		current.CursorPosition = cursorPosition - count
	end
end

local function useInputBarTabNavigation(input, p)
	local v = p or UserInputService
	React.useEffect(function()
		local lastCurrent
		local textChangedConnection

		local function watch(current) -- 1 equivalent call inferred from this helper
			if lastCurrent == current then
				return
			end
			if textChangedConnection then
				textChangedConnection:Disconnect()
			end
			lastCurrent = current
			textChangedConnection = current:GetPropertyChangedSignal("Text"):Connect(function()
				stripTabs(current) -- inferred equivalent call
			end)
		end

		local inputBeganConnection = v.InputBegan:connect(function(input2)
			if input2.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			if input2.KeyCode ~= Enum.KeyCode.Tab then
				return
			end
			local current = input.current
			if current == nil or not current:IsFocused() then
				return
			end
			watch(current) -- inferred equivalent call
			local flag = withoutTabs(current.Text) == "" -- inferred equivalent call
			stripTabs(current) -- inferred equivalent call

			if flag then
				local isModifierKeyDown = input2:IsModifierKeyDown(Enum.ModifierKey.Shift)
				chatTabNavigationSignal:fire(if isModifierKeyDown then -1 else 1)
			end
		end)

		return function()
			inputBeganConnection:Disconnect()
			if textChangedConnection then
				textChangedConnection:Disconnect()
			end
		end
	end, { input, v })
end

return useInputBarTabNavigation