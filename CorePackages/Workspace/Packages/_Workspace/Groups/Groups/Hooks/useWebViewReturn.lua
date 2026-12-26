local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local Signals = require(parent.Signals)

local signal, fn = Signals.createSignal(0)

local function useWebViewReturn(p)
	React.useEffect(function()
		local listener = p.addListener(RoactNavigation.Events.Action, function(p)
			local lastState = p.lastState
			if lastState and lastState.routeName == AppPage.GenericWebPage then
				fn(signal(false) + 1)
			end
		end)
		return function()
			listener.remove()
		end
	end, { p })
	return signal
end

return useWebViewReturn