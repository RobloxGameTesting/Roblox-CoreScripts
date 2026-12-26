local ContextActionService = game:GetService("ContextActionService")

local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local function useCloseOnEscapeEffect(p: string, current)
	local ref = React.useRef(current)
	React.useEffect(function()
		ref.current = current
	end, { current })

	React.useEffect(function()
		ContextActionService:BindCoreAction(
			p,
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					ref.current()
				end

				return Enum.ContextActionResult.Pass
			end,
			false,
			Enum.KeyCode.Escape
		)

		return function()
			ContextActionService:UnbindCoreAction(p)
		end
	end, { p })
end

return useCloseOnEscapeEffect