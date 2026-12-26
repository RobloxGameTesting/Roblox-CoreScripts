local CoreGui = game:GetService("CoreGui")
local AppStartup = script:FindFirstAncestor("AppStartup")
local parent = AppStartup.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local useStartupMessageProps = require(script.Parent.useStartupMessageProps)
local StartupMessage = require(script.Parent.StartupMessage)

local function StartupMessageContainer()
	local startupMessageProps = useStartupMessageProps()

	return ReactRoblox.createPortal({
		React.createElement("ScreenGui", {
			Enabled = true,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			AutoLocalize = false,
			DisplayOrder = 100,
		}, {
			StartupMessage = startupMessageProps.displayStartupMessage
				and React.createElement(StartupMessage, startupMessageProps),
		}),
	}, CoreGui)
end

return React.memo(StartupMessageContainer)