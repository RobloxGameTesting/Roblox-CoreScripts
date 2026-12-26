local ThemeBackground = script:FindFirstAncestor("ThemeBackground")
local parent = ThemeBackground.Parent

local Signals = require(parent.Signals)

local ThemeBackgroundTypes = require(ThemeBackground.ThemeBackgroundTypes)

local zeros = table.freeze({
	position = Vector2.zero,
	size = Vector2.zero,
})

local function createThemeBackgroundStore()
	local signal, fn = Signals.createSignal(nil)
	local signal2, fn2 = Signals.createSignal(zeros)

	local function setThemeBackground(themeBackground)
		fn(themeBackground)
	end

	local function setGeometry(geometry)
		fn2(geometry)
	end

	local function reset()
		fn(nil)
		fn2(zeros)
	end

	return {
		getThemeBackground = signal,
		getGeometry = signal2,
		setThemeBackground = setThemeBackground,
		setGeometry = setGeometry,
		reset = reset,
	}
end

return createThemeBackgroundStore