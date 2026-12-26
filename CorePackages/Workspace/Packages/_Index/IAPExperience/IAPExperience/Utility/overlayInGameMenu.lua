local Package = script.Parent.Parent.Parent
local React = require(Package.React)
local AppCommonLib = require(Package.AppCommonLib)
local SharedFlags = require(Package.SharedFlags)

local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

return function(component)
	if AppCommonLib.IsVRAppBuild() or AppCommonLib.isTenFootInterface() then
		return component
	end

	local purchasePromptDisplayOrder = 10
	if FFlagKeepSideSheetOpenBesideMenu then
		purchasePromptDisplayOrder = require(Package.InExperienceSideSheetStore.Constants).PurchasePromptDisplayOrder
	end

	return React.createElement("ScreenGui", {
		Enabled = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		DisplayOrder = purchasePromptDisplayOrder,
		IgnoreGuiInset = true,
	}, { Component = component })
end