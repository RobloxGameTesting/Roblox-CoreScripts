local CorePackages = game:GetService("CorePackages")
local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local VerticalScrollView = UIBlox.App.Container.VerticalScrollView
local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)
local ReactUtils = require(CorePackages.Packages.ReactUtils)

local Package = script.Parent.Parent

local Constants = require(Package.Resources.Constants)

local SendFeedbackThunk = require(Package.Thunks.SendFeedbackThunk)
local GetSourceLanguageThunk = require(Package.Thunks.GetSourceLanguageThunk)

local SetFeedbackFlowState = require(Package.Actions.SetFeedbackFlowState)
local SetFeedbackReason = require(Package.Actions.SetFeedbackReason)

local TextEntryField = require(Package.Components.TextEntryField)
local ModalDialog = require(Package.Components.ModalDialog)
local ThemedTextLabel = require(Package.Components.PortedComponents.ThemedTextLabel)
local buildImageFeedbackFields = require(Package.Components.buildImageFeedbackFields)

local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization

local RadioButtonList = UIBlox.App.InputButton.RadioButtonList
local ButtonStack = UIBlox.App.Button.ButtonStack
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local withStyle = UIBlox.Core.Style.withStyle

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local GetFFlagEnableSendImageFeedbackToBackend = require(RobloxGui.Modules.Flags.GetFFlagEnableSendImageFeedbackToBackend)

local GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements = require(RobloxGui.Modules.Flags.GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements)
local defineFastFlag = game:DefineFastFlag("EnableFeedbackSelectionUpdate", false)
local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local function getContentAssetUri(content) -- 2 equivalent calls inferred from this helper
	if content ~= nil and content.SourceType == Enum.ContentSourceType.Uri then
		return content.Uri
	end
	return ""
end

local FeedbackReportDialog = Roact.PureComponent:extend("FeedbackReportDialog")

FeedbackReportDialog.validateProps = t.strictInterface({
	isReportDialogOpen = t.boolean,
	screenSize = if FFlagTopBarSignalizeScreenSize then nil else t.Vector2,
	closeDialog = t.optional(t.callback),
	reportCategory = t.optional(t.string),
})

function FeedbackReportDialog:init()
	if defineFastFlag then
		self.state = {
			feedbackText = "",
			feedbackOriginalText = "",
			feedbackIdentifier = "",
			correctTranslationText = "",
			additionalCommentsText = "",
			numFeedbackSubmissionAttempts = 0,
			isGenericSelection = false,
			shouldDisplayFeedbackImage = false,
			feedbackImageUri = "",
			feedbackTranslatedImageUri = "",
		}
	else
		self.state = {
			feedbackText = "",
			feedbackOriginalText = "",
			feedbackIdentifier = "",
			correctTranslationText = "",
			additionalCommentsText = "",
			numFeedbackSubmissionAttempts = 0,
			shouldDisplayFeedbackImage = false,
			feedbackImageUri = "",
			feedbackTranslatedImageUri = "",
		}
	end

	function self.calculateFieldHeight(p: number, p2: number, p3: number): number
		if p < 180 and p3 then
			return p2 * 5
		end
		return p2 * (p / 45 + 2)
	end

	function self.resetLocalState()
		if defineFastFlag then
			self:setState({ isGenericSelection = false })
		end

		self:setState({
			shouldDisplayFeedbackImage = false,
			feedbackImageUri = "",
			feedbackTranslatedImageUri = "",
			correctTranslationText = "",
			additionalCommentsText = "",
			feedbackText = "",
			feedbackOriginalText = "",
			feedbackIdentifier = "",
		})

		self.props.setFeedbackReason(0)
		ExperienceStateCaptureService:ResetHighlight()
	end

	function self.setInstanceRelatedReportDialogState(instance)
		if instance:IsA("TextBox") then
			self:setState({
				feedbackText = if instance.PlaceholderText == "" then instance.Text else instance.PlaceholderText,
				feedbackOriginalText = instance.LocalizationMatchedSourceText,
				feedbackIdentifier = instance.LocalizationMatchIdentifier,
			})

			if defineFastFlag then
				self:setState({ isGenericSelection = false })
			end
		elseif instance:IsA("TextLabel") or instance:IsA("TextButton") then
			self:setState({
				feedbackText = instance.Text,
				feedbackOriginalText = instance.LocalizationMatchedSourceText,
				feedbackIdentifier = instance.LocalizationMatchIdentifier,
			})

			if defineFastFlag then
				self:setState({ isGenericSelection = false })
			end
		elseif instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
			self:setState({
				shouldDisplayFeedbackImage = true,
				feedbackImageUri = instance.Image,
				feedbackTranslatedImageUri = if GetFFlagEnableSendImageFeedbackToBackend()
					then getContentAssetUri(instance.LocalizedImageContent) -- inferred equivalent call
					else "",
			})
		elseif instance:IsA("Decal") then
			self:setState({
				shouldDisplayFeedbackImage = true,
				feedbackImageUri = instance.Texture,
				feedbackTranslatedImageUri = if GetFFlagEnableSendImageFeedbackToBackend()
					then getContentAssetUri(instance.LocalizedTextureContent) -- inferred equivalent call
					else "",
			})
		elseif instance:IsA("MeshPart") then
			if instance.TextureContent.SourceType == Enum.ContentSourceType.Uri then
				self:setState({
					shouldDisplayFeedbackImage = true,
					feedbackImageUri = instance.TextureID,
				})
			elseif instance.MeshContent.SourceType == Enum.ContentSourceType.Uri then
				self:setState({
					shouldDisplayFeedbackImage = true,
					feedbackImageUri = instance.MeshId,
				})
			else
				local surfaceAppearance = instance:FindFirstChildOfClass("SurfaceAppearance")
				if surfaceAppearance and surfaceAppearance.ColorMap then
					self:setState({
						shouldDisplayFeedbackImage = true,
						feedbackImageUri = surfaceAppearance.ColorMap,
					})
				end
			end
		elseif defineFastFlag then
			self:setState({
				feedbackText = instance.ClassName,
				feedbackOriginalText = instance.ClassName,
				feedbackIdentifier = "",
				isGenericSelection = true,
			})
		end
	end

	ExperienceStateCaptureService.ItemSelectedInCaptureMode:Connect(function(instanceRelatedReportDialogState)
		self.resetLocalState()
		self.setInstanceRelatedReportDialogState(instanceRelatedReportDialogState)
		self.props.setFeedbackFlowState(Constants.State.CurrentlyLeavingFeedback)
	end)

	function self.onCorrectTranslationTextChanged(correctTranslationText)
		self:setState({ correctTranslationText = correctTranslationText })
	end

	function self.onAdditionalCommentsTextChanged(additionalCommentsText)
		self:setState({ additionalCommentsText = additionalCommentsText })
	end

	function self.onSubmitFeedback()
		self:setState({
			numFeedbackSubmissionAttempts = self.state.numFeedbackSubmissionAttempts + 1,
		})

		local v = Constants.ContentType.Text
		local v2 = self.state.feedbackOriginalText
		local v3 = self.state.feedbackText
		local identifier = self.state.feedbackIdentifier

		if GetFFlagEnableSendImageFeedbackToBackend() and self.state.shouldDisplayFeedbackImage then
			local imageFeedbackFields = buildImageFeedbackFields(
				game.GameId,
				self.state.feedbackImageUri,
				self.state.feedbackTranslatedImageUri
			)

			if not imageFeedbackFields then
				self.props.setFeedbackFlowState(Constants.State.Default)
				self.resetLocalState()
				return
			end

			v2 = imageFeedbackFields.source
			v = Constants.ContentType.Image
			identifier = imageFeedbackFields.identifier
			v3 = imageFeedbackFields.translation
		end

		self.props.sendFeedback(
			v,
			v2,
			v3,
			identifier,
			self.state.correctTranslationText,
			self.state.additionalCommentsText,
			self.props.feedbackReason,
			self.state.numFeedbackSubmissionAttempts
		)

		self.props.setFeedbackFlowState(Constants.State.Default)
		self.resetLocalState()
	end

	function self.onCancel()
		self.props.setFeedbackFlowState(Constants.State.Default)
		self.resetLocalState()
	end

	if FFlagTopBarSignalizeScreenSize then
		local getViewportSize = Display.GetDisplayStore(false).getViewportSize

		self.disposeScreenSize = Signals.createEffect(function(p)
			self:setState({ screenSize = getViewportSize(p) })
		end)
	end
end

function FeedbackReportDialog:renderContents(props)
	return withStyle(function(p)
		local theme = p.Theme
		local font = p.Font

		local flag = not self.state.shouldDisplayFeedbackImage
			and not self.state.isGenericSelection
			and self.state.feedbackOriginalText ~= nil
			and self.state.feedbackOriginalText ~= ""

		local radioButtons = {
			props.untranslated,
			props.accuracyIssue,
			props.spellingOrGrammarIssue,
			props.inappropriateOrDerogatory,
		}

		if GetFFlagEnableSendImageFeedbackToBackend() and self.state.shouldDisplayFeedbackImage then
			table.insert(radioButtons, props.imageQuality)
		end

		local v

		if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements() then
			local nextOrder = ReactUtils.createNextOrder()
			v = {
				SelectedTextHeader = nextOrder(),
				SelectedTextLabel = nextOrder(),
				OriginalTextHeader = nextOrder(),
				OriginalTextLabel = nextOrder(),
				CorrectTranslationHeader = nextOrder(),
				CorrectTranslationTextEntryField = nextOrder(),
				TranslationProblemsHeader = nextOrder(),
				TranslationProblemsListFrame = nextOrder(),
				AdditionalCommentsHeader = nextOrder(),
				AdditionalCommentsTextEntryField = nextOrder(),
			}
		else
			v = {
				SelectedTextHeader = 1,
				SelectedTextLabel = 2,
				TranslationProblemsHeader = 3,
				TranslationProblemsListFrame = 4,
				CorrectTranslationHeader = 5,
				CorrectTranslationTextEntryField = 6,
				AdditionalCommentsHeader = 7,
				AdditionalCommentsTextEntryField = 8,
			}
		end
		return Roact.createFragment({
			Layout = Roact.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			}),
			SelectedTextHeader = Roact.createElement(StyledTextLabel, {
				text = if self.state.shouldDisplayFeedbackImage
					then props.imageSelectionHeader
					else props.textSelectionHeader,
				size = UDim2.new(1, 0, 0, 72),
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Center,
				fontStyle = font.Header2,
				colorStyle = theme.TextEmphasis,
				richText = true,
				layoutOrder = v.SelectedTextHeader,
				fluidSizing = true,
				automaticSize = Enum.AutomaticSize.X,
			}),
			SelectedTextLabel = if self.state.shouldDisplayFeedbackImage
				then Roact.createElement("ImageLabel", {
					LayoutOrder = v.SelectedTextLabel,
					Size = UDim2.new(1, 0, 0, 72),
					Image = if self.state.feedbackTranslatedImageUri ~= nil and self.state.feedbackTranslatedImageUri ~= ""
						then self.state.feedbackTranslatedImageUri
						else self.state.feedbackImageUri,
					ScaleType = Enum.ScaleType.Fit,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				})
				else Roact.createElement(ThemedTextLabel, {
					LayoutOrder = v.SelectedTextLabel,
					fontKey = "Body",
					themeKey = "TextDefault",
					Size = UDim2.new(
						1,
						0,
						0,
						self.calculateFieldHeight(string.len(self.state.feedbackText), 14, false)
					),
					Text = if defineFastFlag
						then (if self.state.isGenericSelection then props.genericSelectionWrapper else self.state.feedbackText) or ""
						else self.state.feedbackText or "",
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
			OriginalTextHeader = if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements() and flag
				then Roact.createElement(StyledTextLabel, {
					text = props.originalTextHeader,
					size = UDim2.new(1, 0, 0, 72),
					textTruncate = Enum.TextTruncate.AtEnd,
					textXAlignment = Enum.TextXAlignment.Left,
					textYAlignment = Enum.TextYAlignment.Center,
					fontStyle = font.Header2,
					colorStyle = theme.TextEmphasis,
					richText = true,
					layoutOrder = v.OriginalTextHeader,
					fluidSizing = true,
					automaticSize = Enum.AutomaticSize.X,
				})
				else nil,

			OriginalTextLabel = if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements() and flag
				then Roact.createElement(ThemedTextLabel, {
					LayoutOrder = v.OriginalTextLabel,
					fontKey = "Body",
					themeKey = "TextDefault",
					Size = UDim2.new(
						1,
						0,
						0,
						self.calculateFieldHeight(string.len(self.state.feedbackOriginalText), 14, false)
					),
					Text = self.state.feedbackOriginalText or "",
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				else nil,

			CorrectTranslationHeader = Roact.createElement(StyledTextLabel, {
				text = props.correctTranslationHeader,
				size = UDim2.new(1, 0, 0, 72),
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Center,
				fontStyle = font.Header2,
				colorStyle = theme.TextEmphasis,
				richText = true,
				layoutOrder = v.CorrectTranslationHeader,
				fluidSizing = true,
				automaticSize = Enum.AutomaticSize.X,
			}),
			CorrectTranslationTextEntryField = Roact.createElement(TextEntryField, {
				LayoutOrder = v.CorrectTranslationTextEntryField,
				enabled = true,
				text = self.state.correctTranslationText,
				textChanged = self.onCorrectTranslationTextChanged,
				maxTextLength = math.max(string.len(self.state.correctTranslationText), 180),
				autoFocusOnEnabled = false,
				PlaceholderText = props.correctTranslationPlaceholder,
				Size = UDim2.new(
					1,
					0,
					0,
					self.calculateFieldHeight(string.len(self.state.correctTranslationText), 14, true)
				),
			}),
			TranslationProblemsHeader = Roact.createElement(StyledTextLabel, {
				text = props.problemDropdownSelectionHeader,
				size = UDim2.new(1, 0, 0, 72),
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Center,
				fontStyle = font.Header2,
				colorStyle = theme.TextEmphasis,
				richText = true,
				layoutOrder = v.TranslationProblemsHeader,
				fluidSizing = true,
				automaticSize = Enum.AutomaticSize.X,
			}),
			TranslationProblemsListFrame = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, #radioButtons * 40),
				BackgroundTransparency = 1,
				LayoutOrder = v.TranslationProblemsListFrame,
			}, {
				RadioButtonList = Roact.createElement(RadioButtonList, {
					radioButtons = radioButtons,
					onActivated = function(feedbackReason)
						self.props.setFeedbackReason(feedbackReason)
					end,
					currentValue = self.props.feedbackReason,
					elementSize = UDim2.new(1, 0, 0, 40),
				}),
			}),
			AdditionalCommentsHeader = Roact.createElement(StyledTextLabel, {
				text = props.additionalCommentsHeader,
				size = UDim2.new(1, 0, 0, 72),
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Center,
				fontStyle = font.Header2,
				colorStyle = theme.TextEmphasis,
				richText = true,
				layoutOrder = v.AdditionalCommentsHeader,
				fluidSizing = true,

				automaticSize = Enum.AutomaticSize.X,
			}),
			AdditionalCommentsTextEntryField = Roact.createElement(TextEntryField, {
				LayoutOrder = v.AdditionalCommentsTextEntryField,
				enabled = true,
				text = self.state.additionalCommentsText,
				textChanged = self.onAdditionalCommentsTextChanged,
				maxTextLength = 180,
				autoFocusOnEnabled = false,
				PlaceholderText = props.additionalCommentsPlaceholder,
				Size = UDim2.new(1, 0, 0, 90),
			}),
		})
	end)
end

function FeedbackReportDialog:render()
	local state = {
		mainHeader = "CoreScripts.Feedback.FeedbackReportDialog.MainHeader",
		cancel = "CoreScripts.Feedback.FeedbackReportDialog.Cancel",
		submitFeedback = "CoreScripts.Feedback.FeedbackReportDialog.SubmitFeedback",
		untranslated = "CoreScripts.Feedback.FeedbackReportDialog.ProblemOption.Untranslated",
		accuracyIssue = "CoreScripts.Feedback.FeedbackReportDialog.ProblemOption.AccuracyIssue",
		spellingOrGrammarIssue = "CoreScripts.Feedback.FeedbackReportDialog.ProblemOption.SpellingOrGrammarIssue",
		inappropriateOrDerogatory = "CoreScripts.Feedback.FeedbackReportDialog.ProblemOption.InappropriateOrDerogatory",
		imageQuality = "CoreScripts.Feedback.FeedbackReportDialog.ProblemOption.ImageQuality",
		textSelectionHeader = "CoreScripts.Feedback.FeedbackReportDialog.TextSelectionHeader",
		correctTranslationHeader = "CoreScripts.Feedback.FeedbackReportDialog.CorrectTranslationHeader",
		correctTranslationPlaceholder = "CoreScripts.Feedback.FeedbackReportDialog.CorrectTranslationPlaceholder",
		additionalCommentsHeader = "CoreScripts.Feedback.FeedbackReportDialog.AdditionalCommentsHeader",
		additionalCommentsPlaceholder = "CoreScripts.Feedback.FeedbackReportDialog.AdditionalCommentsPlaceholder",
		problemDropdownSelectionHeader = "CoreScripts.Feedback.FeedbackReportDialog.ProblemDropdownSelectionHeader",
		genericSelectionWrapper = {
			"CoreScripts.Feedback.FeedbackReportDialog.CorrectTranslationObjectPlaceholder",
			ObjectType = self.state.feedbackText,
		},
		imageSelectionHeader = "CoreScripts.Feedback.FeedbackReportDialog.ImageSelectionHeader",
	}

	if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements() then
		state.originalTextHeader = {
			"CoreScripts.Feedback.FeedbackReportDialog.OriginalTextHeader",
			SourceLanguage = self.props.sourceLanguageName,
		}
	end

	return withLocalization(state)(function(props)
		return Roact.createElement(ModalDialog, {
			visible = self.props.feedbackFlowState == Constants.State.CurrentlyLeavingFeedback,
			screenSize = if FFlagTopBarSignalizeScreenSize then self.state.screenSize else self.props.screenSize,
			titleText = props.mainHeader,
			showCloseButton = true,
			contents = Roact.createElement(
				VerticalScrollView,
				{
					useAutomaticCanvasSize = false,

					canvasSizeY = if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements()
						then UDim.new(
							0,
							600
								+ self.calculateFieldHeight(string.len(self.state.feedbackText), 14, false) * 2
								+ 72
								+ self.calculateFieldHeight(string.len(self.state.feedbackOriginalText), 14, false)
								+ (
									GetFFlagEnableSendImageFeedbackToBackend()
									and self.state.shouldDisplayFeedbackImage
									and 40
									or 0
								)
						)
						else UDim.new(
							0,
							600
								+ self.calculateFieldHeight(string.len(self.state.feedbackText), 14, false) * 2
								+ (
									GetFFlagEnableSendImageFeedbackToBackend()
									and self.state.shouldDisplayFeedbackImage
									and 40
									or 0
								)
						),
				},
				Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 24),
						PaddingRight = UDim.new(0, 24),
					}),

					Contents = self:renderContents(props),
				})
			),
			actionButtons = Roact.createElement(ButtonStack, {
				buttonHeight = 36,
				buttons = {
					{
						buttonType = ButtonType.Secondary,
						props = {
							onActivated = self.onCancel,
							text = props.cancel,
						},
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							isDisabled = if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements()
								then self.state.correctTranslationText:match("%S") == nil
								else false,

							onActivated = self.onSubmitFeedback,
							text = props.submitFeedback,
						},
					},
				},
			}),
			onDismiss = self.onCancel,
			onBackButtonActivated = if self.props.canNavigateBack then self.navigateBack else nil,
		})
	end)
end

function FeedbackReportDialog:didMount()
	if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements() and self.props.sourceLanguageName == "" then
		self.props.getSourceLanguageName()
	end
end

function FeedbackReportDialog:willUnmount()
	if FFlagTopBarSignalizeScreenSize then
		self.disposeScreenSize()
	end
end

return RoactRodux.connect(function(data)
	return {
		screenSize = if FFlagTopBarSignalizeScreenSize then nil else data.displayOptions.screenSize,
		feedbackFlowState = data.feedbackFlowState.feedbackFlowState,
		feedbackReason = data.feedbackFlowState.feedbackReason,
		sourceLanguageName =
			if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements() then data.common.sourceLanguageName else nil,
	}
end, function(callback)
	return {
		sendFeedback = function(
			p,
			p2,
			p3,
			identifier,
			correctTranslationText,
			additionalCommentsText,
			feedbackReason,
			numFeedbackSubmissionAttempts
		)
			callback(
				SendFeedbackThunk(
					p,
					p2,
					p3,
					identifier,
					correctTranslationText,
					additionalCommentsText,
					feedbackReason,
					numFeedbackSubmissionAttempts
				)
			)
		end,
		setFeedbackFlowState = function(feedbackFlowState)
			callback(function(object)
				object:dispatch(SetFeedbackFlowState(feedbackFlowState))
			end)
		end,
		setFeedbackReason = function(feedbackReason)
			callback(function(object)
				object:dispatch(SetFeedbackReason(feedbackReason))
			end)
		end,
		getSourceLanguageName = function()
			if GetFFlagEnableFeedbackShowSourceTextAndOtherUXImprovements() then
				callback(GetSourceLanguageThunk())
			end
		end,
	}
end)(FeedbackReportDialog)