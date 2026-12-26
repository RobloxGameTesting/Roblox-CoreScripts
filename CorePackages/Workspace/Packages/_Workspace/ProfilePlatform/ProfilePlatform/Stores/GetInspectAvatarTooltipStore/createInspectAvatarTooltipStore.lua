local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Signals = require(parent.Signals)

local InspectAvatarTooltipImpressionCache = require(script.Parent.InspectAvatarTooltipImpressionCache)

local defineFastInt = game:DefineFastInt("ProfilePlatformInspectAvatarTooltipMaxImpressions", 3)

local function createInspectAvatarTooltipStore()
	local signal, fn = Signals.createSignal(false)

	local function tryShow()
		local value = InspectAvatarTooltipImpressionCache.getValue()
		if value < 0 or value >= defineFastInt then
			fn(false)
			return
		end

		InspectAvatarTooltipImpressionCache.incrementValue()
		fn(true)
	end

	local function hide()
		fn(false)
	end

	local function permanentlyDismiss()
		InspectAvatarTooltipImpressionCache.dismissValue()
		fn(false)
	end

	return {
		getIsOpen = signal,
		tryShow = tryShow,
		hide = hide,
		permanentlyDismiss = permanentlyDismiss,
	}
end

return createInspectAvatarTooltipStore