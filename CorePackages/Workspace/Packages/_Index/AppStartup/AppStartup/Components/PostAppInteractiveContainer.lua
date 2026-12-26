local AppStartup = script:FindFirstAncestor("AppStartup")
local parent = AppStartup.Parent

local AppStartupSequence = require(AppStartup.AppStartupSequence)
local AppCommonLib = require(parent.AppCommonLib)
local React = require(parent.React)

return function(p)
	local state, setState = React.useState(p.appStartupSequence.isInteractive)

	React.useEffect(function()
		local changedConnection

		if p.appStartupSequence.isInteractive then
			setState(true)
		else
			changedConnection = p.appStartupSequence.changed:connect(function()
				setState(p.appStartupSequence.isInteractive)
				if changedConnection ~= nil and p.appStartupSequence.isInteractive then
					changedConnection:disconnect()
					changedConnection = nil
				end
			end)
		end

		return if changedConnection then changedConnection.disconnect else nil
	end, { p.appStartupSequence })
	return React.createElement(React.Fragment, nil, if state then p.children else {})
end