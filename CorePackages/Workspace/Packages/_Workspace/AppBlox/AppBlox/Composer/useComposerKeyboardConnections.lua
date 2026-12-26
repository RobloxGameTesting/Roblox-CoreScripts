local UserInputService = game:GetService("UserInputService")

local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent

local appBloxParent = script:FindFirstAncestor("AppBlox").Parent

local React = require(parent.React)

local FFlagAppBloxComposerLatestReturnHandler = require(appBloxParent.SharedFlags).FFlagAppBloxComposerLatestReturnHandler

local function isReturnKey(keyCode): boolean -- 1 equivalent call inferred from this helper
	return keyCode == Enum.KeyCode.Return or keyCode == Enum.KeyCode.KeypadEnter
end

local functions = {
	current = function() end,
}

local function useComposerKeyboardConnections(data)
	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)

	local currentFunctions = functions
	if FFlagAppBloxComposerLatestReturnHandler then
		currentFunctions = React.useRef(data.onReturnPressed)
		currentFunctions.current = data.onReturnPressed
	end

	local disconnect = React.useCallback(function()
		if ref2.current then
			ref2.current:Disconnect()
			ref2.current = nil
		end
		ref.current = false
	end, {})

	local v
	if FFlagAppBloxComposerLatestReturnHandler then
		v = { data.enabled, data.inputBegan }
	else
		v = { data.enabled, data.onReturnPressed }
	end
	local connect = React.useCallback(function()
		if not data.enabled or ref.current then
			return
		end

		ref2.current = (data.inputBegan or UserInputService.InputBegan):Connect(function(input, flag: boolean)
			if isReturnKey(input.KeyCode) then -- inferred equivalent call
				local fn
				if FFlagAppBloxComposerLatestReturnHandler then
					fn = currentFunctions.current
				else
					fn = data.onReturnPressed
				end
				fn(
					flag,
					UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
						or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
				)
			end
		end)
		ref.current = true
	end, v)

	React.useEffect(function()
		return function()
			disconnect()
		end
	end, { disconnect })

	return {
		connect = connect,
		disconnect = disconnect,
	}
end

return useComposerKeyboardConnections