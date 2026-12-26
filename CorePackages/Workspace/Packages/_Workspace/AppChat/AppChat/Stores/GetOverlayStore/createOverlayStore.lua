local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local v = {
	overlayType = nil,
	overlayProps = {},
}

local function createOverlayStore()
	local signal, fn = Signals.createSignal(table.clone(v))
	local signal2, setOverlayDefaultProps = Signals.createSignal({})

	return {
		getCurrentOverlay = signal,
		showOverlay = function(overlayType: string, overlayProps)
			fn({
				overlayType = overlayType,
				overlayProps = overlayProps,
			})
		end,
		dismissOverlay = function()
			fn(table.clone(v))
		end,
		getOverlayDefaultProps = signal2,
		setOverlayDefaultProps = setOverlayDefaultProps,
	}
end

return createOverlayStore