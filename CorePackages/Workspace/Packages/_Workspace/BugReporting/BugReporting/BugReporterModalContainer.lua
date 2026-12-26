local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local SystemInfoProtocol = require(parent.SystemInfoProtocol)
local AppCommonLib = require(parent.AppCommonLib)

local BugReporterModal = require(script.Parent.BugReporterModal)
local useBugReporterModalProps = require(script.Parent.useBugReporterModalProps)
local BugReporterTypes = require(script.Parent.BugReporterTypes)

local minCommentLength = game:DefineFastInt("InAppBugReporterMinCommentLength", 15)

local function BugReporterModalContainer(p)
	local bugReporterModalProps = useBugReporterModalProps(Dash.assign(p, {
		minCommentLength = minCommentLength,
	}))

	return React.createElement(BugReporterModal, bugReporterModalProps)
end

return BugReporterModalContainer