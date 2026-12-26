local UserInputService = game:GetService("UserInputService")

local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local shouldFocusBackButtonOnKey = require(script.Parent.shouldFocusBackButtonOnKey)

local function useFocusBackButtonOnUp(p, p2, p3)
	local focusGuiObject = useFocusGuiObject()
	local v = p3 or UserInputService
	React.useEffect(function()
		if p2 == nil then
			return
		end
		local inputBeganConnection = v.InputBegan:Connect(function(input)
			local current = p.current
			local flag = current ~= nil and v:GetFocusedTextBox() == current
			local text = if current ~= nil then current.Text else nil
			if not shouldFocusBackButtonOnKey(input.KeyCode, flag, text) then
				return
			end
			local current2 = p2.current
			if current2 == nil then
				return
			end
			if current ~= nil then
				current:ReleaseFocus()
			end
			focusGuiObject(current2)
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { p2, v })
end

return useFocusBackButtonOnUp