local SocialUpsell = script:FindFirstAncestor("SocialUpsell")

local parent = SocialUpsell.Parent

local Signals = require(parent.Signals)

local Types = require(SocialUpsell.Types)

local v = {
	overlayType = nil,
	overlayProps = {},
}

return function()
	local signal, fn = Signals.createSignal(table.clone(v))
	local computed = Signals.createComputed(function(p)
		local result = signal(p)
		return result.overlayType
	end)
	return {
		getCurrentOverlay = signal,
		setCurrentOverlay = function(overlayType, overlayProps)
			fn({
				overlayType = overlayType,
				overlayProps = overlayProps,
			})
		end,
		getCurrentOverlayType = computed,
		dismissCurrentOverlay = function()
			fn(table.clone(v))
		end,
	}
end