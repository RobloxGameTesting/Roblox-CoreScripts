local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

local Constants = require(AbuseReportMenu.Components.Constants)
local useHideForScreenshot = require(AbuseReportMenu.Hooks.useHideForScreenshot)
local useCaptureScreenshot = require(AbuseReportMenu.Hooks.useCaptureScreenshot)
local reportAnythingReducer = require(AbuseReportMenu.Reducers.reportAnythingReducer)
local TnSIXPWrapper = require(AbuseReportMenu.IXP.TnSIXPWrapper)

return function(p, p2, p3, callback)
	local reportAnythingAvatarEnabled = TnSIXPWrapper.getReportAnythingAvatarEnabled()
	local reportAnythingExperienceEnabled = TnSIXPWrapper.getReportAnythingExperienceEnabled()

	local v, fn = React.useReducer(reportAnythingReducer, Constants.ReportAnythingInitialState)

	local v2 = (reportAnythingAvatarEnabled or reportAnythingExperienceEnabled) and v.screenshotContentId == ""

	local captureScreenshot = useCaptureScreenshot(
		React.useCallback(function(screenshotContentId)
			fn({
				type = Constants.ReportAnythingActions.SetScreenshotContentId,
				screenshotContentId = screenshotContentId,
			})
		end),
		React.useCallback(function(screenshotId)
			fn({
				type = Constants.ReportAnythingActions.SetScreenshotId,
				screenshotId = screenshotId,
			})
		end),
		React.useCallback(function(identificationResults)
			fn({
				type = Constants.ReportAnythingActions.SetIdentificationResults,
				identificationResults = identificationResults,
			})
		end)
	)
	local function fn2()
		callback(v, fn)
	end
	useHideForScreenshot(
		v2,
		p,
		p2,
		p3,
		captureScreenshot,
		fn2
	)

	return v, fn
end