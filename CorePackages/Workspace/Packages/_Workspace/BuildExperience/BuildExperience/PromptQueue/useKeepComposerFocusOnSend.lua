local UserInputService = game:GetService("UserInputService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Responsive = require(parent.Responsive)

local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)

local function useKeepComposerFocusOnSend(data)
	local isPointer = Responsive.usePreferredInput() == Responsive.Input.Pointer
	local v = data.enabled and isPointer
	local ref = React.useRef(data.isOpen)
	ref.current = data.isOpen
	local textBoxRef = data.textBoxRef
	local onSend = data.onSend
	local onQueue = data.onQueue

	local callback = React.useCallback(function()
		task.delay(0, function()
			if ref.current ~= true then
				return
			end
			local current = textBoxRef.current
			if current == nil or current.getIsFocused() == true then
				return
			end
			if UserInputService:GetFocusedTextBox() ~= nil then
				return
			end
			current.focus()
		end)
	end, { textBoxRef })

	local callback2 = React.useCallback(function()
		local current = textBoxRef.current
		local flag = current ~= nil and current.getIsFocused() == true
		local result = onSend()
		if result and flag then
			callback()
		end
		return result
	end, { onSend, textBoxRef, callback })

	local callback3 = React.useCallback(function()
		local v = onQueue ~= nil and onQueue()
		if v then
			callback()
		end
		return v
	end, { onQueue, callback })

	if not v then
		return onSend, onQueue
	end
	return callback2, if onQueue ~= nil then callback3 else nil
end

return useKeepComposerFocusOnSend