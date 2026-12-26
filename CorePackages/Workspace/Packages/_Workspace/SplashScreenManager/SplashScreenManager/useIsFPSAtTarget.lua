local SplashScreenManager = script:FindFirstAncestor("SplashScreenManager")
local parent = SplashScreenManager.Parent
local React = require(parent.React)
local SplashScreenManager2 = require(script.Parent.SplashScreenManager)

local function useIsFPSAtTarget()
	local state, setState = React.useState(SplashScreenManager2.isFPSAtTarget())
	local callback = React.useCallback(function(p)
		setState(p)
	end, { setState })

	React.useEffect(function()
		SplashScreenManager2.addStatusChangeListener(callback)
		return function()
			SplashScreenManager2.removeStatusChangeListener(callback)
		end
	end, {})

	return state
end

return useIsFPSAtTarget