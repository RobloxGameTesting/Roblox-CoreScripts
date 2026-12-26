local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local Chrome = RobloxGui.Modules.Chrome
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local Service = if Enabled() then require(Chrome.Service) else nil

local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)

local ScreenshotFlowStepHandlerContainer = require(AbuseReportMenu.ReportAnything.Components.ScreenshotFlowStepHandlerContainer)
local ReportAnythingAnalytics = require(AbuseReportMenu.ReportAnything.Utility.ReportAnythingAnalytics)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local state = {
	annotationPageHandle = nil,
	annotationPageFrame = nil,
	annotationPageScreenGui = nil,
}

local function unmountAnnotationPage()
	if FFlagEnableConsoleExpControls and (if FFlagEnableConsoleExpControls then Enabled() else Enabled) then
		Service:setHideShortcutBar("AnnotationModal", false)
	end
	if state.annotationPageHandle ~= nil then
		Roact.unmount(state.annotationPageHandle)
		state.annotationPageHandle = nil
	end
	if state.annotationPageScreenGui ~= nil then
		state.annotationPageFrame.Parent = nil
		state.annotationPageFrame = nil
		state.annotationPageScreenGui = nil
	end
end

local function mountAnnotationPage(entryPoint: string, callback, reportAnythingAnalytics, p, callback2)
	if FFlagEnableConsoleExpControls and (if FFlagEnableConsoleExpControls then Enabled() else Enabled) then
		Service:setHideShortcutBar("AnnotationModal", true)
	end
	local guiInset = GuiService:GetGuiInset()
	if not state.annotationPageScreenGui then
		local annotationPageContents = Instance.new("ScreenGui")
		annotationPageContents.Name = "AnnotationPageContents"
		annotationPageContents.DisplayOrder = 7
		annotationPageContents.Enabled = true
		annotationPageContents.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		annotationPageContents.Parent = CoreGui:FindFirstChild(Constants.AbuseReportMenuPlaceholderFrame, true)

		state.annotationPageScreenGui = annotationPageContents

		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Position = UDim2.new(0, 0, 0, -guiInset.Y)
		frame.Size = UDim2.new(1, 0, 1, guiInset.Y)
		frame.Parent = state.annotationPageScreenGui

		state.annotationPageFrame = frame
	end

	local element = Roact.createElement(ScreenshotFlowStepHandlerContainer, {
		screenshot = p.screenshotContentId,
		entryPoint = entryPoint,
		backAction = function()
			unmountAnnotationPage()
		end,
		dismissAction = function()
			unmountAnnotationPage()
		end,
		finishAnnotationAction = function(annotationPoints)
			unmountAnnotationPage()
			callback2({
				type = Constants.ReportAnythingActions.SetAnnotationPoints,
				annotationPoints = annotationPoints,
			})
			callback2({ type = Constants.ReportAnythingActions.CompleteAttachment })
		end,
		restartAction = function()
			unmountAnnotationPage()

			callback2({ type = Constants.ReportAnythingActions.ClearAll })
			callback()
		end,
		skipAnnotationAction = function()
			unmountAnnotationPage()
			callback2({ type = Constants.ReportAnythingActions.CompleteAttachment })
		end,
		setAnnotationCircleRadius = function(radius)
			callback2({
				type = Constants.ReportAnythingActions.SetAnnotationCircleRadius,
				radius = radius,
			})
		end,
		setAnnotationAreaDimensions = function(width, height)
			callback2({
				type = Constants.ReportAnythingActions.SetAnnotationAreaDimensions,
				width = width,
				height = height,
			})
		end,
		initialAnnotationPoints = {},
		initialPageNumber = 1,
		viewportInfo = p.identificationResults.avatarIDStats.viewportInfo,
		reportAnythingAnalytics = reportAnythingAnalytics,
	})
	callback2({ type = Constants.ReportAnythingActions.SetAnnotationOptionSeen })
	state.annotationPageHandle = Roact.mount(element, state.annotationPageFrame, "AnnotationFlow")
end

return {
	mountAnnotationPage = mountAnnotationPage,
	unmountAnnotationPage = unmountAnnotationPage,
}