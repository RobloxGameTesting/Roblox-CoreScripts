local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps

local Types = require(AmpV2Wizard.Types)
local AppPage = require(parent.RobloxAppEnums).AppPage
local UrlBase = require(parent.UrlBuilder).UrlBase
local OverlayWizardHost = require(AmpV2Wizard.OverlayWizardHost)
local WizardSpinner = require(AmpV2Wizard.WizardSpinner)
local FlowApiProvider = require(AmpV2Wizard.FlowApiProvider)
local ComponentRegistry = require(AmpV2Wizard.ComponentRegistry)
local buildEntrypointRequest = require(AmpV2Wizard.buildEntrypointRequest)

local function rootFlowOf(flow) -- 1 equivalent call inferred from this helper
	if flow == nil or flow.name == "" then
		return nil
	end
	return flow.name
end

local function AmpV2WizardRoute(_)
	local navigation = useNavigation()
	local navigationProps = useNavigationProps(function(_, data)
		return {
			initialFragment = data.initialFragment,
			target = data.target,
			flow = data.flow,
			surface = data.surface or "DeepLink",
			odpEventContext = data.odpEventContext,
			odpEventUniverseId = data.odpEventUniverseId,
			api = data.api,
			registry = data.registry,
			extraProps = data.extraProps,
			onExit = data.onExit,
			onEvent = data.onEvent,
		}
	end)

	local api = navigationProps.api or FlowApiProvider
	local registry = navigationProps.registry or ComponentRegistry.default

	local initialFragment = navigationProps.initialFragment
	local state, setState = React.useState(nil)
	local initialFragment2 = initialFragment or state

	local isOdpCheckpointResume = navigationProps.flow ~= nil and navigationProps.flow.name == "OdpCheckpointResume"
	local ref = React.useRef(nil)
	local text = React.useMemo(function()
		if not isOdpCheckpointResume then
			return nil
		end
		local resumeSourcePage = if initialFragment2 then initialFragment2.resumeSourcePage else nil
		local v = "my/account#!/parental-controls"

		if
			type(resumeSourcePage) == "string"
			and resumeSourcePage ~= ""
			and #resumeSourcePage <= 16384
			and not string.find(resumeSourcePage, "%c")
			and string.sub(resumeSourcePage, 1, 1) ~= "/"
			and not string.find(resumeSourcePage, "\\", 1, true)
			and not string.match(resumeSourcePage, "^[^?#]*:")
		then
			v = resumeSourcePage
		end
		return UrlBase.new("www") .. "/" .. v
	end, { isOdpCheckpointResume, initialFragment2 })
	local callback = React.useCallback(function(url: string, title: string)
		ref.current = { url = url, title = title }
	end, {})

	local onExit = navigationProps.onExit
	local callback2 = React.useCallback(function(p)
		if text then
			local current = ref.current
			navigation.replace(AppPage.GenericWebPage, {
				detail = if current then current.url else text,
				extraProps = {
					title = if current then current.title else nil,
					titleKey = if current then nil else "CommonUI.Features.Label.Settings",
				},
			})
		else
			navigation.pop()
		end
		if onExit then
			onExit(p)
		end
	end, { navigation, onExit, text })

	local ref2 = React.useRef(callback2)
	ref2.current = callback2

	local entrypointRequest = React.useMemo(function()
		return buildEntrypointRequest(
			navigationProps.target,
			navigationProps.flow,
			navigationProps.surface,
			registry,
			navigationProps.extraProps
		)
	end, { navigationProps.target, navigationProps.flow, navigationProps.surface, registry, navigationProps.extraProps })

	React.useEffect(function()
		if initialFragment ~= nil then
			return
		end
		local flag = false
		api.entrypoint(entrypointRequest)
			:andThen(function(p)
				if not flag then
					setState(p)
				end
			end)
			:catch(function()
				if not flag then
					ref2.current({ reason = "Error", flowId = "" })
				end
			end)
		return function()
			flag = true
		end
	end, { initialFragment, api, entrypointRequest })

	if initialFragment2 == nil then
		return React.createElement(WizardSpinner)
	end

	return React.createElement(OverlayWizardHost, {
		initialFragment = initialFragment2,
		onTerminalRedirect = if isOdpCheckpointResume then callback else nil,
		target = navigationProps.target,
		rootFlow = initialFragment2.resumeRootFlow or rootFlowOf(navigationProps.flow), -- inferred equivalent call
		flowProps = if navigationProps.flow then navigationProps.flow.props else nil,
		surface = initialFragment2.resumeSurface or navigationProps.surface,
		odpEventContext = navigationProps.odpEventContext,
		odpEventUniverseId = navigationProps.odpEventUniverseId,
		api = api,
		registry = registry,
		onExit = callback2,
		onEvent = navigationProps.onEvent,
	})
end

return AmpV2WizardRoute