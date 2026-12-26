local AvatarEditorService = game:GetService("AvatarEditorService")
local CorePackages = game:GetService("CorePackages")

local showAvatarChangeFeatureRestriction = require(CorePackages.Workspace.Packages.AvatarExperienceCommon).Utils.showAvatarChangeFeatureRestriction

local function showSaveAvatarTimeoutFeatureRestriction(p)
	(p or AvatarEditorService):SignalSaveAvatarPermissionDenied()
	showAvatarChangeFeatureRestriction()
end

return showSaveAvatarTimeoutFeatureRestriction