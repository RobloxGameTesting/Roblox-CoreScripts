local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Config = require(ExpChat.Config)
local parentModule = require(script.Parent)

local function useIsChatBackgroundVisible()
	local result = parentModule(false)

	local getIsFocused = result.getIsFocused or result.getIsTextBoxFocused
	local signalState = SignalsReact.useSignalState(getIsFocused)
	local signalState2 = SignalsReact.useSignalState(result.getLastActivity)

	local state, setState = React.useState(true)
	React.useEffect(function()
		if signalState then
			setState(true)
			return nil
		end

		local duration = Config.ChatWindowBackgroundFadeOutTime - (os.clock() - signalState2)
		if duration <= 0 then
			setState(false)
			return nil
		end
		setState(true)
		local thread = task.delay(duration, function()
			setState(false)
		end)
		return function()
			pcall(task.cancel, thread)
		end
	end, { signalState2, signalState })

	return state
end

return useIsChatBackgroundVisible