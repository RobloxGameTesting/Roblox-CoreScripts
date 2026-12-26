local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent
local React = require(parent.React)

local useScreen = require(foundation.Providers.Overlay.useScreen)

local function useScreenHeight()
	local screen = useScreen()
	local state, setState = React.useState(screen and screen.AbsoluteSize.Y or 0)

	React.useLayoutEffect(function()
		local absoluteSizeChangedConnection

		if screen then
			setState(screen.AbsoluteSize.Y)
			absoluteSizeChangedConnection = screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				setState(screen.AbsoluteSize.Y)
			end)
		end

		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { screen })

	return state
end

return useScreenHeight