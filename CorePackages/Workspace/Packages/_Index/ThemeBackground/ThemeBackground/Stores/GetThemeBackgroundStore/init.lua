local ThemeBackground = script:FindFirstAncestor("ThemeBackground")
local parent = ThemeBackground.Parent

local Signals = require(parent.Signals)

local createThemeBackgroundStore = require(script.createThemeBackgroundStore)

return Signals.createComputed(createThemeBackgroundStore)