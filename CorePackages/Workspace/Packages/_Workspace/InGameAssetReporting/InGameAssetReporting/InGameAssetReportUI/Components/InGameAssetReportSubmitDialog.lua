local InGameAssetReporting = script:FindFirstAncestor("InGameAssetReporting")
local parent = InGameAssetReporting.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local DsaIllegalContentReporting = require(parent.DsaIllegalContentReporting)
local isShowUKOSAIllegalContentReportingLink = DsaIllegalContentReporting.isShowUKOSAIllegalContentReportingLink
local OSAReportLink = DsaIllegalContentReporting.OSAReportLink

local useLocalization = Localization.Hooks.useLocalization

local DefaultDualDropdownDialog = require(parent.GenericAbuseReporting.DefaultDualDropdownDialog)
local DefaultDualDropdownDialogV2 = require(parent.GenericAbuseReporting.DefaultDualDropdownDialogV2)

local Constants = require(InGameAssetReporting.InGameAssetReportUI.Resources.Constants)
local getPreselectedSurfaceValue = require(InGameAssetReporting.Utility.getPreselectedSurfaceValue)
local SceneAnalysis = require(InGameAssetReporting.Analysis.SceneAnalysis)

local FFlagPrefillPreciseSelectionChoices = require(parent.SharedFlags).FFlagPrefillPreciseSelectionChoices

local FFlagGenericAbuseReportingGranularExports = require(parent.SharedFlags).FFlagGenericAbuseReportingGranularExports
local FFlagDropUnroutableMultiReportOptions = require(parent.SharedFlags).FFlagDropUnroutableMultiReportOptions

local function InGameAssetReportSubmitDialog(props)
	local localization
	if FFlagPrefillPreciseSelectionChoices then
		localization = useLocalization({
			title = "Feature.ReportAbuse.Title.SelectInSceneFinishYourReport",
			problemBullying = "Feature.ReportAbuse.Problem.Bullying",
			problemBullyingDesc = "Feature.ReportAbuse.ProblemDescription.Bullying",
			problemCheating = "Feature.ReportAbuse.Problem.Cheating",
			problemCheatingDesc = "Feature.ReportAbuse.ProblemDescription.Cheating",
			problemDating = "Feature.ReportAbuse.Problem.Dating",
			problemDatingDesc = "Feature.ReportAbuse.ProblemDescription.Dating",
			problemHate = "Feature.ReportAbuse.Problem.Hate",
			problemHateDesc = "Feature.ReportAbuse.ProblemDescription.Hate",
			problemLinks = "Feature.ReportAbuse.Problem.Links",
			problemLinksDesc = "Feature.ReportAbuse.ProblemDescription.Links",
			problemPersonal = "Feature.ReportAbuse.Problem.Personal",
			problemPersonalDesc = "Feature.ReportAbuse.ProblemDescription.Personal",
			problemScamming = "Feature.ReportAbuse.Problem.Scamming",
			problemScammingDesc = "Feature.ReportAbuse.ProblemDescription.Scamming",
			problemSwearing = "Feature.ReportAbuse.Problem.Swearing",
			problemSwearingDesc = "Feature.ReportAbuse.ProblemDescription.Swearing",
			problemViolence = "Feature.ReportAbuse.Problem.Violence",
			problemViolenceDesc = "Feature.ReportAbuse.ProblemDescription.Violence",
			surfaceAvatar = "Feature.ReportAbuse.ProblemSurface.Avatar",
			surfaceDrawing = "Feature.ReportAbuse.ProblemSurface.DrawingOrCreation",
			surfaceExperience = "Feature.ReportAbuse.ProblemSurface.Experience",
			surfaceItem = "Feature.ReportAbuse.ProblemSurface.ItemOrAsset",
			surfaceMovement = "Feature.ReportAbuse.ProblemSurface.Movement",
			surfaceMusic = "Feature.ReportAbuse.ProblemSurface.MusicOrSoundEffect",
			surfaceTextChat = "Feature.ReportAbuse.ProblemSurface.TextChat",
			surfaceUsername = "Feature.ReportAbuse.ProblemSurface.Username",
			problemIPInfringement = "Feature.ReportAbuse.Problem.IpInfringement",
			problemIPInfringementDesc = "Feature.ReportAbuse.ProblemDescription.IpInfringement",
		})
	end

	if FFlagPrefillPreciseSelectionChoices then
		local preselectedSurfaceValue = getPreselectedSurfaceValue(props.extractionResult)
		local prefilled_surface_selection = if preselectedSurfaceValue == "avatar"
			then localization.surfaceAvatar
			elseif preselectedSurfaceValue == "item" then localization.surfaceItem
			elseif preselectedSurfaceValue == "text" then localization.surfaceTextChat
			else nil

		React.useEffect(function()
			if prefilled_surface_selection then
				props.analyticsDispatch({
					type = Constants.AnalyticsActions.SetPrefilledSurfaceSelection,
					prefilled_surface_selection = prefilled_surface_selection,
				})
			end
		end, { prefilled_surface_selection })

		local problems = React.useMemo(function()
			if FFlagDropUnroutableMultiReportOptions then
				return {
					{
						value = "bullying",
						label = localization.problemBullying,
						description = localization.problemBullyingDesc,
					},
					{
						value = "dating",
						label = localization.problemDating,
						description = localization.problemDatingDesc,
					},
					{ value = "hate", label = localization.problemHate, description = localization.problemHateDesc },
					{
						value = "offsite links",
						label = localization.problemLinks,
						description = localization.problemLinksDesc,
					},
					{
						value = "personal question",
						label = localization.problemPersonal,
						description = localization.problemPersonalDesc,
					},
					{
						value = "swearing",
						label = localization.problemSwearing,
						description = localization.problemSwearingDesc,
					},
					{
						value = "violence",
						label = localization.problemViolence,
						description = localization.problemViolenceDesc,
					},
					{
						value = "ip infringement",
						label = localization.problemIPInfringement,
						description = localization.problemIPInfringementDesc,
					},
				}
			end
			return {
				{
					value = "bullying",
					label = localization.problemBullying,
					description = localization.problemBullyingDesc,
				},
				{
					value = "exploiting",
					label = localization.problemCheating,
					description = localization.problemCheatingDesc,
				},
				{ value = "dating", label = localization.problemDating, description = localization.problemDatingDesc },
				{ value = "hate", label = localization.problemHate, description = localization.problemHateDesc },
				{
					value = "offsite links",
					label = localization.problemLinks,
					description = localization.problemLinksDesc,
				},
				{
					value = "personal question",
					label = localization.problemPersonal,
					description = localization.problemPersonalDesc,
				},
				{
					value = "scamming",
					label = localization.problemScamming,
					description = localization.problemScammingDesc,
				},
				{
					value = "swearing",
					label = localization.problemSwearing,
					description = localization.problemSwearingDesc,
				},
				{
					value = "violence",
					label = localization.problemViolence,
					description = localization.problemViolenceDesc,
				},
				{
					value = "ip infringement",
					label = localization.problemIPInfringement,
					description = localization.problemIPInfringementDesc,
				},
			}
		end, {
			localization.problemBullying,
			localization.problemBullyingDesc,
			localization.problemCheating,
			localization.problemCheatingDesc,
			localization.problemDating,
			localization.problemDatingDesc,
			localization.problemHate,
			localization.problemHateDesc,
			localization.problemLinks,
			localization.problemLinksDesc,
			localization.problemPersonal,
			localization.problemPersonalDesc,
			localization.problemScamming,
			localization.problemScammingDesc,
			localization.problemSwearing,
			localization.problemSwearingDesc,
			localization.problemViolence,
			localization.problemViolenceDesc,
			localization.problemIPInfringement,
			localization.problemIPInfringementDesc,
		})

		local surfaces = React.useMemo(function()
			if FFlagDropUnroutableMultiReportOptions then
				return {
					{ value = "avatar", label = localization.surfaceAvatar },
					{ value = "drawing", label = localization.surfaceDrawing },
					{ value = "experience", label = localization.surfaceExperience },
					{ value = "item", label = localization.surfaceItem },
					{ value = "text", label = localization.surfaceTextChat },
				}
			end
			return {
				{ value = "avatar", label = localization.surfaceAvatar },
				{ value = "drawing", label = localization.surfaceDrawing },
				{ value = "experience", label = localization.surfaceExperience },
				{ value = "item", label = localization.surfaceItem },
				{ value = "movement", label = localization.surfaceMovement },
				{ value = "music", label = localization.surfaceMusic },
				{ value = "text", label = localization.surfaceTextChat },
				{ value = "username", label = localization.surfaceUsername },
			}
		end, {
			localization.surfaceAvatar,
			localization.surfaceDrawing,
			localization.surfaceExperience,
			localization.surfaceItem,
			localization.surfaceMovement,
			localization.surfaceMusic,
			localization.surfaceTextChat,
			localization.surfaceUsername,
		})

		local preselected = React.useMemo(function()
			local surface
			if preselectedSurfaceValue ~= nil and surfaces ~= nil then
				for i = 1, #surfaces do
					local surface2 = surfaces[i]
					if surface2 and surface2.value == preselectedSurfaceValue then
						surface = surface2
						break
					end
				end
			end
			return { surface = surface }
		end, { preselectedSurfaceValue, surfaces })

		return React.createElement(DefaultDualDropdownDialogV2, {
			title = localization.title,
			problems = problems,
			surfaces = surfaces,
			preselected = preselected,
			onClose = props.onBack,
			onSubmit = props.onSubmit,
		})
	end

	local reportProblems
	if FFlagDropUnroutableMultiReportOptions then
		reportProblems = {
			{
				localizationKey = "Feature.ReportAbuse.Problem.Bullying",
				value = "bullying",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Bullying",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Dating",
				value = "dating",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Dating",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Hate",
				value = "hate",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Hate",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Links",
				value = "offsite links",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Links",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Personal",
				value = "personal question",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Personal",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Swearing",
				value = "swearing",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Swearing",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Violence",
				value = "violence",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Violence",
			},
		}
	else
		reportProblems = {
			{
				localizationKey = "Feature.ReportAbuse.Problem.Bullying",
				value = "bullying",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Bullying",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Cheating",
				value = "exploiting",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Cheating",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Dating",
				value = "dating",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Dating",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Hate",
				value = "hate",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Hate",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Links",
				value = "offsite links",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Links",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Personal",
				value = "personal question",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Personal",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Scamming",
				value = "scamming",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Scamming",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Swearing",
				value = "swearing",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Swearing",
			},
			{
				localizationKey = "Feature.ReportAbuse.Problem.Violence",
				value = "violence",
				descriptionLocalizationKey = "Feature.ReportAbuse.ProblemDescription.Violence",
			},
		}
	end

	local reportSurfaces
	if FFlagDropUnroutableMultiReportOptions then
		reportSurfaces = {
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.Avatar", value = "avatar" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.DrawingOrCreation", value = "drawing" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.Experience", value = "experience" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.ItemOrAsset", value = "item" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.TextChat", value = "text" },
		}
	else
		reportSurfaces = {
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.Avatar", value = "avatar" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.DrawingOrCreation", value = "drawing" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.Experience", value = "experience" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.ItemOrAsset", value = "item" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.Movement", value = "movement" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.MusicOrSoundEffect", value = "music" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.TextChat", value = "text" },
			{ localizationKey = "Feature.ReportAbuse.ProblemSurface.Username", value = "username" },
		}
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, {
		SubmitReportDialog = React.createElement(DefaultDualDropdownDialog, {
			analyticsContext = "Test",
			localizationKeys = {
				formTitle = "Feature.ReportAbuse.Title.SelectInSceneFinishYourReport",
				formSubmit = "Feature.ReportAbuse.Label.Report",
			},
			onSubmitProps = {
				hasNextSteps = true,
				onProceedToNextStep = if FFlagGenericAbuseReportingGranularExports
					then function(p: string, p2: string, p3: string): boolean
						props.onSubmit(p, p2, p3)
						return true
					end
					else props.onSubmit,
			},
			onCloseProps = {
				hasPreviousSteps = false,
				onAbandon = props.onBack,
			},
			footerContent = function()
				if isShowUKOSAIllegalContentReportingLink() then
					return React.createElement(
						View,
						{ tag = "size-full-0 auto-y" },
						{
							OSALink = React.createElement(OSAReportLink),
						}
					)
				end
				return nil
			end,

			reportProblems = reportProblems,
			reportSurfaces = reportSurfaces,
		}),
	})
end

return InGameAssetReportSubmitDialog