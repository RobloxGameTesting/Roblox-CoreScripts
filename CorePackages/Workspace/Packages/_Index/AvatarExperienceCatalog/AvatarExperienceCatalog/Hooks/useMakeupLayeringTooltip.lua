local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)

local useMakeupFtux = require(script.Parent.useMakeupFtux)

local defineFastInt = game:DefineFastInt("AXMakeupLayeringTooltipShowDelayMS", 500)
local duration = game:DefineFastInt("AXMakeupLayeringTooltipDismissTimeoutSeconds", 5)

local function useMakeupLayeringTooltip(flag: boolean)
	local makeupFtux = useMakeupFtux()
	local showTooltip, setShowTooltip = React.useState(false)

	React.useEffect(function()
		if not flag or not makeupFtux.shouldShowMakeupLayeringTooltip() then
			setShowTooltip(false)
			return
		end

		local thread = task.delay(defineFastInt / 1000, function()
			setShowTooltip(true)
			makeupFtux.markMakeupLayeringTooltipSeen()
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { flag })

	React.useEffect(function()
		if not showTooltip then
			return
		end

		local thread = task.delay(duration, function()
			setShowTooltip(false)
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { showTooltip })

	local dismissTooltip = React.useCallback(function()
		setShowTooltip(false)
	end, {})

	return {
		showTooltip = showTooltip,
		dismissTooltip = dismissTooltip,
	}
end

return useMakeupLayeringTooltip