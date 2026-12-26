local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local BuildModeLaunch = require(parent.BuildExperiencePlaytestLaunch.BuildModeLaunch)
local Foundation = require(parent.Foundation)

local ColorMode = Foundation.Enums.ColorMode

local function toThemeName(launchThemeName: string?): string? -- 1 equivalent call inferred from this helper
	if launchThemeName == nil then
		return nil
	end
	for _, v in Foundation.Enums.ThemeName do
		if v == launchThemeName then
			return launchThemeName
		end
	end
	return nil
end

local function getLaunchFoundationTheme(p: string)
	local launchSelectedTheme = BuildModeLaunch:getLaunchSelectedTheme() or p
	local launchThemeName = BuildModeLaunch:getLaunchThemeName()
	return {
		colorMode = if launchSelectedTheme == "light" then ColorMode.Light else ColorMode.Dark,
		themeName = toThemeName(launchThemeName), -- inferred equivalent call
	}
end

return getLaunchFoundationTheme