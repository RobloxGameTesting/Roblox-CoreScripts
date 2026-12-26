local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local parent = BuildExperiencePlaytestLaunch.Parent

local AppCommonLib = require(parent.AppCommonLib)
local SharedFlags = require(parent.SharedFlags)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local IsVRAppBuild = AppCommonLib.IsVRAppBuild
local isTenFootInterface = AppCommonLib.isTenFootInterface
local FFlagAppNavMyStatsTab = SharedFlags.FFlagAppNavMyStatsTab
local FFlagEnableBuildTabOverride = SharedFlags.FFlagEnableBuildTabOverride

local function canViewBuild(p)
	return (FFlagEnableBuildTabOverride or FFlagAppNavMyStatsTab and p.getCanViewBuild())
		and not IsVRAppBuild()
		and not isTenFootInterface()
end

return canViewBuild