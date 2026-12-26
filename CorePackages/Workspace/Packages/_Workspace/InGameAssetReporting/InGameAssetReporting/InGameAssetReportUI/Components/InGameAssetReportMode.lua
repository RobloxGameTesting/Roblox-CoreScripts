local InGameAssetReporting = script:FindFirstAncestor("InGameAssetReporting")
local parent = InGameAssetReporting.Parent

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local withLocalization = require(parent.Localization).withLocalization
local ScreenshotManager = require(parent.Screenshot).ScreenshotManager

local Constants = require(InGameAssetReporting.InGameAssetReportUI.Resources.Constants)
local AnalyticsReducer = require(InGameAssetReporting.InGameAssetReportUI.Resources.AnalyticsReducer)
local SceneAnalysis = require(InGameAssetReporting.Analysis.SceneAnalysis)
local InGameAssetReportSubmitDialog = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetReportSubmitDialog)
local InGameAssetReportErrorModal = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetReportErrorModal)
local InGameAssetReportCompleteModal = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetReportCompleteModal)
local InGameAssetReportLandscapeHeader = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetReportLandscapeHeader)

local InGameAssetReportPortraitHeaderFooter = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetReportPortraitHeaderFooter)
local ScreenshotHighlighter = require(InGameAssetReporting.InGameAssetReportUI.Components.ScreenshotHighlighter)
local buildReport = require(InGameAssetReporting.Utility.buildReport)
local InGameAssetReportAnalytics = require(InGameAssetReporting.InGameAssetReportUI.Resources.InGameAssetReportAnalytics)

local function fn(p)
	return p.point
end

local function fn2(p)
	return p.interpretationResult
end

local function InGameAssetReportMode(data)
	local annotationPoints, setAnnotationPoints = React.useState({})
	local state, setState = React.useState({})
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(false)
	local state4, setState4 = React.useState(false)
	local state5, setState5 = React.useState("")
	local results, setResults = React.useState(nil)
	local state6, setState6 = React.useState(nil)
	local state7, setState7 = React.useState(true)
	local v, analyticsDispatch = React.useReducer(AnalyticsReducer, Constants.AnalyticsInitialState)
	local connection, setConnection = React.useState(nil)

	local currentCamera = game.Workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local isSmallPortraitMode = data.getIsSmallPortraitMode(viewportSize)

	React.useEffect(function()
		analyticsDispatch({
			type = Constants.AnalyticsActions.AccumulateForTimeSpent,
			accumulated_time_ms = workspace:GetServerTimeNow() * 1000,
		})
		analyticsDispatch({
			type = Constants.AnalyticsActions.SetPlaceId,
			place_id = game.PlaceId,
		})
	end, {})

	local handleNewAnnotationPoint = React.useCallback(function(point: Vector2, p: number)
		local state = {
			point = point,
			interpretationResult = SceneAnalysis.interpretAnnotation(
				point * viewportSize,
				p * math.max(viewportSize.X, viewportSize.Y),
				function() end
			),
		}

		state.signalConnection = ExperienceStateCaptureService.ItemSelectedInCaptureMode:Once(function(engineSignalItem)
			state.engineSignalItem = engineSignalItem
		end)

		for _, annotationPoint in ipairs(annotationPoints) do
			annotationPoint.signalConnection:Disconnect()
		end

		if #annotationPoints == 0 and state5 == "" then
			ScreenshotManager:TakeScreenshotWithCallback(setState5, nil)
		end

		local clone = table.clone(annotationPoints)
		table.insert(clone, state)
		setAnnotationPoints(clone)
		setState({})

		analyticsDispatch({ type = Constants.AnalyticsActions.IncremementAnnotationCount })

		task.defer(state.interpretationResult.raycastComputation)
	end, { annotationPoints, setAnnotationPoints, setState, state5 })

	local undoAnnotationPoints = React.useCallback(function()
		if #annotationPoints > 0 then
			local clone = table.clone(annotationPoints)
			local clone2 = table.clone(state)

			table.insert(clone2, table.remove(clone))

			setState(clone2)
			setAnnotationPoints(clone)

			analyticsDispatch({ type = Constants.AnalyticsActions.IncremementAnnotationUndoCount })
		end
	end, { setAnnotationPoints, annotationPoints, setState, state })

	local redoAnnotationPoints = React.useCallback(function()
		if #state > 0 then
			local clone = table.clone(annotationPoints)
			local clone2 = table.clone(state)

			table.insert(clone, table.remove(clone2))

			setState(clone2)
			setAnnotationPoints(clone)

			analyticsDispatch({ type = Constants.AnalyticsActions.IncremementAnnotationRedoCount })
		end
	end, { annotationPoints, state })

	local nextAction = React.useCallback(
		function()
			if #annotationPoints == 0 and state5 == "" then
				ScreenshotManager:TakeScreenshotWithCallback(setState5, nil)
			end

			local mapped = Cryo.List.map(annotationPoints, function(annotationPoint)
				return annotationPoint.engineSignalItem
			end)
			local interpretInstanceListForGUIObjects = SceneAnalysis.interpretInstanceListForGUIObjects(mapped)
			local itemsFromInterpretations = SceneAnalysis.extractItemsFromInterpretations(
				{ interpretInstanceListForGUIObjects },
				function() end
			)
			setState6(itemsFromInterpretations)
			task.defer(itemsFromInterpretations.computation)

			local mapped2 = Cryo.List.map(annotationPoints, fn2)
			local itemsFromInterpretations2 = SceneAnalysis.extractItemsFromInterpretations(mapped2, function() end)
			setResults(itemsFromInterpretations2)
			setState2(true)

			analyticsDispatch({
				type = Constants.AnalyticsActions.SetViewportInformation,
				viewport_size_x = viewportSize.X,
				viewport_size_y = viewportSize.Y,
				is_portrait_mode = isSmallPortraitMode,
			})
			analyticsDispatch({ type = Constants.AnalyticsActions.IncrementNextCount })

			task.defer(itemsFromInterpretations2.computation)
		end,
		{ annotationPoints, setState2, setResults, state5, viewportSize, isSmallPortraitMode }
	)

	local backAction = React.useCallback(function()
		InGameAssetReportAnalytics(v, 2)
		data.backAction()
	end, { data.backAction, v })

	local mapped = Cryo.List.map(annotationPoints, fn)

	local onSubmit = React.useCallback(
		function(reason_selection: string, surface_selection: string, list)
			setState2(false)
			setState3(true)

			analyticsDispatch({
				type = Constants.AnalyticsActions.SetExtractionResults,
				results = results,
				final_annotation_count = #annotationPoints,
			})

			analyticsDispatch({
				type = Constants.AnalyticsActions.SetReasonSelection,
				reason_selection = reason_selection,
			})

			analyticsDispatch({
				type = Constants.AnalyticsActions.SetSurfaceSelection,
				surface_selection = surface_selection,
			})

			analyticsDispatch({
				type = Constants.AnalyticsActions.SetCommentAdded,
				comment_added = #list > 0,
			})

			local report = buildReport(
				Players.LocalPlayer.UserId,
				state5,
				results,
				reason_selection,
				surface_selection,
				list,
				mapped,
				state6
			)

			if report then
				Players:ReportAbuseV3(Players.LocalPlayer, report)
			end
		end,
		{
			results,
			state6,
			setState2,
			setState3,
			state5,
			annotationPoints,
			mapped,
		}
	)

	local onBack = React.useCallback(function()
		setResults(nil)
		setState2(false)
	end, { setState2, setResults })

	local onClose = React.useCallback(function()
		setState3(false)
		InGameAssetReportAnalytics(v, 1)
		data.onReportComplete()
	end, { data.onReportComplete, annotationPoints, setState3, v })

	local onExceedMaxAnnotationLimit = React.useCallback(function()
		for _, annotationPoint in ipairs(annotationPoints) do
			annotationPoint.signalConnection:Disconnect()
		end

		setState4(true)
	end, { setState4, annotationPoints })

	local onBack2 = React.useCallback(function()
		setState4(false)
	end, {})

	local callback = React.useCallback(function()
		if state7 then
			setState7(false)
		else
			analyticsDispatch({
				type = Constants.AnalyticsActions.SetDidUserResize,
				did_user_resize = true,
			})
		end

		if not state2 then
			setAnnotationPoints({})
			setState({})
		end
	end, { state7, state2 })

	local isUndoEnabled = #annotationPoints > 0
	local isRedoEnabled = #state > 0

	React.useEffect(function()
		if connection then
			connection:Disconnect()
		end

		local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.Escape then
				backAction()
			end
		end)

		setConnection(inputEndedConnection)
	end, { backAction })

	return withLocalization({
		mainTitle = "Feature.ReportAbuse.Label.HighlightProblem",
		next = "CommonUI.Controls.Action.Continue",
	})(function(p)
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			[React.Change.AbsoluteSize] = callback,
		}, {
			Header = React.createElement("TextButton", {
				Size = UDim2.new(1, 0, 0, 72),
				BackgroundTransparency = 1,
				ZIndex = 2,
				AutoButtonColor = false,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				InGameAssetReportModeHeader = if isSmallPortraitMode
					then React.createElement(InGameAssetReportPortraitHeaderFooter.PortraitModeHeader, {
						titleText = p.mainTitle,
						nextText = p.next,
						backAction = backAction,
						undoAnnotationPoints = undoAnnotationPoints,
						redoAnnotationPoints = redoAnnotationPoints,
						isRedoEnabled = isRedoEnabled,
						isUndoEnabled = isUndoEnabled,
						annotationPoints = annotationPoints,
					})
					else React.createElement(InGameAssetReportLandscapeHeader, {
						titleText = p.mainTitle,
						nextText = p.next,
						nextAction = nextAction,
						backAction = backAction,
						undoAnnotationPoints = undoAnnotationPoints,
						redoAnnotationPoints = redoAnnotationPoints,
						isRedoEnabled = isRedoEnabled,
						isUndoEnabled = isUndoEnabled,
						annotationPoints = annotationPoints,
					}),
			}),
			Footer = if isSmallPortraitMode
				then React.createElement("TextButton", {
					Size = UDim2.new(1, 0, 0, 60),
					Position = UDim2.new(0, 0, 1, -60),
					ZIndex = 2,
					BackgroundTransparency = 1,
					AutoButtonColor = false,
				}, {
					InGameAssetReportModeFooter = React.createElement(
						InGameAssetReportPortraitHeaderFooter.PortraitModeFooter,
						{
							nextAction = nextAction,
							annotationPoints = annotationPoints,
							nextText = p.next,
						}
					),
				})
				else nil,

			ScreenshotAnnotation = React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 1,
			}, {
				Highlighter = React.createElement(ScreenshotHighlighter, {
					annotationPoints = mapped,
					handleNewAnnotationPoint = handleNewAnnotationPoint,
					onExceedMaxAnnotationLimit = onExceedMaxAnnotationLimit,
					ZIndex = 2,
				}, {}),
			}),
			ErrorStateModal = if state4
				then React.createElement(InGameAssetReportErrorModal, {
					screenSize = viewportSize,
					onBack = onBack2,
				})
				else nil,

			SubmitDialog = if state2
				then React.createElement(InGameAssetReportSubmitDialog, {
					screenSize = viewportSize,
					onSubmit = onSubmit,
					onBack = onBack,
					analyticsDispatch = analyticsDispatch,
				})
				else nil,

			ReportCompleteModal = if state3
				then React.createElement(InGameAssetReportCompleteModal, {
					screenSize = viewportSize,
					onClose = onClose,
				})
				else nil,
		})
	end)
end

return InGameAssetReportMode