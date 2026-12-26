local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local AppTabBarRodux = require(parent.AppTabBarRodux)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local SetTabBarVisible = AppTabBarRodux.Actions.SetTabBarVisible

local function useHideTabBarWhileOpen(flag: boolean)
	local dispatch = useDispatch()

	React.useEffect(function()
		if flag then
			dispatch(SetTabBarVisible(false))
		end

		return function()
			if flag then
				dispatch(SetTabBarVisible(true))
			end
		end
	end, { flag, dispatch })
end

return useHideTabBarWhileOpen