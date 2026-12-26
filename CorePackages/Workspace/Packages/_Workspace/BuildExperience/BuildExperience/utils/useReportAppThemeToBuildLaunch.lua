local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local BuildModeLaunch = require(parent.BuildExperiencePlaytestLaunch.BuildModeLaunch)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local function useReportAppThemeToBuildLaunch(flag: boolean)
	local config = Foundation.Hooks.useTokens().Config

	local name = (if config ~= nil and config.Theme ~= nil then config.Theme.Name else nil)
		or Foundation.Enums.ThemeName.Default
	React.useEffect(function()
		if flag then
			BuildModeLaunch:setAppThemeName(name)
		end
	end, { flag, name })
end

return useReportAppThemeToBuildLaunch