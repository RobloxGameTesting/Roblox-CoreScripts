local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent
local Signals = require(parent.Signals)
local createInExpBugReportStore = require(script.createInExpBugReportStore)

return Signals.createComputed(createInExpBugReportStore)