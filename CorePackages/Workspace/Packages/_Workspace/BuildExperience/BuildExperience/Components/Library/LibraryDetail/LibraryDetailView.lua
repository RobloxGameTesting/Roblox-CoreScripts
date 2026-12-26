local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ChatActions = require(BuildExperience.Components.Chat.ChatActions)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)
local AnswerFormContainer = require(BuildExperience.Components.AnswerForm.AnswerFormContainer)
local ChatComposer = require(BuildExperience.Components.Chat.ChatComposer)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local LibraryTypes = require(BuildExperience.Components.Library.LibraryTypes)
local ModelViewport = require(BuildExperience.Components.Library.ModelViewport)
local LibraryAudioPlayerContainer = require(BuildExperience.Components.Library.LibraryAudioPlayer.LibraryAudioPlayerContainer)
local useHardwareInsets = require(BuildExperience.Components.ChatSheet.useHardwareInsets)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local FFlagBuildLibraryAttachPhotosAndFiles = require(BuildExperience.Flags.FFlagBuildLibraryAttachPhotosAndFiles)

local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local View = Foundation.View

local Radius = Foundation.Enums.Radius

local function isRemovableOnDetail(p): boolean
	return not LibraryTypes.isResourceUri(chatTypes.getResourceAttachmentUri(p))
end

local function LibraryDetailView(props)
	local bottom = useHardwareInsets().bottom
	local scaledValue = Foundation.Hooks.useScaledValue(400)
	local state, setState = React.useBinding(0)
	local isCompact, setIsCompact = React.useState(false)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setIsCompact(guiObject.AbsoluteSize.Y < 400)
	end, {})
	local ref = React.useRef(nil)
	local clone = if props.chatActions ~= nil then table.clone(props.chatActions) else nil
	if clone ~= nil then
		clone.textBoxRef = ref
		clone.allowsTypingWhileResponding = true

		if FFlagBuildExperienceLibrary then
			if FFlagBuildLibraryAttachPhotosAndFiles then
				clone.isResourceAttachmentRemovable = isRemovableOnDetail
			else
				clone.onRemoveResourceAttachment = nil
			end
		end
		local onSend = clone.onSend
		function clone.onSend()
			local result = onSend()

			local promptQueue = clone.promptQueue
			local wasLastSendQueued = FFlagBuildExperiencePromptQueue
				and promptQueue ~= nil
				and promptQueue.wasLastSendQueued ~= nil
				and promptQueue.wasLastSendQueued()
			if result and not wasLastSendQueued and ref.current ~= nil then
				ref.current.releaseFocus()
			end
			return result
		end
	end
	local hasAnswerForm = props.isActive ~= false and clone ~= nil and clone.answerForm ~= nil
	local liveModel = props.liveModel
	local name = if liveModel ~= nil then liveModel.displayName else props.modelName or ""

	local body
	if props.status == "Ready" and liveModel ~= nil then
		body = React.createElement(
			View,
			{ tag = "col size-full clip", testId = "Library.Preview.ModelRegion" },
			{
				Viewport = React.createElement(
					View,
					{ LayoutOrder = 1, tag = "fill size-full-0 clip", testId = "Library.Preview.ViewportRegion" },
					{
						Model = React.createElement(ModelViewport, {
							model = liveModel.model,
							size = UDim2.fromScale(1, 1),
							backgroundTransparency = 1,
							cameraDistanceScale = 1.25,
							isInteractive = props.isActive ~= false,
							testId = "Library.Preview.Model",
							unavailableText = props.unavailableText,
						}),
					}
				),
			}
		)
	elseif props.status == "Ready" and props.image ~= nil then
		body = if props.imageLoadFailed
			then React.createElement(Text, {
				Text = props.unavailableText,
				tag = "size-full-0 auto-y padding-large text-body-medium text-align-x-center content-default",
			})
			else React.createElement(Image, {
				Image = props.image,
				onLoaded = props.onImageLoaded,
				ScaleType = Enum.ScaleType.Fit,
				tag = "size-full",
				testId = "Library.Preview.Image",
			})
	elseif props.status == "Ready" and props.soundId ~= nil then
		body = React.createElement(
			ScrollView,
			{
				tag = "size-full clip",
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromOffset(0, 0),
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				testId = "Library.Preview.Sound",
			},
			{
				Content = React.createElement(
					View,
					{ tag = "col align-x-center align-y-center size-full auto-y padding-x-large padding-y-medium" },
					{
						[props.soundId] = React.createElement(LibraryAudioPlayerContainer, {
							soundId = props.soundId,
							unavailableText = props.unavailableText,
							soundLabel = props.soundLabel,
							title = name,
							isActive = props.isActive,
							isCompact = isCompact,
						}),
					}
				),
			}
		)
	elseif props.status == "Failed" then
		body = React.createElement(Text, {
			Text = props.unavailableText,
			tag = "size-full-0 auto-y padding-large text-body-medium text-align-x-center content-default",
		})
	else
		body = React.createElement(
			View,
			{
				tag = "col align-x-center gap-large size-full-0 auto-y padding-y-xlarge",
				testId = "Library.Preview.Skeleton",
			},
			{
				Preview = React.createElement(Skeleton, {
					Size = UDim2.fromOffset(320, 320),
					radius = Radius.Medium,
				}),
			}
		)
	end

	local element = React.createElement(View, {
		onAbsolutePositionChanged = props.onPageMetricsChanged,
		onAbsoluteSizeChanged = props.onPageMetricsChanged,
		padding = { bottom = UDim.new(0, math.max(props.keyboardOverlap or 0, bottom)) },
		tag = "col size-full",
		testId = "Library.Preview",
	}, {
		Content = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "fill size-full-0" },
			{ Body = body }
		),
		Description = if props.description ~= nil and props.status == "Ready"
			then React.createElement(
				View,
				{
					LayoutOrder = 2,
					tag = "col size-full-0 auto-y padding-x-xlarge padding-bottom-xlarge padding-top-medium",
				},
				{
					Text = React.createElement(Text, {
						Text = props.description,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-muted",
						testId = "Library.Preview.Description",
					}),
				}
			)
			else nil,

		AnswerForm = if hasAnswerForm
			then React.createElement(
				ScrollView,
				{
					LayoutOrder = 3,
					Size = state:map(function(value: number)
						return UDim2.new(1, 0, 0, math.min(value, scaledValue))
					end),
					onAbsoluteCanvasSizeChanged = function(scrollingFrame)
						setState(scrollingFrame.AbsoluteCanvasSize.Y)
					end,
					tag = "shrink size-full-0 padding-x-medium",
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.new(),
						ScrollingDirection = Enum.ScrollingDirection.Y,
					},
					testId = "Library.Preview.AnswerFormScroll",
				},
				React.createElement(AnswerFormContainer, {
					state = clone.answerForm,
					actions = clone.localToolActions,
					onSubmitText = clone.onSubmitAnswerText,
					onStop = clone.onStop,
					errorText = clone.composerErrorText,
					isReadOnly = clone.isReadOnly,
				})
			)
			else nil,

		Composer = if clone ~= nil and props.isActive ~= false and not hasAnswerForm
			then React.createElement(
				View,
				{
					LayoutOrder = 3,
					tag = "col size-full-0 auto-y padding-x-medium padding-bottom-medium",
					testId = "Library.Preview.Composer",
				},
				{
					Actions = React.createElement(ChatActions, clone),
				}
			)
			else nil,
	})

	return element
end

return LibraryDetailView