local InGameAssetReporting = script:FindFirstAncestor("InGameAssetReporting")
local parent = InGameAssetReporting.Parent

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")
local HttpService = game:GetService("HttpService")
local ContentProvider = game:GetService("ContentProvider")

local React = require(parent.React)
local withLocalization = require(parent.Localization).withLocalization
local ScreenshotManager = require(parent.Screenshot).ScreenshotManager
local LuauPolyfill = require(parent.LuauPolyfill)
local clearTimeout = LuauPolyfill.clearTimeout
local setTimeout = LuauPolyfill.setTimeout

local Constants = require(InGameAssetReporting.InGameAssetReportUI.Resources.Constants)
local AnalyticsReducer = require(InGameAssetReporting.InGameAssetReportUI.Resources.AnalyticsReducer)
local SceneAnalysis = require(InGameAssetReporting.Analysis.SceneAnalysis)
local InGameAssetReportSubmitDialog = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetReportSubmitDialog)
local InGameAssetReportCompleteModal = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetReportCompleteModal)

local InGameAssetIPInfringementErrorModal = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetIPInfringementErrorModal)

local InGameAssetReportIPInfringementModal = require(InGameAssetReporting.InGameAssetReportUI.Components.InGameAssetReportIPInfringementModal)

local ReportPreciseSelectionLandscapeHeader = require(InGameAssetReporting.InGameAssetReportUI.Components.PreciseSelection.ReportPreciseSelectionLandscapeHeader)

local ReportPreciseSelectionPortraitHeaderFooter = require(InGameAssetReporting.InGameAssetReportUI.Components.PreciseSelection.ReportPreciseSelectionPortraitHeaderFooter)
local buildReport = require(InGameAssetReporting.Utility.buildReport)
local InGameAssetReportAnalytics = require(InGameAssetReporting.InGameAssetReportUI.Resources.InGameAssetReportAnalytics)
local getHighlightModeVariant = require(InGameAssetReporting.Utility.getHighlightModeVariant)

local defineFastFlag = game:DefineFastFlag("PreciseSelectionBugfixesEnabled", false)
local FFlagPrefillPreciseSelectionChoices = require(parent.SharedFlags).FFlagPrefillPreciseSelectionChoices

local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")
local text2 = string.gsub(string.gsub(text, "http:", "https:"), "https://www", "https://apis")
local url = text2 .. "rights-management-api/rights/v1/snapshots"

local function InGameAssetReportModePreciseSelection(data)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(false)
	local screenshot_id, set_screenshot_id = React.useState("")
	local results, setResults = React.useState(nil)
	local state4, setState4 = React.useState(true)
	local v, analyticsDispatch = React.useReducer(AnalyticsReducer, Constants.AnalyticsInitialState)
	local connection, setConnection = React.useState(nil)
	local connection2, setConnection2 = React.useState(nil)
	local state5, setState5 = React.useState(nil)
	local isCoachmarkOpen, setIsCoachmarkOpen = React.useState(false)
	local state6, setState6 = React.useState(nil)
	local reportCode, setReportCode = React.useState("")
	local errorCode, setErrorCode = React.useState(nil)
	local isReportExperienceLoading, setIsReportExperienceLoading = React.useState(false)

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
		setState6(setTimeout(function()
			setIsCoachmarkOpen(true)
		end, 10000))
	end, { setIsCoachmarkOpen, setState6 })

	local onCoachmarkClose = React.useCallback(function()
		setIsCoachmarkOpen(false)
		if state6 then
			clearTimeout(state6)
		end
	end, { setIsCoachmarkOpen, state6 })

	local callback = React.useCallback(
		function()
			if defineFastFlag then
				if screenshot_id == "" then
					ScreenshotManager:TakeScreenshotWithCallback(set_screenshot_id, nil)
				end
			elseif not screenshot_id then
				ScreenshotManager:TakeScreenshotWithCallback(set_screenshot_id, nil)
			end

			onCoachmarkClose()

			setState(true)

			analyticsDispatch({
				type = Constants.AnalyticsActions.SetViewportInformation,
				viewport_size_x = viewportSize.X,
				viewport_size_y = viewportSize.Y,
				is_portrait_mode = isSmallPortraitMode,
			})
			analyticsDispatch({ type = Constants.AnalyticsActions.IncrementNextCount })
		end,
		{
			setState,
			set_screenshot_id,
			screenshot_id,
			viewportSize,
			isSmallPortraitMode,
			analyticsDispatch,
			onCoachmarkClose,
		}
	)

	local nextAction = React.useCallback(function()
		setResults(SceneAnalysis.interpretAndExtractItemsFromInstanceForPreciseSelection(state5))

		callback()
	end, { callback, setResults, state5 })

	local backAction = React.useCallback(function()
		InGameAssetReportAnalytics(v, 2)
		data.backAction()
	end, { data.backAction, v })

	React.useEffect(
		function()
			if connection2 then
				connection2:Disconnect()
			end
			local itemSelectedInCaptureModeConnection = ExperienceStateCaptureService.ItemSelectedInCaptureMode:Connect(function(p)
				setState5(p)
				if p then
					analyticsDispatch({
						type = Constants.AnalyticsActions.IncremementAnnotationCount,
					})
					if defineFastFlag then
						onCoachmarkClose()
					end
				end
				if UserInputService.PreferredInput ~= Enum.PreferredInput.Touch then
					setResults(SceneAnalysis.interpretAndExtractItemsFromInstanceForPreciseSelection(p))
					callback()
				end
			end)
			setConnection2(itemSelectedInCaptureModeConnection)
		end,
		{
			setState5,
			setConnection2,
			callback,
			setResults,
			analyticsDispatch,
			onCoachmarkClose,
		}
	)

	local onSubmit = React.useCallback(
		function(reason_selection: string, surface_selection: string, list)
			if reason_selection == "ip infringement" then
				if not results or not results.extractedAssets then
					setErrorCode(Constants.IpErrorCodes.ClientNoAssetsExtracted)
					return
				end

				local contents = {}
				for k, list2 in pairs(results.extractedAssets) do
					for _, item in ipairs(list2) do
						local text = if k == "Package" then item.id else item

						if text then
							local content_id = string.match(text, "%d+")
							if content_id and content_id ~= "" then
								table.insert(contents, {
									content_type = "Asset",
									content_id = content_id,
								})
							end
						end
					end
				end

				if #contents > 0 then
					local value = {
						screenshot_id = screenshot_id,
						universe_id = game.GameId,
						contents = contents,
					}
					local internal = HttpService:RequestInternal({
						Url = url,
						Method = "POST",
						Headers = {
							["Content-Type"] = "application/json",
							Accept = "application/json",
						},
						Body = HttpService:JSONEncode(value),
					})

					internal:Start(function(_, p)
						if p.StatusCode == 200 then
							local success, result = pcall(HttpService.JSONDecode, HttpService, p.Body)
							if success and result and result.code then
								setReportCode(result.code)
								setState3(true)
								return
							end
							setErrorCode(Constants.IpErrorCodes.Unknown)
						else
							local v = Constants.IpErrorCodes.Unknown
							local success, result = pcall(HttpService.JSONDecode, HttpService, p.Body)
							if success and result and result.app_error_code and result.app_error_code ~= "" then
								v = result.app_error_code
							end
							setErrorCode(v)
						end
					end)
				else
					setErrorCode(Constants.IpErrorCodes.ClientNoAssetsExtracted)
				end
			else
				setState(false)
				setState2(true)
				analyticsDispatch({
					type = Constants.AnalyticsActions.SetExtractionResults,
					results = results,
					final_annotation_count = 0,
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

				local highlightModeVariant = getHighlightModeVariant()
				analyticsDispatch({
					type = Constants.AnalyticsActions.SetVariant,
					variant = highlightModeVariant,
				})

				local report = buildReport(
					Players.LocalPlayer.UserId,
					screenshot_id,
					results,
					reason_selection,
					surface_selection,
					list,
					{},
					nil,
					highlightModeVariant
				)

				if report then
					Players:ReportAbuseV3(Players.LocalPlayer, report)
				end
			end
		end,
		{
			results,
			setState,
			setState2,
			screenshot_id,
			setErrorCode,
			setState3,
			setReportCode,
			analyticsDispatch,
		}
	)

	local onBack = React.useCallback(function()
		setResults(nil)
		setState(false)
		ExperienceStateCaptureService:ResetHighlight()
	end, { setState, setResults })

	local onClose = React.useCallback(function()
		setState2(false)
		InGameAssetReportAnalytics(v, 1)
		data.onReportComplete()
	end, { data.onReportComplete, setState2, v })

	local callback2 = React.useCallback(function()
		if state4 then
			setState4(false)
		else
			analyticsDispatch({
				type = Constants.AnalyticsActions.SetDidUserResize,
				did_user_resize = true,
			})
		end
	end, { state4, state, analyticsDispatch, setState4 })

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
	end, { backAction, setConnection })

	local onBack2 = React.useCallback(function()
		setErrorCode(nil)
	end, {})

	local onReportExperience = React.useCallback(
		function()
			setIsReportExperienceLoading(true)

			local body = HttpService:JSONEncode({
				screenshot_id = screenshot_id,
				universe_id = game.GameId,
				contents = {},
			})

			local internal = HttpService:RequestInternal({
				Url = url,
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json",
					Accept = "application/json",
				},
				Body = body,
			})

			internal:Start(function(_, p)
				setIsReportExperienceLoading(false)
				if p.StatusCode == 200 then
					local success, result = pcall(HttpService.JSONDecode, HttpService, p.Body)
					if success and result and result.code then
						setReportCode(result.code)
						setErrorCode(nil)
						setState3(true)
						return
					end
				end
				setErrorCode(Constants.IpErrorCodes.Unknown)
			end)
		end,
		{
			screenshot_id,
			setReportCode,
			setErrorCode,
			setState3,
			setIsReportExperienceLoading,
		}
	)

	return withLocalization({
		mainTitle = "Feature.ReportAbuse.Label.HighlightProblemPrecise",
		next = "CommonUI.Controls.Action.Continue",
		coachmarkTitle = "Feature.ReportAbuse.Label.CantSelectTitle",
		coachmarkText = "Feature.ReportAbuse.Label.CantSelectSubtitle",
	})(function(props)
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			[React.Change.AbsoluteSize] = callback2,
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
					then React.createElement(ReportPreciseSelectionPortraitHeaderFooter.PortraitModeHeader, {
						titleText = props.mainTitle,
						nextText = props.next,
						backAction = backAction,
					})
					else React.createElement(ReportPreciseSelectionLandscapeHeader, {
						titleText = props.mainTitle,
						nextText = props.next,
						nextAction = nextAction,
						backAction = backAction,
						coachmarkTitle = props.coachmarkTitle,
						coachmarkText = props.coachmarkText,
						isCoachmarkOpen = isCoachmarkOpen,
						onCoachmarkClose = onCoachmarkClose,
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
						ReportPreciseSelectionPortraitHeaderFooter.PortraitModeFooter,
						{
							nextAction = nextAction,
							nextText = props.next,
							isCoachmarkOpen = isCoachmarkOpen,
							onCoachmarkClose = onCoachmarkClose,
							coachmarkTitle = props.coachmarkTitle,
							coachmarkText = props.coachmarkText,
						}
					),
				})
				else nil,

			SubmitDialog = if state
				then React.createElement(InGameAssetReportSubmitDialog, {
					screenSize = viewportSize,
					onSubmit = onSubmit,
					onBack = onBack,
					analyticsDispatch = analyticsDispatch,
					extractionResult = if FFlagPrefillPreciseSelectionChoices then results else nil,
				})
				else nil,

			ReportCompleteModal = if state2
				then React.createElement(InGameAssetReportCompleteModal, {
					screenSize = viewportSize,
					onClose = onClose,
				})
				else nil,

			IPInfringementModal = if state3
				then React.createElement(InGameAssetReportIPInfringementModal, {
					screenSize = viewportSize,
					reportCode = reportCode,
					onClose = onClose,
				})
				else nil,

			ErrorModal = if errorCode ~= nil
				then React.createElement(InGameAssetIPInfringementErrorModal, {
					screenSize = viewportSize,
					onBack = onBack2,
					errorCode = errorCode,
					onReportExperience = onReportExperience,
					isReportExperienceLoading = isReportExperienceLoading,
				})
				else nil,
		})
	end)
end

return InGameAssetReportModePreciseSelection