local CorePackages = game:GetService("CorePackages")

local Package = script.Parent.Parent
local IsVRAppBuild = require(CorePackages.Workspace.Packages.AppCommonLib).IsVRAppBuild
local PlatformEnum = require(Package.Enums.PlatformEnum)
local FTUXConstants = require(Package.Resources.FTUXConstants)

function IsFTUXExperience(p)
	if p == PlatformEnum.QuestVR then
		return IsVRAppBuild() and tostring(game.PlaceId) == FTUXConstants[PlatformEnum.QuestVR].ExperienceIds.PlaceId
	end

	return false
end

return IsFTUXExperience