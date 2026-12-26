local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)

local function useAutocompleteKeyboardNavigation(flag: boolean, callback, p)
	local ref = React.useRef({})
	local text = "AutocompleteSourcesSink_" .. tostring(ref)
	local inputBegan = if p ~= nil then p.InputBegan else UserInputService.InputBegan

	React.useEffect(function()
		if callback == nil then
			return
		end
		local connection = inputBegan:Connect(function(input)
			callback(input.KeyCode)
		end)
		return function()
			connection:Disconnect()
		end
	end, { callback, inputBegan })

	React.useEffect(function()
		if not flag then
			return
		end
		ContextActionService:BindCoreAction(text, function()
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Escape)
		return function()
			ContextActionService:UnbindCoreAction(text)
		end
	end, { flag, text })
end

return useAutocompleteKeyboardNavigation