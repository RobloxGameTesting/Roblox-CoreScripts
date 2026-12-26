local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CoreGuiCommon = require(parent.CoreGuiCommon)
local Display = require(parent.Display)
local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local BuildPillMenuPageHost = require(BuildExperience.Components.BuildPillMenu.BuildPillMenuPageHost)
local InGameBuildShellComposer = require(script.Parent.InGameBuildShellComposer)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local PublishSheetController = require(BuildExperience.Components.PublishSheet.PublishSheetController)
local getCurrentExperienceProject = require(BuildExperience.utils.getCurrentExperienceProject)
local useHardwareInsets = require(script.Parent.useHardwareInsets)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local FFlagBuildPublishSheetReturnOnBack = require(BuildExperience.Flags.FFlagBuildPublishSheetReturnOnBack)
local FFlagBuildExperienceLibraryAppTheme = require(parent.SharedFlags).FFlagBuildExperienceLibraryAppTheme

local FFlagBuildExperienceInExperienceEntryTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceInExperienceEntryTelemetry)
local getInExperienceEventIds = require(BuildExperience.Telemetry.getInExperienceEventIds)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperienceInGameShellComposer = require(parent.SharedFlags).FFlagBuildExperienceInGameShellComposer
local useGamePermissions = require(BuildExperience.useGamePermissions)

local Image = Foundation.Image
local IconButton = Foundation.IconButton
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useOverlay = Foundation.Hooks.useOverlay
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens

local function noop() end

local function createToolbarButtons(props, onActivated, p: string, gamePermissions)
	local isDisabled = FFlagBuildCheckGamePermissions and not gamePermissions.canEditOnBuild
	local toolbarButtons

	if props.isSelecting then
		toolbarButtons = {
			Cancel = React.createElement(IconButton, {
				LayoutOrder = 1,
				icon = IconName.X,
				onActivated = props.onSelectionCancelled or noop,
				size = InputSize.Medium,
				testId = `{p}-cancel-selection`,
				variant = ButtonVariant.Utility,
			}),
			Confirm = if props.onSelectionConfirmed ~= nil
				then React.createElement(IconButton, {
					LayoutOrder = 2,
					icon = IconName.CheckLarge,
					isDisabled = isDisabled,
					onActivated = props.onSelectionConfirmed,
					size = InputSize.Medium,
					testId = `{p}-confirm-selection`,
					variant = ButtonVariant.Utility,
				})
				else nil,
		}
	else
		toolbarButtons = {
			Chat = React.createElement(IconButton, {
				LayoutOrder = 1,
				icon = IconName.Nebula,
				onActivated = if FFlagBuildExperienceInExperienceEntryTelemetry
					then function()
						sendBuildExperienceEvent("CHAT_OPEN", getInExperienceEventIds(), {
							context = "in_game_toolbar",
							isInExperience = "true",
						})
						props.onActivated()
					end
					else props.onActivated,
				size = InputSize.Medium,
				testId = `{p}-chat`,
				variant = ButtonVariant.Utility,
			}),
			Select = React.createElement(IconButton, {
				LayoutOrder = 2,
				icon = IconName.CursorStars,
				isDisabled = isDisabled,
				onActivated = props.onSelectionActivated or noop,
				size = InputSize.Medium,
				testId = `{p}-select`,
				variant = ButtonVariant.Utility,
			}),
			Capture = React.createElement(IconButton, {
				LayoutOrder = 3,
				icon = IconName.FrameCameraCenter,
				isDisabled = isDisabled,
				onActivated = props.onCaptureActivated or noop,
				size = InputSize.Medium,
				testId = `{p}-capture`,
				variant = ButtonVariant.Utility,
			}),
			Publish = React.createElement(IconButton, {
				LayoutOrder = 4,
				icon = IconName.ArrowUpRightFromSquare,
				isDisabled = FFlagBuildCheckGamePermissions and not gamePermissions.canPublish,
				onActivated = onActivated,
				size = InputSize.Medium,
				testId = `{p}-publish`,
				variant = ButtonVariant.Utility,
			}),
		}
		if props.isLibraryMode then
			toolbarButtons.Select = nil
			toolbarButtons.Capture = nil
		end
	end
	return toolbarButtons
end

local function InGameBuildShell(props)
	local isOpen, setIsOpen = React.useState(false)
	local activePage, setActivePage = React.useState(nil)
	local target, setTarget = React.useState(nil)

	local gamePermissions
	if FFlagBuildCheckGamePermissions then
		gamePermissions = useGamePermissions({ universeId = getCurrentExperienceProject().universeId })
	end

	local onActivated = React.useCallback(function()
		local currentExperienceProject = getCurrentExperienceProject()
		if currentExperienceProject.universeId == nil then
			return
		end
		if FFlagBuildExperienceInExperienceEntryTelemetry then
			sendBuildExperienceEvent("PUBLISH_CLICK", getInExperienceEventIds(), {
				context = "in_game_toolbar",
				isInExperience = "true",
			})
		end
		setTarget({
			universeId = currentExperienceProject.universeId,
			placeId = currentExperienceProject.placeId,
			sessionId = nil,
			isNewGameTarget = false,
		})
		setIsOpen(true)
	end, {})
	local onClose = React.useCallback(function()
		setIsOpen(false)
	end, {})
	local onClose2 = React.useCallback(function()
		setActivePage(nil)
	end, {})
	local navigateToSubPage = React.useCallback(function(screen: string, data)
		setActivePage({
			type = "screen",
			screen = screen,
			target = {
				universeId = data.universeId,
				placeId = data.placeId,
				sessionId = data.sessionId,
				isNewGameTarget = data.isNewGameTarget or false,
			},
		})
	end, {})
	local tokens = useTokens()
	local reducedMotion = usePreferences().reducedMotion
	local overlay = useOverlay()
	local hardwareInsets = useHardwareInsets(overlay)
	local displayStore = Display.GetDisplayStore(false)
	local keepOutAreasStore = CoreGuiCommon.Stores.GetKeepOutAreasStore(false)
	local signalState = SignalsReact.useSignalState(displayStore.getGuiInset)
	local state, ref = React.useState(nil)
	local signalState2 = SignalsReact.useSignalState(displayStore.getViewportSize)
	local signalState3 = SignalsReact.useSignalState(displayStore.getDisplaySize)
	local flag = signalState2.X > signalState2.Y
	local flag2 = signalState3 ~= nil and signalState3 ~= Enum.DisplaySize.Small
	local visible = flag2 or props.isVisible ~= false
	local state2, setState = React.useState(nil)
	local ref2 = React.useCallback(function(p)
		setState(p)
	end, {})
	local size_1200 = tokens.Size.Size_1200
	local result = React.useMemo(function()
		return {
			visible = Motion.createState(
				{ progress = 1 },
				{
					default = Motion.transition({
						duration = if reducedMotion then 0 else tokens.Time.Time_300,
						easingStyle = tokens.Ease.StandardOut,
					}),
				}
			),
			hidden = Motion.createState(
				{ progress = 0 },
				{
					default = Motion.transition({
						duration = if reducedMotion then 0 else tokens.Time.Time_100,
						easingStyle = tokens.Ease.StandardIn,
					}),
				}
			),
		}
	end, { reducedMotion, tokens })

	local motion, fn = Motion.useMotion(if visible then result.visible else result.hidden)
	local visible2, setVisible = React.useState(visible)

	React.useEffect(function()
		local flag = false
		if visible then
			setVisible(true)
			fn(result.visible)
		else
			fn(result.hidden, {
				onAnimationComplete = function(p)
					if not flag and p == true then
						if props.onInsetsChanged ~= nil then
							props.onInsetsChanged(0, 0, 0)
						end
						setVisible(false)
					end
				end,
			})
		end

		return function()
			flag = true
		end
	end, { fn, result, visible, props.onInsetsChanged })

	local state3, setState2 = React.useState(0)
	local state4, setState3 = React.useState(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.Y)
	end, {})
	local callback = React.useCallback(function(guiObject)
		setState3(guiObject.AbsoluteSize.X)
		keepOutAreasStore.setKeepOutArea(
			"build-shell-right-inset",
			guiObject.AbsolutePosition,
			guiObject.AbsoluteSize
		)
	end, { keepOutAreasStore })
	local onAbsoluteSizeChanged2 = React.useCallback(function(guiObject)
		if props.onInsetsChanged ~= nil then
			props.onInsetsChanged(
				0,
				if flag and not flag2 then guiObject.AbsoluteSize.X else 0,
				if not flag and not flag2 then guiObject.AbsoluteSize.Y else 0
			)
		end
	end, { flag, props.onInsetsChanged, flag2 })
	React.useEffect(function()
		if flag2 and props.onInsetsChanged ~= nil then
			props.onInsetsChanged(0, 0, 0)
		end
	end, { props.onInsetsChanged, flag2 })
	React.useEffect(function()
		if not visible2 or not flag or flag2 then
			keepOutAreasStore.removeKeepOutArea("build-shell-right-inset")
		end
	end, { flag, visible2, keepOutAreasStore, flag2 })
	React.useEffect(function()
		return function()
			keepOutAreasStore.removeKeepOutArea("build-shell-right-inset")
		end
	end, { keepOutAreasStore })
	local progress = motion.progress
	local position = progress:map(function(value: number)
		return UDim2.new(1, state4 * (1 - value), 0, 0)
	end)
	local progressPosition = progress:map(function(value: number)
		return UDim2.new(1, -state4 * value + 1, 0, 0)
	end)
	local position2 = progress:map(function(value: number)
		return UDim2.new(0, 0, 1, state3 * (1 - value))
	end)
	local position3 = progress:map(function(value: number)
		return UDim2.new(0, -1, 1, -state3 * value + 1)
	end)
	local position4 = progress:map(function(value: number): UDim2
		local state = if flag then state4 else 0
		local state5 = if flag then 0 else state3
		return UDim2.new(1, -state * value + 1, 1, -state5 * value + 1)
	end)
	local size = progress:map(function(value: number): UDim2
		if flag2 then
			return UDim2.fromOffset(0, 0)
		end
		return UDim2.fromOffset(
			(if flag then state4 else 0) * value,
			(flag and 0 or state3) * value
		)
	end)
	local keepToolbarDark = FFlagBuildExperienceLibraryAppTheme and props.keepToolbarDark == true

	local v = if FFlagBuildExperienceLibraryAppTheme
		then React.useMemo(function()
			return if keepToolbarDark then Foundation.Utility.getTokens(Foundation.Enums.ColorMode.Dark) else nil
		end, { keepToolbarDark })
		else nil

	local surface_100 = if v ~= nil then v.Color.Surface.Surface_100 else tokens.Color.Surface.Surface_100
	local imageStyle = progress:map(function(value: number)
		return {
			Color3 = surface_100.Color3,
			Transparency = 1 - (1 - surface_100.Transparency) * value,
		}
	end)

	local composer = if FFlagBuildExperienceInGameShellComposer and not props.isSelecting then props.composer else nil

	local createElement = React.createElement
	local props2 = {
		Visible = visible2,
		tag = "size-full",
		testId = props.testId or "in-game-build-shell",
	}

	local floatingToolbarBounds
	if flag2 then
		floatingToolbarBounds = React.createElement(View, {
			Position = UDim2.fromOffset(
				hardwareInsets.left + tokens.Padding.Large,
				hardwareInsets.top + tokens.Padding.Large
			),
			Size = UDim2.new(
				1,
				-(hardwareInsets.left + hardwareInsets.right + tokens.Padding.Large * 2),
				1,
				-(hardwareInsets.top + hardwareInsets.bottom + tokens.Padding.Large * 2)
			),
			ref = ref2,
			testId = "in-game-build-shell-floating-toolbar-bounds",
		}, {
			Toolbar = React.createElement(View, {
				Visible = visible,
				ZIndex = 1000,
				onActivated = noop,
				stateLayer = { affordance = StateLayerAffordance.None },
				tag = "col align-x-center gap-xsmall position-center-right anchor-center-right auto-xy padding-xsmall radius-medium bg-surface-100",
				testId = "in-game-build-shell-floating-toolbar",
			}, {
				DragDetector = React.createElement("UIDragDetector", {
					BoundingBehavior = Enum.UIDragDetectorBoundingBehavior.EntireObject,
					BoundingUI = state2,
					DragStyle = Enum.UIDragDetectorDragStyle.TranslatePlane,
					ReferenceUIInstance = state2,
					ResponseStyle = Enum.UIDragDetectorResponseStyle.Scale,
				}),
				Buttons = React.createElement(
					React.Fragment,
					nil,
					createToolbarButtons(props, onActivated, "in-game-build-shell-floating", gamePermissions)
				),
				DragAffordance = React.createElement(
					View,
					{ LayoutOrder = 6, tag = "position-center-center anchor-center-center auto-xy padding-xxsmall" },
					{
						Icon = React.createElement(Image, {
							Image = "component_assets/dragger_small",
							tag = "position-center-center anchor-center-center size-600-400 content-muted",
						}),
					}
				),
			}),
		})
	end

	local insetReporter = React.createElement(View, {
		Size = size,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
		testId = "in-game-build-shell-inset-reporter",
	})

	local rightInset
	if flag and not flag2 then
		rightInset = React.createElement(View, {
			Position = position,
			ZIndex = 1000,
			tag = "col align-x-center align-y-center gap-xsmall anchor-top-right size-0-full auto-x bg-surface-100",
			padding = {
				left = UDim.new(0, tokens.Padding.Small),
				right = UDim.new(0, math.max(hardwareInsets.right, tokens.Padding.Small)),
			},
			onAbsolutePositionChanged = callback,
			onAbsoluteSizeChanged = callback,
			testId = "in-game-build-shell-right-toolbar",
		}, createToolbarButtons(props, onActivated, "in-game-build-shell-landscape", gamePermissions))
	end

	local topRightInnerCorner
	if flag and not flag2 then
		topRightInnerCorner = React.createElement(View, {
			Position = progressPosition,
			Size = UDim2.fromOffset(size_1200, size_1200),
			ZIndex = 1000,
			tag = "anchor-top-right clip",
			testId = "in-game-build-shell-top-right-inner-corner",
		}, {
			Image = React.createElement(Image, {
				Image = "rbxasset://textures/ui/AvatarExperience/CircleCutoutLargeNoBorder.png",
				Position = UDim2.fromOffset(-size_1200, 0),
				Size = UDim2.fromOffset(size_1200 * 2, size_1200 * 2),
				ZIndex = 1000,
				imageStyle = imageStyle,
				testId = "in-game-build-shell-top-right-inner-corner-image",
			}),
		})
	end

	local bottomLeftInnerCorner
	if flag2 or flag or state3 == 0 then
		bottomLeftInnerCorner = nil
	else
		bottomLeftInnerCorner = React.createElement(View, {
			Position = position3,
			Size = UDim2.fromOffset(size_1200, size_1200),
			ZIndex = 1000,
			tag = "anchor-bottom-left clip",
			testId = "in-game-build-shell-bottom-left-inner-corner",
		}, {
			Image = React.createElement(Image, {
				Image = "rbxasset://textures/ui/AvatarExperience/CircleCutoutLargeNoBorder.png",
				Position = UDim2.fromOffset(0, -size_1200),
				Size = UDim2.fromOffset(size_1200 * 2, size_1200 * 2),
				ZIndex = 1000,
				imageStyle = imageStyle,
				testId = "in-game-build-shell-bottom-left-inner-corner-image",
			}),
		})
	end
	local bottomRightInnerCorner
	if flag2 or not flag and state3 == 0 then
		bottomRightInnerCorner = nil
	else
		bottomRightInnerCorner = React.createElement(View, {
			Position = position4,
			Size = UDim2.fromOffset(size_1200, size_1200),
			ZIndex = 1000,
			tag = "anchor-bottom-right clip",
			testId = "in-game-build-shell-bottom-right-inner-corner",
		}, {
			Image = React.createElement(Image, {
				Image = "rbxasset://textures/ui/AvatarExperience/CircleCutoutLargeNoBorder.png",
				Position = UDim2.fromOffset(-size_1200, -size_1200),
				Size = UDim2.fromOffset(size_1200 * 2, size_1200 * 2),
				ZIndex = 1000,
				imageStyle = imageStyle,
				testId = "in-game-build-shell-bottom-right-inner-corner-image",
			}),
		})
	end
	local reactCreateElement = React.createElement

	local props3 = {
		Position = position2,
		Visible = not flag and not flag2,
		tag = "row align-x-center align-y-center gap-xsmall anchor-bottom-left size-full-0 auto-y bg-surface-100",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		padding = if composer ~= nil
			then {
				top = UDim.new(0, tokens.Margin.Small),
				left = UDim.new(0, tokens.Margin.Small),
				right = UDim.new(0, tokens.Margin.Small),
				bottom = UDim.new(0, tokens.Margin.Small + hardwareInsets.bottom),
			}
			else {
				top = UDim.new(0, tokens.Padding.Small),
				left = UDim.new(0, tokens.Padding.Large),
				right = UDim.new(0, tokens.Padding.Large),
				bottom = UDim.new(0, tokens.Margin.Small + hardwareInsets.bottom),
			},
		testId = "in-game-build-shell-bottom-inset",
	}
	local toolbarButtons

	if composer ~= nil then
		toolbarButtons = {
			Composer = React.createElement(InGameBuildShellComposer, {
				draftText = composer.draftText,
				placeholder = composer.placeholder,
				attachmentCount = composer.attachmentCount,
				attachmentCountText = composer.attachmentCountText,
				promptQueue = composer.promptQueue,
				isAttachingDisabled = FFlagBuildCheckGamePermissions and not gamePermissions.canEditOnBuild,
				showAttachTools = not props.isLibraryMode,
				onActivated = props.onComposerActivated or props.onActivated,
				onCaptureActivated = props.onComposerCaptureActivated,
				onSelectionActivated = props.onComposerSelectionActivated,
				onDictationActivated =
					if FFlagBuildExperienceComposerDictation then props.onComposerDictationActivated else nil,
				testIdPrefix = "in-game-build-shell",
			}),
		}
	else
		toolbarButtons = createToolbarButtons(props, onActivated, "in-game-build-shell", gamePermissions)
	end

	local children = {
		FloatingToolbarBounds = floatingToolbarBounds,
		InsetReporter = insetReporter,
		RightInset = rightInset,
		TopRightInnerCorner = topRightInnerCorner,
		BottomLeftInnerCorner = bottomLeftInnerCorner,
		BottomRightInnerCorner = bottomRightInnerCorner,
		BottomBar = reactCreateElement(View, props3, toolbarButtons),
	}

	local shell = createElement(View, props2, children)

	local yOffset = hardwareInsets.top + signalState.top
	if keepToolbarDark then
		local screenGui = if overlay ~= nil then overlay:FindFirstAncestorWhichIsA("ScreenGui") else nil

		shell = React.createElement(View, {
			Size = UDim2.fromScale(1, 1),
			testId = "in-game-build-shell-dark-toolbar-scope",
		}, {
			DarkToolbar = React.createElement(Foundation.FoundationProvider, {
				colorMode = Foundation.Enums.ColorMode.Dark,
				overlayGui = { DisplayOrder = if screenGui ~= nil then screenGui.DisplayOrder else nil },
				preferences = { reducedMotion = reducedMotion },
			}, shell),
		})
	end

	return React.createElement(React.Fragment, nil, {
		Shell = shell,
		PublishOverlay = if target ~= nil and not props.isLibraryMode
			then React.createElement(View, {
				Position = UDim2.fromOffset(0, yOffset),
				Size = UDim2.new(1, 0, 1, -yOffset),
				ZIndex = 2,
				ref = ref,
				testId = "in-game-build-shell-publish-overlay",
			})
			else nil,

		PublishSheet = if target ~= nil and (props.isLibraryMode or state ~= nil)
			then React.createElement(Foundation.OverlayProvider, {
				gui = if props.isLibraryMode then nil else state,
			}, {
				Controller = React.createElement(PublishSheetController, {
					isOpen = isOpen,
					target = target,
					onClose = onClose,
					navigateToSubPage = navigateToSubPage,
					isCovered = if FFlagBuildPublishSheetReturnOnBack then activePage ~= nil else nil,
					showPreviewButton = false,
				}),
			})
			else nil,

		PublishPage = if target ~= nil
			then React.createElement(BuildPillMenuPageHost, {
				activePage = activePage,
				target = target,
				onClose = onClose2,
			})
			else nil,
	})
end

return InGameBuildShell