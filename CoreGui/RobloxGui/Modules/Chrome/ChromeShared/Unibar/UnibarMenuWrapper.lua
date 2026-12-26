local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")

local ReactUtils = require(CorePackages.Packages.ReactUtils)
local React = require(CorePackages.Packages.React)
local UnibarMenu = require(ChromeShared.Unibar.UnibarMenu)
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle
local TooltipProvider = require(ChromeShared.Unibar.Tooltips.TooltipProvider)
local RoactAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy).RoactAppPolicy
local AppFeaturePolicies = require(CorePackages.Workspace.Packages.UniversalAppPolicy).AppFeaturePolicies

local Flags = require(ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider

local function UnibarMenuWrapper(props)
	return React.createElement(
		ReactUtils.ContextStack,
		{
			providers = {
				React.createElement(RoactAppPolicy.Provider, {
					policy = { AppFeaturePolicies },
				}),
				React.createElement(TooltipProvider),
				if FFlagTokenizeUnibarConstantsWithStyleProvider then React.createElement(UnibarStyle.Provider) else nil,
			},
		},
		{
			UnibarMenu = React.createElement(UnibarMenu, props),
		}
	)
end

return UnibarMenuWrapper