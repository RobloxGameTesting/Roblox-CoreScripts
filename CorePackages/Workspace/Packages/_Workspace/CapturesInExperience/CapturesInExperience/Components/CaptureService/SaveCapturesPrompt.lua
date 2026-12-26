local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert

local CapturePromptItem = require(Package.Components.CaptureService.CapturePromptItem)

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local useLocalization = Localization.Hooks.useLocalization
local usePinInputStateWhileOpen = require(Package.Hooks.usePinInputStateWhileOpen)
local useScreenSize = RobloxAppHooks.useScreenSize

local EventNames = require(Package.Analytics.EventNames)
local SaveCapturesPromptFinished = require(Package.Thunks.SaveCapturesPromptFinished)
local Types = require(Package.Types)

local FFlagCapturePermissionsPromptFreeMouse = require(Package.Flags.FFlagCapturePermissionsPromptFreeMouse)

local function fn(content): boolean -- 2 equivalent calls inferred from this helper
	return typeof(content) == "Content" and content.Object ~= nil and content.Object:IsA("VideoCapture")
end

local function fn2(contents): boolean -- 2 equivalent calls inferred from this helper
	for _, content in contents do
		if fn(content) then -- inferred equivalent call
			return true
		end
	end
	return false
end

local function SaveCapturesPrompt(props)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local screenSize = useScreenSize()

	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(Vector2.new(0, 0))
	local state3, setState3 = React.useState(1)
	local state4, setState4 = React.useState({})

	local contents = props.promptData.contents
	local v = props.enableInputDelayed == nil or props.enableInputDelayed
	local result = fn2(contents) -- inferred equivalent call
	local localization = useLocalization({
		bodyText = "Feature.Captures.Body.SaveCapturesPrompt",
		no = "Feature.Captures.Action.NoThanks",
		title = "Feature.Captures.Title.SaveCapturesPrompt",
		yes = "Feature.Captures.Action.Save",
	})

	usePinInputStateWhileOpen(FFlagCapturePermissionsPromptFreeMouse)

	React.useEffect(function()
		analytics.fireEvent(EventNames.SaveCapturesPromptViewed)
	end, {})

	React.useEffect(function()
		if result then
			analytics.fireEvent(EventNames.SaveCapturesPromptVideoPrompted)
		end
	end, { result })

	useEffectOnce(function()
		local set = {}
		for k, _ in contents do
			set[k] = true
		end
		setState4(set)
	end, { contents })

	local updateSelected = React.useCallback(function(flag: boolean)
		setState4(function(p)
			local clone = table.clone(p)
			clone[state3] = flag
			return clone
		end)
	end, { state3 })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, { setState })

	local onAbsoluteSizeChanged2 = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize)
	end, { setState2 })

	local onActivated = React.useCallback(function()
		local savedCaptures = 0
		local totalCaptures = 0
		local flag = false

		local statesByContent = {}
		for k, state in state4 do
			statesByContent[contents[k]] = state
			if state then
				savedCaptures += 1

				if fn(contents[k]) then -- inferred equivalent call
					flag = true
				end
			end
			totalCaptures += 1
		end

		if flag then
			analytics.fireEvent(EventNames.SaveCapturesPromptVideoAccepted)
		end

		analytics.fireEvent(EventNames.SaveCapturesPromptAccepted, {
			savedCaptures = savedCaptures,
			totalCaptures = totalCaptures,
		})
		dispatch(SaveCapturesPromptFinished(props.promptId, statesByContent))
	end, { props.promptData, props.promptId, state4 })

	local onActivated2 = React.useCallback(function()
		if fn2(props.promptData.contents) then -- inferred equivalent call
			analytics.fireEvent(EventNames.SaveCapturesPromptVideoRejected)
		end

		analytics.fireEvent(EventNames.SaveCapturesPromptRejected)
		local byContent = {}
		for _, content in props.promptData.contents do
			byContent[content] = false
		end
		dispatch(SaveCapturesPromptFinished(props.promptId, byContent))
	end, { props.promptData, props.promptId })

	local onActivated3 = React.useCallback(function()
		setState3(math.max(1, state3 - 1))
	end, { state3 })

	local onActivated4 = React.useCallback(function()
		setState3(math.min(#contents, state3 + 1))
	end, { contents, state3 })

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
						text = localization.yes,
					},
					isDefaultChild = false,
				},
			},
		}
	end, { localization, onActivated, onActivated2 })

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
					content = contents[state3],
					isSelected = state4[state3],
					showCheckbox = #contents > 1,
					updateSelected = updateSelected,
				}),

				Overlay = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "padding-small size-full", ZIndex = 2 },
					{
						CountView = React.createElement(View, {
							tag = "bg-over-media-0 anchor-top-left auto-xy clip padding-x-small padding-y-xsmall position-top-left radius-circle",
							Visible = #contents > 1,
						}, {
							Count = React.createElement(Text, {
								tag = "auto-xy content-emphasis text-body-small",
								Text = `{state3}/{#contents}`,
							}),
						}),

						PrevCaptureButton = if state3 > 1
							then React.createElement(View, {
								tag = "bg-over-media-0 anchor-center-left auto-xy clip position-center-left radius-circle",
								onActivated = onActivated3,
							}, {
								CycleLeftIcon = React.createElement(Icon, { name = "icons/actions/cycleLeft" }),
							})
							else nil,

						NextCaptureButton = if state3 < #contents
							then React.createElement(View, {
								tag = "bg-over-media-0 anchor-center-right auto-xy clip position-center-right radius-circle",
								onActivated = onActivated4,
							}, {}, {
								CycleRightIcon = React.createElement(Icon, {
									name = "icons/actions/cycleRight",
								}),
							})
							else nil,
					}
				),
			})
		end,
		{
			state,
			contents,
			state2,
			state3,
			onAbsoluteSizeChanged2,
			onActivated4,
			onActivated3,
			screenSize,
			state4,
			updateSelected,
		}
	)

	return React.createElement(InteractiveAlert, {
		bodyText = localization.bodyText,
		buttonStackInfo = buttonStackInfo,
		isMiddleContentFocusable = false,
		middleContent = middleContent,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = screenSize,
		title = localization.title,
	})
end

return SaveCapturesPrompt