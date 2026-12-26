local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local Package = script.Parent.Parent
local ScreenshotDialog = require(Package.Components.ScreenshotDialog)
local ScreenshotReviewDialog = require(Package.Components.ScreenshotReviewDialog)

local Types = require(script.Parent.Parent.Parent.Components.Types)

local function ScreenshotFlowStepHandler(props)
	local state, setState = React.useState(if props.initialPageNumber == nil then 1 else props.initialPageNumber)
	local imageAspectRatio, setImageAspectRatio = React.useState(16 / 9)
	local viewportUISafeAreaHeight, setViewportUISafeAreaHeight = React.useState(800)
	local viewportUISafeAreaWidth, setViewportUISafeAreaWidth = React.useState(800)
	local isSmallPortraitMode, setIsSmallPortraitMode = React.useState(true)
	local onNextPage = React.useCallback(function()
		setState(2)
	end, { setState })
	local backAction = React.useCallback(function()
		setState(1)
	end, { setState })

	React.useEffect(function()
		local currentCamera = game.Workspace.CurrentCamera
		if currentCamera ~= nil then
			local viewportSize = currentCamera.viewportSize
			if props.viewportInfo then
				setImageAspectRatio(props.viewportInfo.width / props.viewportInfo.height)
			else
				setImageAspectRatio(viewportSize.X / viewportSize.Y)
			end
			setViewportUISafeAreaHeight(viewportSize.Y)
			setViewportUISafeAreaWidth(viewportSize.X)
			setIsSmallPortraitMode(viewportSize.X < viewportSize.Y and viewportSize.X < 800)
		end
	end, {})

	local element

	if state == 1 then
		element = React.createElement(ScreenshotReviewDialog, {
			imageAspectRatio = imageAspectRatio,
			isSmallPortraitMode = isSmallPortraitMode,
			viewportUISafeAreaHeight = viewportUISafeAreaHeight,
			viewportUISafeAreaWidth = viewportUISafeAreaWidth,
			onNextPage = onNextPage,
			onBack = props.dismissAction,
			onSkip = props.skipAnnotationAction,
			onRestart = props.restartAction,
			screenshot = props.screenshot,
			reportAnythingAnalytics = props.reportAnythingAnalytics,
		}, {})
	else
		local titleText
		if props.entryPoint == "player" then
			titleText = RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectPerson")
		else
			titleText = RobloxTranslator:FormatByKey("Feature.ReportAbuse.Label.SelectProblem")
		end
		element = React.createElement(ScreenshotDialog, {
			titleText = titleText,
			backAction = backAction,
			dismissAction = props.dismissAction,
			finishAnnotationAction = props.finishAnnotationAction,
			initialAnnotationPoints = props.initialAnnotationPoints,
			isSmallPortraitMode = isSmallPortraitMode,
			screenshot = props.screenshot,
			imageAspectRatio = imageAspectRatio,
			setAnnotationCircleRadius = props.setAnnotationCircleRadius,
			setAnnotationAreaDimensions = props.setAnnotationAreaDimensions,
			reportAnythingAnalytics = props.reportAnythingAnalytics,
		})
	end
	return element
end

return ScreenshotFlowStepHandler