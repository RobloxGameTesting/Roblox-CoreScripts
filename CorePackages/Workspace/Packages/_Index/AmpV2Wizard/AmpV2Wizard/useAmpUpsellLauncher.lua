local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)
local useNavigation = require(parent.Navigation).useNavigation
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local Types = require(AmpV2Wizard.Types)
local FFlagAmpV2WizardSharedLauncher = require(AmpV2Wizard.FFlagAmpV2WizardSharedLauncher)

local FlowApiProvider = if not FFlagAmpV2WizardSharedLauncher then require(AmpV2Wizard.FlowApiProvider) else nil

local ComponentRegistry = if not FFlagAmpV2WizardSharedLauncher then require(AmpV2Wizard.ComponentRegistry) else nil

local buildEntrypointRequest =
	if not FFlagAmpV2WizardSharedLauncher then require(AmpV2Wizard.buildEntrypointRequest) else nil

if not FFlagAmpV2WizardSharedLauncher then
	require(AmpV2Wizard.useWizardWalker)
end
local FFlagAmpV2WizardRateLimitedOutcome = require(AmpV2Wizard.FFlagAmpV2WizardRateLimitedOutcome)
local FFlagAmpV2WizardTerminalOutcome = require(AmpV2Wizard.FFlagAmpV2WizardTerminalOutcome)

local function fragmentHasEntry(initialFragment): boolean -- 1 equivalent call inferred from this helper
	return initialFragment.entry ~= nil and initialFragment.entry ~= ""
end

local function useAmpUpsellLauncher(data)
	if FFlagAmpV2WizardSharedLauncher then
		local navigation = useNavigation()
		local api, registry = data.api, data.registry
		local surface, onEvent, onComplete = data.surface, data.onEvent, data.onComplete
		local odpEventContext = data.odpEventContext
		local odpEventUniverseId = data.odpEventUniverseId
		return React.useCallback(
			function(p)
				return require(AmpV2Wizard.startAmpUpsell)(
					{
						api = api,
						registry = registry,
						surface = surface,
						onEvent = onEvent,
						onComplete = onComplete,
						odpEventContext = odpEventContext,
						odpEventUniverseId = odpEventUniverseId,
					},
					p,
					function(extraProps)
						return navigation.push(AppPage.AmpV2Wizard, { extraProps = extraProps })
					end,
					true
				)
			end,
			{ api, navigation, onComplete, onEvent, registry, surface, odpEventContext, odpEventUniverseId }
		)
	end

	local api = data.api or FlowApiProvider
	local registry = data.registry or ComponentRegistry.default
	local surface = data.surface
	local odpEventContext = data.odpEventContext
	local odpEventUniverseId = data.odpEventUniverseId
	local onEvent = data.onEvent
	local onComplete = data.onComplete

	local navigation = useNavigation()

	local callback = React.useCallback(function(data)
		local target = data.target
		local flow = data.flow
		local extraProps = data.extraProps

		return Promise.new(function(resolve)
			api.entrypoint(buildEntrypointRequest(target, flow, surface, registry, extraProps))
				:andThen(function(initialFragment)
					local isError = initialFragment.outcome == "Error"
					if FFlagAmpV2WizardRateLimitedOutcome and initialFragment.outcome == "RateLimited" then
						isError = true
					end
					if not fragmentHasEntry(initialFragment) and not isError then -- inferred equivalent call
						resolve({
							reason = "Completed",
							flowId = initialFragment.flowId,
							outcome = if FFlagAmpV2WizardTerminalOutcome then initialFragment.outcome else nil,
						})
						return
					end

					navigation.push(AppPage.AmpV2Wizard, {
						extraProps = {
							initialFragment = initialFragment,
							target = target,
							flow = flow,
							surface = surface,
							odpEventContext = odpEventContext,
							odpEventUniverseId = odpEventUniverseId,
							api = api,
							registry = registry,
							onEvent = onEvent,
							onExit = function(code)
								resolve(code)
								if onComplete then
									onComplete(code)
								end
							end,
						},
					})
				end)
				:catch(function()
					resolve({ reason = "Error", flowId = "" })
				end)
		end)
	end, { api, navigation, onComplete, onEvent, registry, surface, odpEventContext, odpEventUniverseId })

	return callback
end

return useAmpUpsellLauncher