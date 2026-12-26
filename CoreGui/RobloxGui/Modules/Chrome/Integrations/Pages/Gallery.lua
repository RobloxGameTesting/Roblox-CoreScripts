local Chrome = script:FindFirstAncestor("Chrome")
local CorePackages = game:GetService("CorePackages")

local Service = require(Chrome.Service)
local CommonIcon = require(Chrome.Integrations.CommonIcon)

local CapturesPolicy = require(CorePackages.Workspace.Packages.CapturesInExperience).CapturesPolicy
local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagFixSpatialUICaptures = SharedFlags.FFlagFixSpatialUICaptures
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local InGameMenuIntegrationUtils = require(script.Parent.InGameMenuIntegrationUtils)

local result = CapturesPolicy.PolicyImplementation.read()
local eligibleForCapturesFeature = if result then CapturesPolicy.Mapper(result).eligibleForCapturesFeature() else false
local v = isInExperienceUIVREnabled and FFlagFixSpatialUICaptures
local v2 = eligibleForCapturesFeature and (not v or not isSpatial())

if not v2 then
	return nil
end

local pageOpenSignal = InGameMenuIntegrationUtils.createPageOpenSignal("CapturesPage")

return Service:register({
	initialAvailability = if v2 then Service.AvailabilitySignal.Available else Service.AvailabilitySignal.Unavailable,
	id = "gallery",
	label = "Feature.Captures.Title.Gallery",
	sideSheetPlacement = SideSheetPlacement.BelowFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.MenuBesideSheet else nil,
	activated = function(_)
		InGameMenuIntegrationUtils.toggleIGMPage("CapturesPage", pageOpenSignal:get())
	end,
	isActivated = pageOpenSignal,
	components = {
		Icon = function(_)
			return CommonIcon("Image", nil, pageOpenSignal)
		end,
	},
})