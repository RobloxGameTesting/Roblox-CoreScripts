local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local function useAnimateFullscreen(flag: boolean, callback, p)
	local flag2 = callback ~= nil
	local v = if flag and flag2 then 0 else 1
	local state, setState = React.useState(v)

	local state2, setState2 = React.useState(false)
	local callback2 = React.useCallback(function()
		setState2(false)
	end, {})

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(v, callback2)

	React.useEffect(function()
		if v == state then
			return nil
		end

		setState(v)
		setState2(true)
		fn(ReactOtter.spring(v, p))
		return nil
	end, { v, state, p })

	return (state2 or flag) and flag2, animatedBinding
end

return useAnimateFullscreen