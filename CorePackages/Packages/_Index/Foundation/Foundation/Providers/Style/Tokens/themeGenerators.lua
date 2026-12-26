local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local ColorMode = require(Foundation.Enums.ColorMode)
local RbxDesignFoundations = require(parent.RbxDesignFoundations)
local ThemeName = require(Foundation.Enums.ThemeName)

local function getGenerator(key, p)
	local themes = RbxDesignFoundations.themes

	local theme = themes[key] or themes[ThemeName.Default]
	local result = theme()
	return if p == ColorMode.Light then result.Light else result.Dark
end

return { getGenerator = getGenerator }