local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local parent = script.Parent
local parent2 = parent.Parent
local actions = parent2.Actions

local parent3 = parent2.Parent

local eventStream = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventStream

local Analytics = require(parent2.Analytics)
local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local features = if FFlagEnableNewBackpack then require(CorePackages.Workspace.Packages.System).Features else nil
local BackpackScript = if not FFlagEnableNewBackpack then require(parent3.BackpackScript) else nil
local ShowMenu = require(actions.ShowMenu)

local result = Analytics.new():withEventStream(eventStream.new(RbxAnalyticsService))

local function OpenMenu(_)
	return function(object)
		if GuiService.MenuIsOpen then
			if VRService.VREnabled then
				GuiService:SetMenuIsOpen(false, "VRMenu")
			else
				return
			end
		end

		if FFlagEnableNewBackpack then
			features.setVisibility(features.FeatureName.Backpack, false)

			if features.getVisibility(features.FeatureName.Backpack) then
				return
			end
		else
			if BackpackScript.IsOpen then
				BackpackScript.OpenClose()
			end

			if BackpackScript.IsOpen then
				return
			end
		end

		result:onMenuOpened()

		object:dispatch(ShowMenu())
	end
end

return OpenMenu