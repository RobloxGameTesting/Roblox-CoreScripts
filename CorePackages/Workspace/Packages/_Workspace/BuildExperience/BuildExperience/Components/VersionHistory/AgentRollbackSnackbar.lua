local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local duration = game:DefineFastInt("BuildAgentRollbackSnackbarAutoDismissSeconds", 4)

local function AgentRollbackSnackbar(props)
	local overlay = Foundation.Hooks.useOverlay()
	local tokens = Foundation.Hooks.useTokens()

	React.useEffect(function()
		local thread = task.delay(duration, props.onClose)
		return function()
			task.cancel(thread)
		end
	end, { props.onClose })

	if overlay == nil then
		return nil
	end

	return ReactRoblox.createPortal(
		React.createElement(Foundation.Snackbar_DEPRECATED, {
			AnchorPoint = Vector2.new(0.5, 1),
			onClose = props.onClose,
			Position = UDim2.new(0.5, 0, 1, -tokens.Padding.XLarge),
			testId = "build-agent-rollback-snackbar",
			title = props.title,
			ZIndex = 999,
		}),
		overlay
	)
end

return AgentRollbackSnackbar