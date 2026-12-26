local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local FocusNavigationContext = require(parent.ReactFocusNavigation).FocusNavigationContext
local InputType = require(parent.InputType)
local SharedFlags = require(parent.SharedFlags)
local FFlagFriendsChatConversationListFocusNav = SharedFlags.FFlagFriendsChatConversationListFocusNav
local FFlagExpChatTabShortcutNav = SharedFlags.FFlagExpChatTabShortcutNav

local v = FFlagFriendsChatConversationListFocusNav or FFlagExpChatTabShortcutNav

local function useFocusInputBar(input)
	local focusNavigation
	if v then
		focusNavigation = React.useContext(FocusNavigationContext)
	end
	local ref = React.useRef(nil)
	local ref2 = input or ref

	local ref3 = React.useRef(false)

	local focus = React.useCallback(function()
		task.delay(0, function()
			local current = ref2.current
			if current == nil then
				return
			end
			if v then
				local inputGroup = InputType.getInputGroup(UserInputService:GetLastInputType())
				if inputGroup == InputType.InputTypeConstants.Gamepad then
					if focusNavigation ~= nil then
						focusNavigation:focusGuiObject(current, false)
					end
				else
					GuiService.SelectedCoreObject = nil
				end
			end
			if not current:IsFocused() then
				ref3.current = true
				current:CaptureFocus()
			end
		end)
	end, { ref2, focusNavigation })

	React.useEffect(function()
		return function()
			if not ref3.current then
				return
			end
			local localPlayer = Players.LocalPlayer
			if localPlayer then
				local textBox = Instance.new("TextBox")
				textBox.Visible = false
				textBox.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
				textBox:CaptureFocus()
				textBox:ReleaseFocus()
				textBox:Destroy()
			end
		end
	end, {})

	return {
		ref = ref2,
		focus = focus,
	}
end

return useFocusInputBar