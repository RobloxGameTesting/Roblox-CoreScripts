local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")

local useIsStickyShortcutBarEnabled = require(AppShortcutBar.Hooks.useIsStickyShortcutBarEnabled)
local useStickyShortcutBarExposureLogging = require(AppShortcutBar.Hooks.useStickyShortcutBarExposureLogging)

local function StickyShortcutBarExposureLogger(p)
	local isStickyShortcutBarEnabled = useIsStickyShortcutBarEnabled(p.currentPage)
	useStickyShortcutBarExposureLogging(isStickyShortcutBarEnabled)

	return nil
end

return StickyShortcutBarExposureLogger