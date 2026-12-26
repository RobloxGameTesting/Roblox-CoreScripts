local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider

local BugReporterInExpApp = require(CorePackages.Workspace.Packages.BugReporting).BugReporterInExpApp

local inExpBugReport = Instance.new("ScreenGui")
inExpBugReport.Name = "InExpBugReport"
inExpBugReport.AutoLocalize = false
inExpBugReport.DisplayOrder = 7
inExpBugReport.IgnoreGuiInset = true
inExpBugReport.ResetOnSpawn = false
inExpBugReport.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
inExpBugReport.Parent = CoreGui

local root = ReactRoblox.createRoot(inExpBugReport)
root:render(React.createElement(CoreScriptsRootProvider, nil, {
	BugReporterInExpApp = React.createElement(BugReporterInExpApp),
}))

return root