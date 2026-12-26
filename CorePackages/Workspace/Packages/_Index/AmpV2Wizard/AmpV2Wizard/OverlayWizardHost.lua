local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local FoundationProvider = Foundation.FoundationProvider
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local ColorMode = Foundation.Enums.ColorMode
local ThemeName = Foundation.Enums.ThemeName
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens

local Types = require(AmpV2Wizard.Types)
local useWizardWalker = require(AmpV2Wizard.useWizardWalker)
local ComponentRegistry = require(AmpV2Wizard.ComponentRegistry)
local WizardSpinner = require(AmpV2Wizard.WizardSpinner)
local GenericErrorModal = require(AmpV2Wizard.GenericErrorModal)
local UnknownNodeDebugView = require(AmpV2Wizard.UnknownNodeDebugView)
local getFFlagAmpV2WizardDebugUnknownNodes = require(AmpV2Wizard.getFFlagAmpV2WizardDebugUnknownNodes)
local isParentModeThemedNode = require(AmpV2Wizard.isParentModeThemedNode)
local FFlagAmpV2WizardParentModeNavTheme = require(parent.SharedFlags).FFlagAmpV2WizardParentModeNavTheme

local useSyncParentModeChromeTheme =
	if FFlagAmpV2WizardParentModeNavTheme then require(AmpV2Wizard.useSyncParentModeChromeTheme) else nil

local FFlagAmpV2WizardNoCanvasGroupDim = require(AmpV2Wizard.FFlagAmpV2WizardNoCanvasGroupDim)
local FFlagAmpV2WizardVendorOverlay = require(AmpV2Wizard.FFlagAmpV2WizardVendorOverlay)
local FFlagAmpV2WizardServerParentFacing = require(AmpV2Wizard.FFlagAmpV2WizardServerParentFacing)
local FFlagAmpV2WizardAuthorizationModal = require(AmpV2Wizard.FFlagAmpV2WizardAuthorizationModal)
local usePresentedOverPage = require(AmpV2Wizard.usePresentedOverPage)
local useWizardViewportLayout = require(AmpV2Wizard.useWizardViewportLayout)

local function noopReport(_: string, _) end

local function ParentModeTheme(props)
	local preferences = usePreferences()
	local tokens = useTokens()
	local scale = tokens.Config.UI.Scale

	local colorMode = tokens.Config.ColorMode.Name == ColorMode.Light and "Light" or "Dark"

	return React.createElement(
		View,
		{ tag = "size-full", testId = "amp-v2-wizard-parent-mode-theme" },
		{
			Theme = React.createElement(FoundationProvider, {
				themeName = ThemeName.Default,
				colorMode = colorMode,
				preferences = {
					preferredTextSize = preferences.preferredTextSize,
					preferredTransparency = preferences.preferredTransparency,
					reducedMotion = preferences.reducedMotion,

					scale = scale,
				},
			}, props.children),
		}
	)
end

local function LoadingScrim(props)
	local tokens = useTokens()

	return React.createElement(View, {
		tag = "size-full",
		backgroundStyle = {
			Color3 = tokens.Color.Common.Backdrop.Color3,
			Transparency = 0.5,
		},
		testId = "amp-v2-wizard-loading-scrim",
	}, props.children)
end

local function OverlayWizardHost(props)
	local registry = props.registry or ComponentRegistry.default
	local wizardViewportLayout, v = useWizardViewportLayout()

	local wizardWalker = useWizardWalker({
		initialFragment = props.initialFragment,
		surface = props.surface,
		target = props.target,
		rootFlow = props.rootFlow,
		api = props.api,
		onExit = props.onExit,
		onEvent = props.onEvent,
	})

	local ref = React.useRef(false)
	local currentNode = wizardWalker.currentNode
	local v2 = if currentNode then ComponentRegistry.get(registry, currentNode.type) else nil

	React.useEffect(function()
		if getFFlagAmpV2WizardDebugUnknownNodes() then
			return
		end
		if currentNode ~= nil and v2 == nil and not wizardWalker.exited and not ref.current then
			ref.current = true

			wizardWalker.report("__unrenderable__")
		end
	end, { currentNode, v2, wizardWalker.exited, wizardWalker.report })

	local ownsLoadingState = currentNode ~= nil and ComponentRegistry.ownsLoadingState(registry, currentNode.type)
	local fillsViewport = currentNode ~= nil and ComponentRegistry.fillsViewport(registry, currentNode.type)

	local presentedOverPage
	if FFlagAmpV2WizardVendorOverlay then
		presentedOverPage = usePresentedOverPage(currentNode, v2, fillsViewport)
	end

	local isSessionPolling = FFlagAmpV2WizardAuthorizationModal
		and currentNode ~= nil
		and currentNode.type == "SessionPolling"
	local flag = presentedOverPage ~= nil
	local isLoading = wizardWalker.isLoading or flag

	local ownsLoadingState2
	if flag then
		ownsLoadingState2 = ComponentRegistry.ownsLoadingState(registry, presentedOverPage.node.type)
	else
		ownsLoadingState2 = ownsLoadingState
	end

	if isSessionPolling then
		ownsLoadingState2 = true
	end
	local state, setState = React.useBinding(0)
	React.useEffect(function()
		setState(if isLoading and not ownsLoadingState2 then 0.5 else 0)
	end, { isLoading, ownsLoadingState2 })

	if FFlagAmpV2WizardParentModeNavTheme then
		useSyncParentModeChromeTheme(
			wizardWalker.exited,
			wizardWalker.presentingError,
			currentNode,
			wizardWalker.currentNodeId,
			v2,
			presentedOverPage
		)
	end

	if wizardWalker.exited then
		return nil
	end

	if wizardWalker.presentingError then
		return React.createElement(
			View,
			{ tag = "col align-x-center align-y-center size-full padding-large" },
			{
				ErrorModal = React.createElement(GenericErrorModal, {
					onClose = wizardWalker.acknowledgeError,
				}),
			}
		)
	end

	local v3 = getFFlagAmpV2WizardDebugUnknownNodes() and currentNode ~= nil and v2 == nil

	if currentNode == nil or v2 == nil and not v3 then
		return React.createElement(WizardSpinner)
	end

	local node = if flag then presentedOverPage.node else currentNode
	local v4 = if flag then presentedOverPage.component else v2

	local launchProps = props.flowProps
	if props.odpEventUniverseId ~= nil and props.odpEventUniverseId ~= "" then
		local clone = if launchProps ~= nil then table.clone(launchProps) else {}
		clone.universeId = props.odpEventUniverseId
		launchProps = clone
	end

	local ctx = {
		onTerminalRedirect = props.onTerminalRedirect,
		analytics = wizardWalker.eventContext,
		logEvent = wizardWalker.logEvent,
		odpEventContext = props.odpEventContext,
		launchProps = launchProps,
		analyticsStrings = wizardWalker.analyticsStrings,
		analyticsSessionId = wizardWalker.analyticsSessionId,
	}

	local node2
	if v3 then
		node2 = React.createElement(UnknownNodeDebugView, {
			nodeType = currentNode.type,
			details = currentNode.details,
			transitions = currentNode.transitions,
			report = wizardWalker.report,
		})
	else
		node2 = React.createElement(v4, {
			props = node.details,
			ctx = ctx,
			report = if flag then noopReport else wizardWalker.report,
			transitions = node.transitions,
			dismiss = if isSessionPolling then wizardWalker.dismissPresentation else nil,
		})
	end

	local fillsViewport2 = if flag then ComponentRegistry.fillsViewport(registry, node.type) else fillsViewport

	local presentingNode
	if flag then
		presentingNode = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = isSessionPolling,
			ZIndex = if isSessionPolling then 3 else nil,
		}, {
			Node = React.createElement(v2, {
				props = currentNode.details,
				ctx = ctx,
				report = wizardWalker.report,
				transitions = currentNode.transitions,
				dismiss = if isSessionPolling then wizardWalker.dismissPresentation else nil,
			}),
		})
	end

	local wizardViewportLayout2 = if fillsViewport2 then wizardViewportLayout else nil
	local props2 = {
		Position = if wizardViewportLayout2 then wizardViewportLayout2.contentPosition else nil,
		Size = if wizardViewportLayout2 then wizardViewportLayout2.contentSize else nil,
		ZIndex = if fillsViewport2 then 1 else nil,
		tag = {
			["size-full"] = true,
			col = not fillsViewport2,
			["align-x-center"] = not fillsViewport2,
			["align-y-center"] = not fillsViewport2,
			["padding-large"] = not fillsViewport2,
		},
		GroupTransparency = if FFlagAmpV2WizardNoCanvasGroupDim then nil else state,
	}
	local children = {
		Background = if fillsViewport2
			then React.createElement(View, {
				tag = "size-full bg-surface-0",
				Position = if wizardViewportLayout2 then wizardViewportLayout2.backgroundPosition else nil,
				Size = if wizardViewportLayout2 then wizardViewportLayout2.backgroundSize else nil,
				ZIndex = 0,
				testId = "amp-v2-wizard-viewport-background",
			})
			else nil,

		Content = React.createElement(View, props2, { Node = node2 }),

		LoadingOverlay = if isLoading and (not isSessionPolling or flag)
			then React.createElement(View, {
				tag = "size-full",
				Position = if wizardViewportLayout2 then wizardViewportLayout2.backgroundPosition else nil,
				Size = if wizardViewportLayout2 then wizardViewportLayout2.backgroundSize else nil,
				ZIndex = 2,

				onActivated = function() end,
				stateLayer = { affordance = StateLayerAffordance.None },
				testId = "amp-v2-wizard-loading-overlay",
			}, {
				Spinner = if ownsLoadingState2 or FFlagAmpV2WizardNoCanvasGroupDim
					then nil
					else React.createElement(WizardSpinner),
				Scrim = if isSessionPolling then React.createElement(LoadingScrim, { children = {} })
					elseif FFlagAmpV2WizardNoCanvasGroupDim and not ownsLoadingState2
					then React.createElement(LoadingScrim, {
						children = { Spinner = React.createElement(WizardSpinner) },
					})
					else nil,
			})
			else nil,
	}

	if presentingNode ~= nil then
		children.PresentingNode = presentingNode
	end

	local children2 = React.createElement(View, {
		tag = "size-full",
		ref = v,
		onAbsolutePositionChanged = v,
		onAbsoluteSizeChanged = v,
	}, children)

	if FFlagAmpV2WizardServerParentFacing then
		if node.behavior ~= nil and node.behavior.parentFacing == true then
			return React.createElement(ParentModeTheme, nil, children2)
		end
		return children2
	end

	if isParentModeThemedNode(node.type, wizardWalker.currentNodeId) then
		return React.createElement(ParentModeTheme, nil, children2)
	end

	return children2
end

return OverlayWizardHost