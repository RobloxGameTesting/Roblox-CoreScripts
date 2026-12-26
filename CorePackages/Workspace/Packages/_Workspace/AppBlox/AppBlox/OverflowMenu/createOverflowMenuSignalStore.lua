local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local Signals = require(parent.Signals)

local function createOverflowMenuSignalStore()
	local signal, fn = Signals.createSignal(nil)

	local function getIsMenuOpen(p: string): boolean -- 2 equivalent calls inferred from this helper
		local result = signal(false)
		return result == p
	end

	local function openMenu(p: string) -- 1 equivalent call inferred from this helper
		fn(p)
	end

	local function closeMenu(p: string) -- 1 equivalent call inferred from this helper
		if getIsMenuOpen(p) then -- inferred equivalent call
			fn(nil)
		end
	end

	local function toggleMenu(p: string)
		if getIsMenuOpen(p) then -- inferred equivalent call
			closeMenu(p) -- inferred equivalent call
		else
			openMenu(p) -- inferred equivalent call
		end
	end

	return {
		getActiveMenuKey = signal,
		getIsMenuOpen = getIsMenuOpen,
		openMenu = openMenu,
		closeMenu = closeMenu,
		toggleMenu = toggleMenu,
	}
end

return createOverflowMenuSignalStore