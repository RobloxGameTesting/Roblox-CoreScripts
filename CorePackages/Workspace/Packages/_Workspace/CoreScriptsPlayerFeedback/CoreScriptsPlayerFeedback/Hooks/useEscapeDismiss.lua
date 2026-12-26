local parent = script:FindFirstAncestor("CoreScriptsPlayerFeedback").Parent

local React = require(parent.React)

local ContextActionService = game:GetService("ContextActionService")

local function useEscapeDismiss(p: string, callback)
	React.useEffect(function()
		pcall(function()
			ContextActionService:BindCoreActionAtPriority(
				p,
				function(_, userInputState)
					if userInputState == Enum.UserInputState.Begin then
						callback()
						return Enum.ContextActionResult.Sink
					end
					return Enum.ContextActionResult.Pass
				end,
				false,
				100_000,
				Enum.KeyCode.Escape,
				Enum.KeyCode.ButtonB
			)
		end)

		return function()
			pcall(function()
				ContextActionService:UnbindCoreAction(p)
			end)
		end
	end, { callback, p })
end

return useEscapeDismiss