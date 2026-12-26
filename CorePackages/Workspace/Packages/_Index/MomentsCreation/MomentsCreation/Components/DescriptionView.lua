local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsComments = require(parent.SharedFlags).FFlagMomentsComments

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputPlacement = Foundation.Enums.InputPlacement
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local Toggle = Foundation.Toggle
local View = Foundation.View

local useCallback = React.useCallback
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useSignalState = SignalsReact.useSignalState
local useTokens = Foundation.Hooks.useTokens

local GetCreationFlowStore = require(MomentsCreation.Stores.GetCreationFlowStore)
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local GeneratedTextFeedbackContainer = require(MomentsCreation.Components.GeneratedTextFeedback.GeneratedTextFeedbackContainer)

local Constants = require(MomentsCreation.Constants)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local EventNames = MomentsCommon.Analytics.EventNames
local SessionManager = MomentsCommon.Analytics.SessionManager
local FunnelEventNames = MomentsCommon.Analytics.FunnelEventNames
local FFlagMomentTextGenerationFilteredSignal = MomentsCommon.Flags.FFlagMomentTextGenerationFilteredSignal
local GetFFlagMomentsUseUploadPostAsync = MomentsCommon.Flags.GetFFlagMomentsUseUploadPostAsync
local FFlagMomentsRenderCreatePostStatus = SharedFlags.FFlagMomentsRenderCreatePostStatus
local FFlagMomentsCommentsCreatorControl = require(MomentsCreation.Flags.FFlagMomentsCommentsCreatorControl)

local function AllowCommentsToggle(props)
	local creationFlowStrings = useCreationFlowStrings()
	local creationFlowStore = GetCreationFlowStore(false)
	local isChecked = useSignalState(creationFlowStore.getCommentsEnabled)

	local onActivated = useCallback(function(commentsEnabled: boolean)
		creationFlowStore.updateCommentsEnabled(commentsEnabled)
		if FFlagMomentsComments then
			local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
			fireAnalyticsEvent(
				EventNames.MomentCommentsSettingToggled,
				Cryo.Dictionary.join(makeCreationEventFields.makeCreationBaseFields(sessionId), {
					commentsEnabled = tostring(commentsEnabled),
				})
			)
		end
	end, { creationFlowStore.updateCommentsEnabled })

	return React.createElement(Toggle, {
		isChecked = isChecked,
		label = creationFlowStrings.PublishingAllowComments,
		LayoutOrder = props.layoutOrder,
		onActivated = onActivated,
		placement = InputPlacement.End,
		size = InputSize.Medium,
		testId = "moments-allow-comments-toggle",
	})
end

local function DescriptionView(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlowStrings = useCreationFlowStrings()
	local creationFlowStore = GetCreationFlowStore(false)
	local ref = React.useRef(nil)

	local publishingCtaSecondary = creationFlowStrings.PublishingCtaSecondary

	local text = useSignalState(creationFlowStore.getDescription)

	React.useEffect(function()
		local current = ref.current
		if current ~= nil then
			current.Text = text
		end
	end, { text })

	local fFlagMomentsUseUploadPostAsync = FFlagMomentsCommentsCreatorControl and GetFFlagMomentsUseUploadPostAsync()

	local callback = useCallback(function()
		local current = ref.current
		creationFlowStore.updateDescription(if current ~= nil then current.Text else "")

		local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
		fireAnalyticsEvent(
			EventNames.EditingFlowDescriptionEdited,
			Cryo.Dictionary.join(
				makeCreationEventFields.makeToolFieldFromKind("description"),
				makeCreationEventFields.makeCreationBaseFields(sessionId)
			)
		)
	end, { creationFlowStore.updateDescription })

	local callback2 = useCallback(function(guiObject)
		local text = guiObject.Text:gsub("[\r\n]+", " ")
		local result = utf8.len(text)
		if result ~= nil and result >= 140 then
			local result2 = utf8.offset(text, 141)
			text = string.sub(text, 1, result2 - 1)
		end
		if text ~= guiObject.Text then
			guiObject.Text = text
		end
	end, {})

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "align-x-center size-full-0 auto-y",
		padding = {
			top = UDim.new(0, tokens.Padding.Large),
			bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Large)),
			left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		},
	}, {
		SizeConstraint = React.createElement(View, {
			sizeConstraint = { MaxSize = Constants.BottomBarSizeConstraint },
			tag = "col align-x-center gap-large size-full-0 auto-y",
		}, {
			TextBoxContainer = React.createElement(
				View,
				{ tag = "size-full-2100 padding-medium radius-medium bg-surface-100" },
				{
					TextBox = React.createElement("TextBox", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						ClearTextOnFocus = false,
						ClipsDescendants = true,
						Font = Enum.Font.BuilderSans,
						MaxVisibleGraphemes = 140,
						MultiLine = false,
						PlaceholderColor3 = tokens.Color.Content.Muted.Color3,
						PlaceholderText = creationFlowStrings.PublishingDescription,
						ref = ref,
						ShowNativeInput = true,
						TextColor3 = tokens.Color.ActionStandard.Foreground.Color3,
						TextSize = tokens.FontSize.FontSize_400,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						[React.Change.Text] = callback2,
						[React.Event.FocusLost] = callback,
					}),
				}
			),

			AllowComments = if fFlagMomentsUseUploadPostAsync
				then React.createElement(AllowCommentsToggle, { layoutOrder = 1 })
				else nil,
			GeneratedTextFeedback = if FFlagMomentTextGenerationFilteredSignal
				then React.createElement(GeneratedTextFeedbackContainer, {
					layoutOrder = if fFlagMomentsUseUploadPostAsync then 2 else 1,
				})
				else nil,

			CTAs = React.createElement(View, {
				LayoutOrder = if fFlagMomentsUseUploadPostAsync then 3 else 2,
				tag = "row align-x-center align-y-bottom gap-small position-bottom-center anchor-bottom-center size-full-0 auto-y",
			}, {
				PostButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fill,
					isDisabled = if FFlagMomentsRenderCreatePostStatus then props.isPublishing else nil,
					isLoading = if FFlagMomentsRenderCreatePostStatus then props.isPublishing else nil,
					LayoutOrder = 1,
					onActivated = props.onPublish,
					size = InputSize.Medium,
					text = creationFlowStrings.PublishingCtaPrimary,
					testId = "moments-publish-button",
					variant = ButtonVariant.Emphasis,
					width = UDim.new(0.5, 0),
				}),

				ReturnToEditingButton = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fill,
					LayoutOrder = 2,
					text = publishingCtaSecondary,
					variant = ButtonVariant.Standard,
					width = UDim.new(0.5, 0),
					onActivated = props.onReturnToEditing,
					size = InputSize.Medium,
				}),
			}),

			Disclaimer = React.createElement(Text, {
				LayoutOrder = if fFlagMomentsUseUploadPostAsync then 4 else 3,
				tag = "auto-xy text-body-small text-align-x-center text-align-y-top content-neutral",
				Text = creationFlowStrings.CreationTooltip,
			}),
		}),
	})
end

return DescriptionView