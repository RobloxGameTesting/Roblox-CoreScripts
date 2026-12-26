local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)

local View = Foundation.View

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local usePinInputStateWhileOpen = require(Package.Hooks.usePinInputStateWhileOpen)
local useScreenSize = RobloxAppHooks.useScreenSize

local CapturePromptItem = require(Package.Components.CaptureService.CapturePromptItem)
local EventNames = require(Package.Analytics.EventNames)
local ShareCapturePromptFinished = require(Package.Thunks.ShareCapturePromptFinished)
local Types = require(Package.Types)

local FFlagCapturePermissionsPromptFreeMouse = require(Package.Flags.FFlagCapturePermissionsPromptFreeMouse)

local function ShareCapturePrompt(props)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local screenSize = useScreenSize()

	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(Vector2.new(0, 0))
	local state3, setState3 = React.useState(Vector2.new(0, 0))

	local content = props.promptData.content
	local isU13LocalSavePrompt = props.promptData.isU13LocalSavePrompt
	local v = props.enableInputDelayed == nil or props.enableInputDelayed

	local isVideoCapture = typeof(content) == "Content" and content.Object ~= nil and content.Object:IsA("VideoCapture")

	local localization = useLocalization({
		no = "Feature.Captures.Action.NoThanks",
		saveBodyText = "Feature.Captures.Body.SaveCapturesPrompt",
		saveTitle = "Feature.Captures.Title.SaveCapturesPrompt",
		saveYes = "Feature.Captures.Action.Save",
		shareBodyText = "Feature.Captures.Body.ShareCapturePrompt",
		shareTitle = "Feature.Captures.Title.ShareCapturePrompt",
		shareYes = "Feature.Captures.Action.Share",
	})

	local bodyText = if isU13LocalSavePrompt then localization.saveBodyText else localization.shareBodyText
	local title = if isU13LocalSavePrompt then localization.saveTitle else localization.shareTitle
	local yes = if isU13LocalSavePrompt then localization.saveYes else localization.shareYes

	usePinInputStateWhileOpen(FFlagCapturePermissionsPromptFreeMouse)

	React.useEffect(function()
		if not isU13LocalSavePrompt then
			analytics.fireEvent(EventNames.ShareCapturePromptViewed)
			if isVideoCapture then
				analytics.fireEvent(EventNames.ShareCapturePromptVideoPrompted)
			end
		end
	end, { analytics.fireEvent, isU13LocalSavePrompt, isVideoCapture })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, { setState })

	local onAbsoluteSizeChanged2 = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize)
	end, { setState2 })

	local onActivated = React.useCallback(
		function()
			if not isU13LocalSavePrompt then
				analytics.fireEvent(EventNames.ShareCapturePromptAccepted)
				if isVideoCapture then
					analytics.fireEvent(EventNames.ShareCapturePromptVideoAccepted)
				end
			end

			dispatch(ShareCapturePromptFinished(props.promptId, props.promptData, true))
		end,
		{ analytics.fireEvent, dispatch, isU13LocalSavePrompt, isVideoCapture, props.promptData, props.promptId }
	)

	local onActivated2 = React.useCallback(
		function()
			if not isU13LocalSavePrompt then
				analytics.fireEvent(EventNames.ShareCapturePromptRejected)
				if isVideoCapture then
					analytics.fireEvent(EventNames.ShareCapturePromptVideoRejected)
				end
			end

			dispatch(ShareCapturePromptFinished(props.promptId, props.promptData, false))
		end,
		{ analytics.fireEvent, dispatch, isU13LocalSavePrompt, isVideoCapture, props.promptData, props.promptId }
	)

	local callback = React.useCallback(function(p)
		setState3(p.Resolution)
	end, { setState3 })

	local buttonStackInfo = React.useMemo(function()
		return {
			buttons = {
				{
					props = {
						onActivated = onActivated2,
						text = localization.no,
					},
					isDefaultChild = true,
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						delayInputSeconds = 2,
						enableInputDelayed = v,
						isDelayedInput = v,
						onActivated = onActivated,
						text = yes,
					},
					isDefaultChild = false,
				},
			},
		}
	end, { v, localization, onActivated, onActivated2, yes })

	local middleContent = React.useCallback(
		function()
			local dy = state.Y - state2.Y
			local y = screenSize.Y - 80 - dy

			return React.createElement(View, {
				Size = UDim2.new(1, 0, 0, 200),
				sizeConstraint = { MaxSize = Vector2.new(math.huge, y) },
				onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
			}, {
				CapturePromptItem = React.createElement(CapturePromptItem, {
					content = content,
					isSelected = true,
					showCheckbox = false,
					updateSelected = function() end,
				}),
			})
		end,
		{
			state,
			content,
			state2,
			callback,
			state3,
		}
	)

	return React.createElement(InteractiveAlert, {
		bodyText = bodyText,
		buttonStackInfo = buttonStackInfo,
		isMiddleContentFocusable = false,
		middleContent = middleContent,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = screenSize,
		title = title,
	})
end

return ShareCapturePrompt