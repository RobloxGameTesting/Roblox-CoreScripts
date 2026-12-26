local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)

local GetImmersiveChromeStore = require(Moments.Stores.GetImmersiveChromeStore)

local options = {
	dampingRatio = 1,
	frequency = 3,
	restingVelocityLimit = 0.1,
	restingPositionLimit = 0.1,
}

local function useChromeRatio()
	local immersiveChromeStore = GetImmersiveChromeStore(false)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(1)

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local chromeVisible = immersiveChromeStore.getChromeVisible(p)
			fn((ReactOtter.spring(if chromeVisible then 1 else 0, options)))
		end)
		return effect
	end, { immersiveChromeStore })

	return animatedBinding
end

return useChromeRatio