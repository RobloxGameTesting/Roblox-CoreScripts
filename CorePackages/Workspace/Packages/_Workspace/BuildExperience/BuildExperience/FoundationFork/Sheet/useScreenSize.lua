local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent
local React = require(parent.React)

local useScreen = require(foundation.Providers.Overlay.useScreen)

local function useScreenSize()
	local screen = useScreen()
	local state, setState = React.useState(screen and screen.AbsoluteSize or Vector2.new(0, 0))

	React.useLayoutEffect(function()
		local absoluteSizeChangedConnection

		if screen then
			setState(screen.AbsoluteSize)
			absoluteSizeChangedConnection = screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				setState(screen.AbsoluteSize)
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

return useScreenSize